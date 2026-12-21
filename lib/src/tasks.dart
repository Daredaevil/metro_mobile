import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'fonts.dart';
import 'icons.dart';
import 'navigation.dart';

/// Three phone keys. Holding Back is independent of tapping it.
class MetroNavigationBar extends StatelessWidget {
  const MetroNavigationBar({
    super.key,
    required this.onBack,
    required this.onStart,
    required this.onSearch,
    required this.onSwitch,
  });
  final VoidCallback onBack, onStart, onSearch, onSwitch;

  Widget _key(
    String label,
    VoidCallback tap,
    Widget glyph, {
    VoidCallback? hold,
  }) => Expanded(
    child: Semantics(
      container: true,
      label: label,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: tap,
        onLongPress: hold,
        child: Center(child: glyph),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xff000000),
    child: SizedBox(
      height: 48,
      child: Row(
        children: [
          _key(
            'Back',
            onBack,
            const CustomPaint(size: Size.square(26), painter: _KeyGlyph(false)),
            hold: onSwitch,
          ),
          _key(
            'Start',
            onStart,
            const CustomPaint(size: Size.square(25), painter: _KeyGlyph(true)),
          ),
          _key(
            'Search',
            onSearch,
            const MetroIcon(
              MetroIconKind.search,
              color: Color(0xffffffff),
              size: 28,
            ),
          ),
        ],
      ),
    ),
  );
}

class _KeyGlyph extends CustomPainter {
  const _KeyGlyph(this.start);
  final bool start;
  @override
  void paint(Canvas c, Size size) {
    final p = Paint()..color = const Color(0xffffffff);
    c.scale(size.width / 26);
    if (start) {
      for (final x in [2.0, 12.0]) {
        final right = x == 2 ? 10.7 : 24.0;
        for (final sign in [-1, 1]) {
          double edge(double v) => 13 + sign * (7.8 + v * .14);
          final mid = 13 + sign * .65;
          c.drawPath(
            Path()
              ..moveTo(x, mid)
              ..lineTo(right, mid)
              ..lineTo(right, edge(right))
              ..lineTo(x, edge(x))
              ..close(),
            p,
          );
        }
      }
    } else {
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.3;
      c.drawPath(
        Path()
          ..moveTo(12, 4)
          ..lineTo(3, 13)
          ..lineTo(12, 22)
          ..moveTo(3, 13)
          ..lineTo(24, 13),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_KeyGlyph oldDelegate) => oldDelegate.start != start;
}

/// A launchable app. Use the same local key as its Start tile.
class MetroTask {
  const MetroTask({
    required this.id,
    required this.name,
    required this.icon,
    required this.builder,
  });
  final LocalKey id;
  final String name;
  final Widget icon;
  final WidgetBuilder builder;
}

/// Keeps each running app in its own Navigator. Start remains available
/// as a permanent card. The host belongs inside a bounded phone route.
class MetroTaskHost extends StatefulWidget {
  const MetroTaskHost({
    super.key,
    required this.start,
    required this.apps,
    required this.search,
    this.enabled = true,
  });
  final WidgetBuilder start;
  final List<MetroTask> apps;
  final MetroTask search;
  final bool enabled;
  @override
  State<MetroTaskHost> createState() => MetroTaskHostState();
}

class _Running {
  _Running(this.task);
  final MetroTask? task;
  final nav = GlobalKey<NavigatorState>();
  final heroes = HeroController();
}

/// Public controls for external launches, for example from Action Center.
class MetroTaskHostState extends State<MetroTaskHost>
    with TickerProviderStateMixin {
  final _home = _Running(null);
  final _homeRequests = ValueNotifier<int>(0);
  late final _running = [_home];
  final _history = <_Running>[];
  bool _cancelled = false;
  late _Running _active = _home;
  late final _flight = AnimationController(vsync: this);
  late final _zoom = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );
  late final _page = AnimationController.unbounded(vsync: this);
  late final _drop = AnimationController(vsync: this);
  bool _tile = false, _switching = false, _homeHandlesBack = false;
  _Running? _dragged;
  bool get _reduce => MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  Duration _ms(int ms) => Duration(milliseconds: _reduce ? 0 : ms);
  int get _index => _page.value.round().clamp(0, _running.length - 1);

  @override
  void dispose() {
    _homeRequests.dispose();
    _flight.dispose();
    _zoom.dispose();
    _page.dispose();
    _drop.dispose();
    super.dispose();
  }

  Animation<double>? _launch(Key? key, bool fromTile) {
    final task = widget.apps.where((a) => a.id == key).firstOrNull;
    if (task == null) return null;
    open(task, fromTile: fromTile);
    return _flight;
  }

  /// Launch a new task or resume its existing navigation stack.
  void open(MetroTask task, {bool fromTile = false}) =>
      _open(task, fromTile: fromTile);

  void _open(MetroTask task, {bool fromTile = false, bool remember = true}) {
    FocusManager.instance.primaryFocus?.unfocus();
    final app =
        _running.where((a) => a.task?.id == task.id).firstOrNull ??
        _Running(task);
    if (remember && app != _active) {
      _history.remove(_active);
      _history.add(_active);
    }
    _drop.reset();
    _dragged = null;
    _flight.reset();
    _zoom.reset();
    setState(() {
      _switching = false;
      _running.remove(app);
      _running.add(app);
      _active = app;
      _tile = fromTile;
    });
    _flight.duration = _ms(fromTile ? 640 : 320);
    _flight.reverseDuration = _ms(fromTile ? 500 : 250);
    _flight.forward();
  }

  /// Return to Start without discarding suspended apps.
  void start() {
    _homeRequests.value++;
    _start(remember: true);
  }

  void _start({required bool remember}) {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_switching) {
      _select(_home);
      return;
    }
    if (_active == _home) return;
    if (remember) {
      _history.remove(_active);
      _history.add(_active);
    }
    _flight.reverse().whenComplete(() {
      if (mounted) setState(() => _active = _home);
    });
  }

  Future<void> _back() async {
    if (!widget.enabled) return;
    if (_switching) {
      _select(_active);
      return;
    }
    final app = _active;
    if (await app.nav.currentState?.maybePop() ?? false) return;
    if (!mounted || app != _active) return;
    _history.remove(app);
    final previous = _history.isEmpty ? _home : _history.removeLast();
    if (previous != _home) {
      _open(previous.task!, remember: false);
    } else if (app != _home) {
      _start(remember: false);
    }
  }

  void _switch() {
    if (_switching) {
      _select(_active);
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    _page.value = _running.indexOf(_active).toDouble();
    _flight.reset();
    setState(() => _switching = true);
    _zoom.duration = _ms(260);
    _zoom.forward(from: 0);
  }

  void _select(_Running app) {
    if (_drop.isAnimating) return;
    _page.value = _running.indexOf(app).toDouble();
    _drop.reset();
    _dragged = null;
    _tile = false;
    _flight.value = app == _home ? 0 : 1;
    if (app != _active) {
      _history.clear();
      if (app != _home) _history.add(_home);
    }
    setState(() => _active = app);
    _zoom.reverse().whenComplete(() {
      if (!mounted) return;
      setState(() {
        _switching = false;
        if (app != _home) {
          _running.remove(app);
          _running.add(app);
        }
      });
    });
  }

  void _close(_Running app) {
    if (app == _home || _drop.isAnimating) return;
    _dragged = app;
    _drop
        .animateTo(1, duration: _ms(190), curve: Curves.easeInQuad)
        .whenComplete(() {
          if (!mounted) return;
          setState(() {
            final index = _running.indexOf(app);
            _running.remove(app);
            _history.remove(app);
            _page.value = math.min(index, _running.length - 1).toDouble();
            if (_active == app) _active = _running[_index];
            _dragged = null;
            _drop.reset();
          });
          if (_running.length == 1) _select(_home);
        });
  }

  Widget _navigator(_Running app) =>
      NotificationListener<NavigationNotification>(
        onNotification: (n) {
          if (app == _home && _homeHandlesBack != n.canHandlePop) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) setState(() => _homeHandlesBack = n.canHandlePop);
            });
          }
          return true;
        },
        child: Navigator(
          key: app.nav,
          observers: [app.heroes],
          onGenerateRoute: (settings) => PageRouteBuilder<void>(
            settings: settings,
            pageBuilder: (context, a, b) {
              if (app == _home) {
                return TaskLaunchTarget(
                  launch: _launch,
                  homeRequests: _homeRequests,
                  child: Builder(builder: widget.start),
                );
              }
              return app.task!.builder(context);
            },
          ),
        ),
      );

  Widget _card(_Running app, int index, Size size) {
    final current = app == _active;
    final home = app == _home;
    final shown = _switching || current || (home && _flight.isAnimating);
    final t = Curves.easeOutCubic.transform(_zoom.value);
    final scale = 1 - .32 * t;
    final dx = _switching ? (index - _page.value) * size.width * .735 : 0.0;
    final dy = app == _dragged ? _drop.value * size.height : 0.0;
    Widget scene = ColoredBox(
      color: MetroTheme.of(context).background,
      child: _navigator(app),
    );
    if (!_switching && current && !home) {
      scene = metroPageTransition(context, _flight, scene, _tile);
    }
    return Positioned.fill(
      key: ObjectKey(app),
      child: Offstage(
        offstage: !shown,
        child: TickerMode(
          enabled: shown && !_switching,
          child: Transform.translate(
            offset: Offset(dx, dy),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Transform.scale(
                  scale: scale,
                  child: IgnorePointer(
                    ignoring: _switching || !current,
                    child: scene,
                  ),
                ),
                if (_switching) ...[
                  Center(
                    child: SizedBox(
                      width: size.width * scale,
                      height: size.height * scale,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _select(app),
                        onVerticalDragStart: home
                            ? null
                            : (_) {
                                _dragged = app;
                                _drop.reset();
                              },
                        onVerticalDragUpdate: home
                            ? null
                            : (d) => _drop.value += d.delta.dy / size.height,
                        onVerticalDragEnd: home
                            ? null
                            : (d) {
                                if (!_cancelled &&
                                    (_drop.value > .19 ||
                                        (d.primaryVelocity ?? 0) > 600)) {
                                  _close(app);
                                } else {
                                  _drop.animateBack(0, duration: _ms(160));
                                }
                              },
                        onVerticalDragCancel: home
                            ? null
                            : () => _drop.animateBack(0, duration: _ms(160)),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xffbbbbbb)),
                          ),
                          child: Align(
                            alignment: Alignment.topRight,
                            child: home
                                ? null
                                : Semantics(
                                    button: true,
                                    label: 'close ${app.task!.name}',
                                    child: GestureDetector(
                                      onTap: () => _close(app),
                                      child: Container(
                                        width: 42,
                                        height: 42,
                                        color: const Color(0xe6000000),
                                        alignment: Alignment.center,
                                        child: const MetroIcon(
                                          MetroIconKind.close,
                                          color: Color(0xffffffff),
                                          size: 21,
                                        ),
                                      ),
                                    ),
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: size.width * .16,
                    right: size.width * .16,
                    top: size.height * .85,
                    child: Opacity(
                      opacity: t,
                      child: Row(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            color: MetroTheme.of(context).accentColor,
                            alignment: Alignment.center,
                            child: MetroTheme.onFill(
                              context,
                              MetroTheme.of(context).accentColor,
                              app.task?.icon ??
                                  const MetroIcon(MetroIconKind.home, size: 19),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              app.task?.name ?? 'Start',
                              overflow: TextOverflow.ellipsis,
                              style: MetroTypography.body.style(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop:
        !widget.enabled ||
        (!_switching &&
            _active == _home &&
            _history.isEmpty &&
            !_homeHandlesBack),
    onPopInvokedWithResult: (popped, result) {
      if (!popped && widget.enabled) _back();
    },
    child: Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) => AnimatedBuilder(
              animation: Listenable.merge([_flight, _zoom, _page, _drop]),
              builder: (context, _) {
                final width = box.maxWidth * .735;
                return Listener(
                  onPointerDown: (_) => _cancelled = false,
                  onPointerCancel: (_) => _cancelled = true,
                  child: GestureDetector(
                    onHorizontalDragStart: _switching
                        ? (_) => _page.stop()
                        : null,
                    onHorizontalDragUpdate: _switching
                        ? (d) =>
                              _page.value = (_page.value - d.delta.dx / width)
                                  .clamp(0.0, _running.length - 1.0)
                        : null,
                    onHorizontalDragEnd: _switching
                        ? (d) {
                            final v = d.primaryVelocity ?? 0;
                            final target = v.abs() > 400
                                ? (v < 0
                                      ? _page.value.ceil()
                                      : _page.value.floor())
                                : _index;
                            _page.animateTo(
                              target.toDouble(),
                              duration: _ms(210),
                              curve: Curves.easeOutCubic,
                            );
                          }
                        : null,
                    child: ColoredBox(
                      color: const Color(0xff111111),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          for (final (i, app) in _running.indexed)
                            _card(app, i, box.biggest),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        MetroNavigationBar(
          onBack: _back,
          onStart: start,
          onSearch: () => open(widget.search),
          onSwitch: _switch,
        ),
      ],
    ),
  );
}
