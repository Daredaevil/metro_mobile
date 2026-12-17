import 'package:flutter/widgets.dart';

import 'fonts.dart';

/// One sideways section of a [MetroHub].
class MetroHubSection {
  /// A section titled [title]. The hub draws that title in lowercase.
  const MetroHubSection({required this.title, required this.child});

  /// Section name.
  final String title;

  /// Body under the title. Give it a vertical scroller, not a sideways one.
  final Widget child;
}

/// A Lumia hub. Sections sit side by side, and the next title peeks in.
///
/// A drag follows the finger. The release eases to a section. The optional
/// [backdrop] drifts slower than the sections.
class MetroHub extends StatefulWidget {
  /// Hub over [sections]. [sections] must not be empty.
  const MetroHub({
    super.key,
    required this.sections,
    this.initialIndex = 0,
    this.onChanged,
    this.background = const Color(0xFF000000),
    this.backdrop,
    this.activeColor = const Color(0xFFFFFFFF),
    this.inactiveColor = const Color(0xB3FFFFFF),
  }) : assert(sections.length > 0, 'MetroHub needs at least one section.'),
       assert(
         initialIndex >= 0 && initialIndex < sections.length,
         'initialIndex must point at a section.',
       );

  /// Sections, in order.
  final List<MetroHubSection> sections;

  /// Section shown first.
  final int initialIndex;

  /// Called when a drag settles on a different section.
  final ValueChanged<int>? onChanged;

  /// Fill behind the sections.
  final Color background;

  /// Wide picture behind the sections. It moves at a slower rate.
  final Widget? backdrop;

  /// Color of the section under the finger's rest.
  final Color activeColor;

  /// Color of a section that is a full stride away.
  final Color inactiveColor;

  @override
  State<MetroHub> createState() => _MetroHubState();
}

class _MetroHubState extends State<MetroHub>
    with SingleTickerProviderStateMixin {
  static const double _titleSize = 48;
  static const double _peek = 48;
  static const double _left = 12;

  late final AnimationController _settle;
  double _offset = 0;
  double _from = 0;
  double _to = 0;
  double _viewport = 1;
  int _reported = 0;
  int? _pendingIndex;

  @override
  void initState() {
    super.initState();
    _reported = widget.initialIndex;
    _pendingIndex = widget.initialIndex;
    _settle = AnimationController(vsync: this)..addListener(_onTick);
  }

  @override
  void didUpdateWidget(MetroHub oldWidget) {
    super.didUpdateWidget(oldWidget);
    final max = _maxOffset;
    if (_offset > max) {
      _offset = max;
      _from = max;
      _to = max;
    }
  }

  @override
  void dispose() {
    _settle.dispose();
    super.dispose();
  }

  double get _sectionWidth {
    final width = _viewport - (widget.sections.length > 1 ? _peek : 0);
    return width <= 1 ? 1 : width;
  }

  double get _maxOffset {
    final last = widget.sections.length - 1;
    return last <= 0 ? 0 : last * _sectionWidth;
  }

  void _onTick() {
    if (!mounted) return;
    final t = Curves.easeOutCubic.transform(_settle.value.clamp(0.0, 1.0));
    setState(() {
      _offset = _settle.isCompleted ? _to : _from + (_to - _from) * t;
    });
    if (_settle.isCompleted) _report();
  }

  void _report() {
    final index = (_offset / _sectionWidth).round().clamp(
      0,
      widget.sections.length - 1,
    );
    if (index == _reported) return;
    _reported = index;
    widget.onChanged?.call(index);
  }

  void _stop() {
    if (_settle.isAnimating) _settle.stop();
  }

  void _glide(double target) {
    _stop();
    final max = _maxOffset;
    final clamped = target.clamp(0.0, max);
    if ((_offset - clamped).abs() < 0.5) {
      setState(() => _offset = clamped);
      _report();
      return;
    }
    _from = _offset;
    _to = clamped;
    final pages = ((_to - _from).abs() / _sectionWidth).clamp(0.0, 1.0);
    _settle.duration = Duration(milliseconds: (240 + pages * 280).round());
    _settle.forward(from: 0);
  }

  void _onDragStart(DragStartDetails details) => _stop();

  void _onDragUpdate(DragUpdateDetails details) {
    _stop();
    setState(() {
      _offset = _dragged(_offset, -details.delta.dx, _maxOffset);
    });
  }

  void _onDragEnd(DragEndDetails details) {
    final width = _sectionWidth;
    var index = (_offset / width).round();
    final vx = details.velocity.pixelsPerSecond.dx;
    if (vx < -700) index = (_offset / width).ceil();
    if (vx > 700) index = (_offset / width).floor();
    if (index < 0) index = 0;
    final last = widget.sections.length - 1;
    if (index > last) index = last;
    _glide(index * width);
  }

  TextStyle _titleStyle(Color color) {
    return metroText(
      size: _titleSize,
      weight: FontWeight.w200,
      color: color,
      height: 1,
      letterSpacing: -0.8,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final width = constraints.maxWidth;
        if (width != _viewport && width > 0) {
          _viewport = width;
          final pending = _pendingIndex;
          if (pending != null) {
            _offset = pending * _sectionWidth;
            _pendingIndex = null;
          }
        }
        final sectionWidth = _sectionWidth;
        final backdrop = widget.backdrop;
        final height = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : constraints.minHeight;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: _onDragStart,
          onHorizontalDragUpdate: _onDragUpdate,
          onHorizontalDragEnd: _onDragEnd,
          child: ColoredBox(
            color: widget.background,
            child: ClipRect(
              child: Stack(
                children: [
                  if (backdrop != null)
                    Positioned(
                      top: 0,
                      bottom: 0,
                      left: -_offset * 0.35,
                      width: width + _maxOffset * 0.35,
                      child: backdrop,
                    ),
                  OverflowBox(
                    alignment: Alignment.topLeft,
                    minWidth: 0,
                    maxWidth: double.infinity,
                    minHeight: height,
                    maxHeight: height,
                    child: Transform.translate(
                      offset: Offset(-_offset, 0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < widget.sections.length; i++)
                            _section(i, sectionWidth),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _section(int index, double width) {
    final distance = ((_offset - index * width).abs() / width).clamp(0.0, 1.0);
    final color = Color.lerp(
      widget.activeColor,
      widget.inactiveColor,
      distance,
    )!;
    final section = widget.sections[index];
    return SizedBox(
      width: width,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(_left, 8, _left, 8),
            child: Text(
              section.title.toLowerCase(),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.clip,
              style: _titleStyle(color),
            ),
          ),
          Expanded(
            child: DefaultTextStyle(
              style: metroText(
                size: 20,
                weight: FontWeight.w300,
                color: widget.activeColor,
              ),
              child: section.child,
            ),
          ),
        ],
      ),
    );
  }
}

double _dragged(double offset, double delta, double max) {
  final proposed = offset + delta;
  if (proposed >= 0 && proposed <= max) return proposed;
  final returning = (offset < 0 && delta > 0) || (offset > max && delta < 0);
  if (!returning) return offset + delta * 0.28;
  final next = offset + delta;
  if (next < 0 || next > max) return next;
  return next.clamp(0.0, max);
}
