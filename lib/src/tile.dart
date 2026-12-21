import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'fonts.dart';
import 'navigation.dart';
import 'start_wallpaper.dart';

/// Start-screen size. A wide tile is two medium tiles across, and a medium
/// tile is two small tiles across.
enum MetroTileSize { small, medium, wide }

/// How a [MetroTile] lives. Small tiles stay still.
enum MetroTileKind { iconic, flip, cycle }

/// One face of a [MetroTile].
class MetroTileFace {
  /// A flat face. [title] sits along the bottom on a medium or wide tile.
  const MetroTileFace({
    this.content,
    this.title,
    this.detail,
    this.count,
    this.icon,
    this.background = const Color(0xFF1F1F1F),
    this.foreground = const Color(0xFFFFFFFF),
  });

  /// Short name along the bottom.
  final String? title;

  /// Edge-to-edge artwork behind the label on medium and wide tiles.
  final Widget? content;

  /// Gray line under [title].
  final String? detail;

  /// Large figure, used by an iconic tile.
  final String? count;

  /// Small mark in the top left, or the whole of a small tile.
  final Widget? icon;

  /// Flat fill. No gradient.
  final Color background;

  /// Color of [title] and [count].
  final Color foreground;
}

/// A Lumia start tile.
///
/// [MetroTileKind.iconic] shows a count and a title. [MetroTileKind.flip]
/// turns to the next face. [MetroTileKind.cycle] slides to the next face.
/// The turn waits [interval], then eases out. A small tile shows its icon
/// or count and does not turn.
///
/// The parent gives the tile its box. [MetroTileGrid] does that.
class MetroTile extends StatefulWidget {
  /// Tile of [size]. Iconic tiles read [title], [count], and [icon]. Flip and
  /// cycle tiles read [faces].
  const MetroTile({
    super.key,
    required this.size,
    this.kind = MetroTileKind.iconic,
    this.faces = const <MetroTileFace>[],
    this.content,
    this.title,
    this.detail,
    this.count,
    this.icon,
    this.background = const Color(0xFF1F1F1F),
    this.foreground = const Color(0xFFFFFFFF),
    this.interval = const Duration(seconds: 5),
    this.onPressed,
    this.destination,
  }) : assert(destination == null || onPressed == null);

  /// Small, medium, or wide.
  final MetroTileSize size;

  /// Iconic, flip, or cycle.
  final MetroTileKind kind;

  /// Faces for a flip or a cycle. The first face is showing at the start.
  final List<MetroTileFace> faces;

  /// Iconic title.
  final String? title;

  /// Edge-to-edge artwork behind the label on medium and wide tiles.
  final Widget? content;

  /// Iconic gray line.
  final String? detail;

  /// Iconic count.
  final String? count;

  /// Iconic mark.
  final Widget? icon;

  /// Iconic fill.
  final Color background;

  /// Iconic title and count color.
  final Color foreground;

  /// How long a face stays before the next turn.
  final Duration interval;

  /// Page to open with a staggered grid launch. Mutually exclusive with onPressed.
  final WidgetBuilder? destination;

  /// Called when the tile is tapped.
  final VoidCallback? onPressed;

  /// Preserve the identity, faces and launch action during a Start edit.
  MetroTile withSize(MetroTileSize size) => MetroTile(
    key: key,
    size: size,
    kind: kind,
    faces: faces,
    title: title,
    detail: detail,
    count: count,
    icon: icon,
    content: content,
    background: background,
    foreground: foreground,
    interval: interval,
    onPressed: onPressed,
    destination: destination,
  );

  @override
  State<MetroTile> createState() => _MetroTileState();
}

/// Grid setting for ambient updates, independent of press and edit motion.
class TileActivity extends InheritedWidget {
  const TileActivity({super.key, required this.enabled, required super.child});
  final bool enabled;
  @override
  bool updateShouldNotify(TileActivity oldWidget) =>
      oldWidget.enabled != enabled;
}

class _MetroTileState extends State<MetroTile>
    with SingleTickerProviderStateMixin {
  static const Duration _turn = Duration(milliseconds: 420);

  late final AnimationController _motion;
  Timer? _hold;
  int _index = 0;
  bool _enabled = false;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(vsync: this, duration: _turn)
      ..addStatusListener(_onStatus)
      ..addListener(() {
        if (mounted) setState(() {});
      });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled =
        (context.dependOnInheritedWidgetOfExactType<TileActivity>()?.enabled ??
            true) &&
        TickerMode.valuesOf(context).enabled &&
        !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    if (enabled == _enabled) return;
    _enabled = enabled;
    if (!enabled) _motion.reset();
    _arm();
  }

  @override
  void didUpdateWidget(MetroTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onPressed == null && widget.destination == null) _press = null;
    final faces = _faces;
    if (_index >= faces.length) _index = 0;
    if (oldWidget.faces.length != widget.faces.length ||
        oldWidget.kind != widget.kind ||
        oldWidget.interval != widget.interval ||
        oldWidget.size != widget.size) {
      _motion.value = 0;
      _arm();
    }
  }

  @override
  void dispose() {
    _hold?.cancel();
    _motion.dispose();
    super.dispose();
  }

  List<MetroTileFace> get _faces {
    if (widget.kind == MetroTileKind.iconic || widget.faces.isEmpty) {
      return <MetroTileFace>[
        MetroTileFace(
          content: widget.content,
          title: widget.title,
          detail: widget.detail,
          count: widget.count,
          icon: widget.icon,
          background: widget.background,
          foreground: widget.foreground,
        ),
      ];
    }
    return widget.faces;
  }

  bool get _live {
    if (widget.size == MetroTileSize.small) return false;
    if (widget.kind == MetroTileKind.iconic) return false;
    if (_faces.length < 2) return false;
    return _enabled;
  }

  void _arm() {
    _hold?.cancel();
    if (!mounted || !_live) return;
    _hold = Timer(widget.interval, () {
      if (!mounted || !_live) return;
      _motion.forward(from: 0);
    });
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_motion.isCompleted) return;
      final count = _faces.length;
      if (count < 2) return;
      _index = (_index + 1) % count;
      _motion.value = 0;
      _arm();
      setState(() {});
    });
  }

  Offset? _press;

  void _open() {
    final target = context.findAncestorWidgetOfExactType<TileLaunchTarget>();
    final builder = widget.destination!;
    if (target != null) {
      target.launch(builder);
    } else {
      Navigator.of(context).push(MetroPageRoute<void>(builder: builder));
    }
  }

  void _pressAt(TapDownDetails details) {
    final size = context.size!;
    if (size.isEmpty) return;
    final local = details.localPosition;
    setState(() {
      _press = Offset(
        2 * local.dx / size.width - 1,
        2 * local.dy / size.height - 1,
      );
    });
  }

  void _release() => setState(() => _press = null);

  @override
  Widget build(BuildContext context) {
    final faces = _faces;
    final index = widget.size == MetroTileSize.small
        ? 0
        : _index.clamp(0, faces.length - 1);
    final next = faces.length < 2 ? index : (index + 1) % faces.length;
    final turning = _motion.value;
    final Widget shown;
    if (!_live || turning == 0) {
      shown = _Face(face: faces[index], size: widget.size);
    } else if (widget.kind == MetroTileKind.cycle) {
      final offset = Curves.easeInOutCubic.transform(turning);
      shown = Stack(
        fit: StackFit.expand,
        children: [
          FractionalTranslation(
            translation: Offset(0, -offset),
            child: _Face(face: faces[index], size: widget.size),
          ),
          FractionalTranslation(
            translation: Offset(0, 1 - offset),
            child: _Face(face: faces[next], size: widget.size),
          ),
        ],
      );
    } else {
      final angle = Curves.easeInOut.transform(turning) * math.pi;
      final back = turning >= 0.5;
      final shownAngle = back ? angle - math.pi : angle;
      shown = Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0014)
          ..rotateX(-shownAngle),
        child: _Face(
          face: back ? faces[next] : faces[index],
          size: widget.size,
        ),
      );
    }

    final interactive = widget.onPressed != null || widget.destination != null;
    final tilt = interactive && !MediaQuery.disableAnimationsOf(context);
    final press = _press;
    final transform = Matrix4.identity();
    if (press != null && tilt) {
      transform
        ..setEntry(3, 2, 0.0012)
        ..rotateX(press.dy * 0.12)
        ..rotateY(-press.dx * 0.12)
        ..scaleByDouble(0.965, 0.965, 1, 1);
    }

    final face = TickerMode(enabled: _enabled, child: shown);
    final label = faces[index].title ?? faces[index].count;
    return ClipRect(
      child: Semantics(
        button: interactive,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.destination == null ? widget.onPressed : _open,
          onTapDown: tilt ? _pressAt : null,
          onTapUp: tilt ? (_) => _release() : null,
          onTapCancel: tilt ? _release : null,
          child: tilt
              ? AnimatedContainer(
                  duration: Duration(milliseconds: press == null ? 150 : 65),
                  curve: Curves.easeOutCubic,
                  transformAlignment: Alignment.center,
                  transform: transform,
                  child: SizedBox.expand(child: face),
                )
              : SizedBox.expand(child: face),
        ),
      ),
    );
  }
}

class _Face extends StatelessWidget {
  const _Face({required this.face, required this.size});

  final MetroTileFace face;
  final MetroTileSize size;

  @override
  Widget build(BuildContext context) {
    final window = face.background.a < 1
        ? StartWallpaper.window(context)
        : null;
    final fill =
        window != null && identical(face.background, MetroColors.startTile)
        ? const Color(0x37000000)
        : face.background.resolveMetro(context);
    return MetroTheme(
      data: MetroTheme.of(context).copyWith(brightness: Brightness.dark),
      child: ColoredBox(
        color: fill,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (window != null) ...[window, ColoredBox(color: fill)],
            if (size != MetroTileSize.small && face.content != null)
              face.content!,
            Padding(
              padding: const EdgeInsets.all(9),
              child: size == MetroTileSize.small ? _small() : _large(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _small() {
    final count = face.count;
    if (face.icon != null) return Center(child: face.icon);
    if (count == null && face.title != null) {
      return FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          face.title!,
          style: MetroTypography.secondary.style(face.foreground),
        ),
      );
    }
    return Center(
      child: Text(
        count ?? '',
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.clip,
        style: MetroTypography.control.style(face.foreground),
      ),
    );
  }

  Widget _large() {
    final title = face.title;
    final detail = face.detail;
    final count = face.count;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (face.icon != null && face.content == null)
                    Transform.scale(scale: 1.45, child: face.icon!),
                  if (face.icon != null && count != null)
                    const SizedBox(width: 14),
                  if (count != null)
                    Text(
                      count,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.clip,
                      style:
                          (size == MetroTileSize.wide
                                  ? MetroTypography.wideTileCount
                                  : MetroTypography.tileCount)
                              .style(face.foreground),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (title != null)
          Text(
            title,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.clip,
            style: MetroTypography.secondary.style(face.foreground),
          ),
        if (detail != null)
          Text(
            detail,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.clip,
            style: MetroTypography.caption.style(const Color(0xB3FFFFFF)),
          ),
      ],
    );
  }
}
