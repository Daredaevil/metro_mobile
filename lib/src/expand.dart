import 'package:flutter/widgets.dart';

import 'fonts.dart';

/// A section that opens downward.
///
/// The title stays put. A plus on the right loses its upright stroke as the
/// body grows. The motion eases out. There is no rule between sections.
class MetroExpand extends StatefulWidget {
  /// Section titled [title]. [initiallyExpanded] opens the body first.
  const MetroExpand({
    super.key,
    required this.title,
    required this.child,
    this.initiallyExpanded = false,
    this.onChanged,
  });

  /// Name of the section.
  final String title;

  /// Body shown while the section is open.
  final Widget child;

  /// Whether the body is open on the first frame.
  final bool initiallyExpanded;

  /// Called with the next open state.
  final ValueChanged<bool>? onChanged;

  @override
  State<MetroExpand> createState() => _MetroExpandState();
}

class _MetroExpandState extends State<MetroExpand>
    with SingleTickerProviderStateMixin {
  late final AnimationController _open;

  @override
  void initState() {
    super.initState();
    _open =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 220),
          value: widget.initiallyExpanded ? 1 : 0,
        )..addListener(() {
          if (mounted) setState(() {});
        });
  }

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_open.value == 0 || _open.status == AnimationStatus.reverse) {
      _open.forward();
      widget.onChanged?.call(true);
    } else {
      _open.reverse();
      widget.onChanged?.call(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: _open.value > 0.5,
          label: widget.title,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _toggle,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.clip,
                      style: metroText(
                        size: 24,
                        weight: FontWeight.w200,
                        color: const Color(0xFFFFFFFF),
                        height: 1.1,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedBuilder(
                    animation: _open,
                    builder: (BuildContext context, Widget? child) {
                      return CustomPaint(
                        size: const Size.square(16),
                        painter: _PlusMark(1 - _open.value),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        ClipRect(
          child: AnimatedBuilder(
            animation: _open,
            builder: (BuildContext context, Widget? child) {
              final t = Curves.easeOutCubic.transform(_open.value);
              return Align(
                alignment: Alignment.topCenter,
                heightFactor: t,
                child: child,
              );
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              child: DefaultTextStyle(
                style: metroText(
                  size: 18,
                  weight: FontWeight.w300,
                  color: const Color(0xFF808080),
                ),
                child: widget.child,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PlusMark extends CustomPainter {
  const _PlusMark(this.upright);

  /// 1 draws a plus. 0 draws only the crossbar.
  final double upright;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..strokeWidth = 1.7
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawLine(center.translate(-6, 0), center.translate(6, 0), paint);
    if (upright <= 0) return;
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(1, upright);
    canvas.drawLine(const Offset(0, -6), const Offset(0, 6), paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PlusMark oldDelegate) => oldDelegate.upright != upright;
}
