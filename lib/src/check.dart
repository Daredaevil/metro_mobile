import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'fonts.dart';

/// A leading square check with an accent fill while pressed.
class MetroCheck extends StatefulWidget {
  /// Check titled [label]. [onChanged] receives the next value. A null
  /// [onChanged] leaves the check inert.
  const MetroCheck({
    super.key,
    required this.label,
    required this.value,
    this.onChanged,
    this.color = MetroColors.foreground,
    this.labelColor = MetroColors.foreground,
  });

  /// Text beside the mark.
  final String label;

  /// Whether the check is on.
  final bool value;

  /// Called with the next value when the row is tapped.
  final ValueChanged<bool>? onChanged;

  /// Color of the check mark.
  final Color color;

  /// Color of [label].
  final Color labelColor;

  @override
  State<MetroCheck> createState() => _MetroCheckState();
}

class _MetroCheckState extends State<MetroCheck> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onChanged != null;
    const muted = Color(0xFF777777);
    return Semantics(
      checked: widget.value,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
        onTap: enabled ? () => widget.onChanged!(!widget.value) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              SizedBox.square(
                dimension: 24,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: enabled && _pressed
                        ? MetroTheme.of(context).accentColor
                        : null,
                    border: Border.all(
                      color: enabled
                          ? MetroTheme.of(context).foreground
                          : muted,
                      width: 2,
                    ),
                  ),
                  child: widget.value
                      ? CustomPaint(
                          key: const ValueKey<String>('metro-check-mark'),
                          painter: _CheckMark(
                            enabled
                                ? widget.color.resolveMetro(context)
                                : muted,
                          ),
                        )
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.label,
                  style: MetroTypography.control.style(
                    enabled ? widget.labelColor.resolveMetro(context) : muted,
                  ),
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
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;
    final path = Path()
      ..moveTo(size.width * 0.19, size.height * 0.5)
      ..lineTo(size.width * 0.42, size.height * 0.72)
      ..lineTo(size.width * 0.82, size.height * 0.24);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CheckMark oldDelegate) => oldDelegate.color != color;
}
