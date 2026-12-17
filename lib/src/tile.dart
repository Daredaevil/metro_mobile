import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'fonts.dart';

/// Start-screen size. A wide tile is two medium tiles across, and a medium
/// tile is two small tiles across.
enum MetroTileSize { small, medium, wide }

/// How a [MetroTile] lives. Small tiles stay still.
enum MetroTileKind { iconic, flip, cycle }

/// One face of a [MetroTile].
class MetroTileFace {
  /// A flat face. [title] sits along the bottom on a medium or wide tile.
  const MetroTileFace({
    this.title,
    this.detail,
    this.count,
    this.icon,
    this.background = const Color(0xFF1F1F1F),
    this.foreground = const Color(0xFFFFFFFF),
  });

  /// Short name along the bottom.
  final String? title;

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
/// turns to the next face. [MetroTileKind.cycle] fades to the next face.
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
    this.title,
    this.detail,
    this.count,
    this.icon,
    this.background = const Color(0xFF1F1F1F),
    this.foreground = const Color(0xFFFFFFFF),
    this.interval = const Duration(seconds: 5),
    this.onPressed,
  });

  /// Small, medium, or wide.
  final MetroTileSize size;

  /// Iconic, flip, or cycle.
  final MetroTileKind kind;

  /// Faces for a flip or a cycle. The first face is showing at the start.
  final List<MetroTileFace> faces;

  /// Iconic title.
  final String? title;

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

  /// Called when the tile is tapped.
  final VoidCallback? onPressed;

  @override
  State<MetroTile> createState() => _MetroTileState();
}

class _MetroTileState extends State<MetroTile>
    with SingleTickerProviderStateMixin {
  static const Duration _turn = Duration(milliseconds: 420);

  late final AnimationController _motion;
  Timer? _hold;
  int _index = 0;
  bool _armed = false;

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
    if (_armed) return;
    _armed = true;
    _arm();
  }

  @override
  void didUpdateWidget(MetroTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    final faces = _faces;
    if (_index >= faces.length) _index = 0;
    if (oldWidget.kind != widget.kind ||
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
    return !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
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
      if (!mounted) return;
      final count = _faces.length;
      if (count < 2) return;
      _index = (_index + 1) % count;
      _motion.value = 0;
      _arm();
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final faces = _faces;
    final index = _index.clamp(0, faces.length - 1);
    final next = faces.length < 2 ? index : (index + 1) % faces.length;
    final turning = _motion.value;
    final Widget shown;
    if (!_live || turning == 0) {
      shown = _Face(face: faces[index], size: widget.size);
    } else if (widget.kind == MetroTileKind.cycle) {
      shown = Stack(
        fit: StackFit.expand,
        children: [
          _Face(face: faces[index], size: widget.size),
          Opacity(
            opacity: Curves.easeOutCubic.transform(turning),
            child: _Face(face: faces[next], size: widget.size),
          ),
        ],
      );
    } else {
      final angle = turning * math.pi;
      final back = turning >= 0.5;
      final shownAngle = back ? angle - math.pi : angle;
      shown = Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0014)
          ..rotateY(shownAngle),
        child: _Face(
          face: back ? faces[next] : faces[index],
          size: widget.size,
        ),
      );
    }

    final label = faces[index].title ?? faces[index].count;
    return ClipRect(
      child: Semantics(
        button: widget.onPressed != null,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onPressed,
          child: SizedBox.expand(child: shown),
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
    return ColoredBox(
      color: face.background,
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: size == MetroTileSize.small ? _small() : _large(),
      ),
    );
  }

  Widget _small() {
    final count = face.count;
    if (face.icon != null) return Center(child: face.icon);
    return Center(
      child: Text(
        count ?? '',
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.clip,
        style: metroText(
          size: 20,
          weight: FontWeight.w200,
          color: face.foreground,
          height: 1,
        ),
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
        if (face.icon != null) face.icon!,
        const Spacer(),
        if (count != null)
          Text(
            count,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.clip,
            style: metroText(
              size: size == MetroTileSize.wide ? 48 : 36,
              weight: FontWeight.w200,
              color: face.foreground,
              height: 1,
            ),
          ),
        if (title != null)
          Text(
            title,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.clip,
            style: metroText(
              size: 18,
              weight: FontWeight.w300,
              color: face.foreground,
              height: 1.1,
            ),
          ),
        if (detail != null)
          Text(
            detail,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.clip,
            style: metroText(
              size: 14,
              weight: FontWeight.w300,
              color: const Color(0xB3FFFFFF),
              height: 1.2,
            ),
          ),
      ],
    );
  }
}
