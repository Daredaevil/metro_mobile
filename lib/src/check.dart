import 'package:flutter/widgets.dart';

import 'colors.dart';
import 'fonts.dart';

/// A labeled check. The label sits on the left. A square outline sits on the
/// right, and a cobalt check appears inside it when [value] is on.
class MetroCheck extends StatelessWidget {
  /// Check titled [label]. [onChanged] receives the next value. A null
  /// [onChanged] leaves the check inert.
  const MetroCheck({
    super.key,
    required this.label,
    required this.value,
    this.onChanged,
    this.color = metroAccent,
    this.labelColor = const Color(0xFFFFFFFF),
  });

  /// Text on the left.
  final String label;

  /// Whether the check is on.
  final bool value;

  /// Called with the next value when the row is tapped.
  final ValueChanged<bool>? onChanged;

  /// Color of the check mark.
  final Color color;

  /// Color of [label].
  final Color labelColor;

  static const double _box = 22;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    return Semantics(
      toggled: value,
      label: label,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => onChanged?.call(!value) : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.clip,
                  style: metroText(
                    size: 24,
                    weight: FontWeight.w200,
                    color: enabled ? labelColor : const Color(0xFF808080),
                    height: 1.1,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: _box,
                height: _box,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFFFFFFFF),
                      width: 2,
                    ),
                  ),
                  child: value
                      ? CustomPaint(
                          key: const ValueKey<String>('metro-check-mark'),
                          painter: _CheckMark(color),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckMark extends CustomPainter {
  const _CheckMark(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;
    final path = Path()
      ..moveTo(size.width * 0.22, size.height * 0.52)
      ..lineTo(size.width * 0.42, size.height * 0.72)
      ..lineTo(size.width * 0.78, size.height * 0.28);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CheckMark oldDelegate) => oldDelegate.color != color;
}
