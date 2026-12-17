import 'package:flutter/widgets.dart';

/// A flat glyph for [MetroCommand].
enum MetroIconKind { add, search, pin }

/// A flat white glyph. Apps can also pass any widget as a command icon.
class MetroIcon extends StatelessWidget {
  /// Draws [kind] in [color] at [size].
  const MetroIcon(
    this.kind, {
    super.key,
    this.color = const Color(0xFFFFFFFF),
    this.size = 26,
  });

  /// Which glyph to draw.
  final MetroIconKind kind;

  /// Stroke color.
  final Color color;

  /// Width and height of the glyph.
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _IconPainter(kind, color),
    );
  }
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.kind, this.color);

  final MetroIconKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.7
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;
    final center = Offset(size.width / 2, size.height / 2);
    switch (kind) {
      case MetroIconKind.add:
        canvas.drawLine(center.translate(0, -8), center.translate(0, 8), paint);
        canvas.drawLine(center.translate(-8, 0), center.translate(8, 0), paint);
      case MetroIconKind.search:
        canvas.drawCircle(center.translate(-2, -2), 6.5, paint);
        canvas.drawLine(center.translate(3, 3), center.translate(9, 9), paint);
      case MetroIconKind.pin:
        canvas.drawCircle(center.translate(0, -4), 4.5, paint);
        canvas.drawLine(
          center.translate(0, 0.5),
          center.translate(0, 10),
          paint,
        );
    }
  }

  @override
  bool shouldRepaint(_IconPainter oldDelegate) {
    return oldDelegate.kind != kind || oldDelegate.color != color;
  }
}
