import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'fonts.dart';

/// Wallpaper and status layout for a simulated lock screen. The host supplies
/// formatted strings so the clock, calendar and language can be customized.
class MetroLockScreen extends StatelessWidget {
  const MetroLockScreen({
    super.key,
    required this.wallpaper,
    required this.time,
    required this.date,
    this.detail,
    this.status = const [],
    this.topBar,
  }) : assert(status.length <= 5);
  final ImageProvider wallpaper;
  final String time, date;
  final Widget? detail, topBar;
  final List<Widget> status;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Image(image: wallpaper, fit: BoxFit.cover, excludeFromSemantics: true),
      const ColoredBox(color: Color(0x31000000)),
      if (topBar != null) Align(alignment: Alignment.topCenter, child: topBar!),
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 36, 14, 36),
        child: Align(
          alignment: Alignment.bottomLeft,
          child: FittedBox(
            alignment: Alignment.bottomLeft,
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: MediaQuery.sizeOf(context).width - 32,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      time,
                      style: MetroTypography.pivot.style().copyWith(
                        fontSize: 96,
                        height: 1,
                        letterSpacing: -4,
                      ),
                    ),
                  ),
                  Text(
                    date,
                    style: MetroTypography.title.style().copyWith(
                      fontSize: 31,
                      height: 1.1,
                    ),
                  ),
                  if (detail != null) ...[const SizedBox(height: 30), detail!],
                  const SizedBox(height: 30),
                  SizedBox(
                    height: 34,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        children: [
                          for (final item in status)
                            Padding(
                              padding: const EdgeInsets.only(right: 17),
                              child: item,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

/// Presentation only. This is not an authentication or device security boundary.
/// Build inside a route. Pull down from the top edge for the two shade stops.
class MetroPhoneShell extends StatefulWidget {
  const MetroPhoneShell({
    super.key,
    required this.child,
    required this.lockScreen,
    required this.locked,
    required this.onUnlock,
    required this.actionCenter,
    this.onShadeChanged,
    this.allowWhileLocked = true,
  });
  final Widget child, lockScreen;
  final bool locked, allowWhileLocked;
  final VoidCallback onUnlock;

  /// The builder receives a callback to dismiss the panel.
  final Widget Function(VoidCallback close) actionCenter;
  final ValueChanged<bool>? onShadeChanged;
  @override
  State<MetroPhoneShell> createState() => _PhoneState();
}

class _PhoneState extends State<MetroPhoneShell> with TickerProviderStateMixin {
  late final _lift = AnimationController(
    vsync: this,
    value: widget.locked ? 0 : 1,
  );
  late final _shade = AnimationController(vsync: this);
  bool _visible = false;
  double _origin = 0;
  bool _cancelled = false;
  bool get _reduce => MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  @override
  void didUpdateWidget(MetroPhoneShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.locked != widget.locked) {
      _lift.value = widget.locked ? 0 : 1;
      if (widget.locked && !widget.allowWhileLocked) _close();
    }
  }

  @override
  void dispose() {
    _lift.dispose();
    _shade.dispose();
    super.dispose();
  }

  Future<void> _settle(AnimationController a, double end) async {
    try {
      await a
          .animateTo(
            end,
            duration: _reduce
                ? Duration.zero
                : Duration(
                    milliseconds: 150 + ((a.value - end).abs() * 140).round(),
                  ),
            curve: Curves.easeOutCubic,
          )
          .orCancel;
    } on TickerCanceled {
      return;
    }
    if (!mounted || a.value != end) return;
    if (a == _lift && end == 1 && widget.locked) widget.onUnlock();
    if (a == _shade && end == 0 && _visible) {
      setState(() => _visible = false);
      widget.onShadeChanged?.call(false);
    }
  }

  void _show() {
    if (_visible) return;
    setState(() => _visible = true);
    widget.onShadeChanged?.call(true);
  }

  void _close() => _settle(_shade, 0);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final height = box.maxHeight;
      final peek = (128 / height).clamp(0.0, 1.0);
      void start(DragStartDetails d) {
        _shade.stop();
        _origin = _shade.value;
        _show();
      }

      void update(DragUpdateDetails d) => _shade.value += d.delta.dy / height;
      void end(DragEndDetails d) {
        if (_cancelled) {
          _settle(_shade, _origin);
          return;
        }
        final v = d.primaryVelocity ?? 0;
        final y = _shade.value;
        if (v < -520 ||
            (y < peek * .45 && v < 520) ||
            (_origin == 1 && y < .52 && v <= 0)) {
          _close();
        } else if (v > 850 || y > peek + .13) {
          _settle(_shade, 1);
        } else {
          _settle(_shade, peek);
        }
      }

      Widget drag(Widget child) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        dragStartBehavior: DragStartBehavior.down,
        onVerticalDragStart: start,
        onVerticalDragUpdate: update,
        onVerticalDragEnd: end,
        child: child,
      );
      return PopScope(
        canPop: !_visible && !widget.locked,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && _visible) _close();
        },
        child: Listener(
          onPointerDown: (_) => _cancelled = false,
          onPointerCancel: (_) => _cancelled = true,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ExcludeSemantics(
                excluding: widget.locked || _visible,
                child: IgnorePointer(
                  ignoring: widget.locked || _visible,
                  child: TickerMode(
                    enabled: !widget.locked,
                    child: widget.child,
                  ),
                ),
              ),
              if (widget.locked)
                SlideTransition(
                  position: Tween(
                    begin: Offset.zero,
                    end: const Offset(0, -1),
                  ).animate(_lift),
                  child: Semantics(
                    label: 'swipe up to unlock',
                    onTap: () => _settle(_lift, 1),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      dragStartBehavior: DragStartBehavior.down,
                      onVerticalDragStart: (_) => _lift.stop(),
                      onVerticalDragUpdate: (d) =>
                          _lift.value -= d.delta.dy / height,
                      onVerticalDragCancel: () => _settle(_lift, 0),
                      onVerticalDragEnd: (d) {
                        if (_cancelled) {
                          _settle(_lift, 0);
                          return;
                        }
                        final speed = d.primaryVelocity ?? 0;
                        _settle(
                          _lift,
                          speed < -650 || (speed < 450 && _lift.value > .34)
                              ? 1
                              : 0,
                        );
                      },
                      child: MetroTheme(
                        data: MetroTheme.of(context)
                            .copyWith(brightness: Brightness.dark),
                        child: widget.lockScreen,
                      ),
                    ),
                  ),
                ),
              if (!widget.locked || widget.allowWhileLocked)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 23,
                  child: IgnorePointer(
                    ignoring: _visible,
                    child: Semantics(
                      container: true,
                      label: 'open action center',
                      onTap: () {
                        _show();
                        _settle(_shade, 1);
                      },
                      child: drag(const SizedBox.expand()),
                    ),
                  ),
                ),
              if (_visible) ...[
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _close,
                  child: const ColoredBox(color: Color(0x66000000)),
                ),
                Align(
                  alignment: Alignment.topCenter,
                  child: AnimatedBuilder(
                    animation: _shade,
                    child: MetroTheme(
                      data: MetroTheme.of(context)
                          .copyWith(brightness: Brightness.dark),
                      child: widget.actionCenter(_close),
                    ),
                    builder: (context, child) => SizedBox(
                      height: height * _shade.value,
                      child: drag(
                        ClipRect(
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Positioned(
                                left: 0,
                                right: 0,
                                top: 0,
                                height: height,
                                child: child!,
                              ),
                              Positioned(
                                bottom: 0,
                                left: 0,
                                right: 0,
                                child: Semantics(
                                  label: 'close action center',
                                  button: true,
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: _close,
                                    child: Container(
                                      height: 22,
                                      color: const Color(0xff202020),
                                      alignment: Alignment.center,
                                      child: Container(
                                        width: 42,
                                        height: 3,
                                        color: const Color(0xffbbbbbb),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
