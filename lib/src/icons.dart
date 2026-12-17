import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// A flat glyph for [MetroCommand].
enum MetroIconKind {
  add,
  search,
  pin,
  back,
  close,
  delete,
  refresh,
  share,
  camera,
  mail,
  phone,
  message,
  settings,
  favorite,
  contact,
  photo,
  calendar,
  clock,
  accept,
  home,
  edit,
  folder,
  download,
  upload,
  play,
  pause,
  list,
  grid,
  info,
  link,
  eye,
  bookmark,
  document,
  chevron,
  chevronRight,
}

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
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.width / 26);
    switch (kind) {
      case MetroIconKind.add:
        canvas.drawLine(const Offset(0, -8), const Offset(0, 8), paint);
        canvas.drawLine(const Offset(-8, 0), const Offset(8, 0), paint);
      case MetroIconKind.search:
        canvas.drawCircle(const Offset(-2, -2), 6.5, paint);
        canvas.drawLine(const Offset(3, 3), const Offset(9, 9), paint);
      case MetroIconKind.pin:
        canvas.drawCircle(const Offset(0, -4), 4.5, paint);
        canvas.drawLine(const Offset(0, 0.5), const Offset(0, 10), paint);
      case MetroIconKind.back:
        canvas.drawLine(const Offset(4, -8), const Offset(-4, 0), paint);
        canvas.drawLine(const Offset(-4, 0), const Offset(4, 8), paint);
      case MetroIconKind.close:
        canvas.drawLine(const Offset(-7, -7), const Offset(7, 7), paint);
        canvas.drawLine(const Offset(-7, 7), const Offset(7, -7), paint);
      case MetroIconKind.delete:
        canvas.drawLine(const Offset(-3, -9), const Offset(3, -9), paint);
        canvas.drawLine(const Offset(-3, -9), const Offset(-3, -6), paint);
        canvas.drawLine(const Offset(3, -9), const Offset(3, -6), paint);
        canvas.drawLine(const Offset(-7, -6), const Offset(7, -6), paint);
        canvas.drawLine(const Offset(-6, -6), const Offset(-5, 9), paint);
        canvas.drawLine(const Offset(6, -6), const Offset(5, 9), paint);
        canvas.drawLine(const Offset(-5, 9), const Offset(5, 9), paint);
        canvas.drawLine(const Offset(-2, -3), const Offset(-2, 6), paint);
        canvas.drawLine(const Offset(2, -3), const Offset(2, 6), paint);
      case MetroIconKind.refresh:
        canvas.drawArc(
          Rect.fromCircle(center: Offset.zero, radius: 7),
          0.7,
          5,
          false,
          paint,
        );
        canvas.drawLine(const Offset(6, -5), const Offset(7, 0), paint);
        canvas.drawLine(const Offset(7, 0), const Offset(2, 0), paint);
      case MetroIconKind.share:
        canvas.drawCircle(const Offset(0, -6), 2.2, paint);
        canvas.drawCircle(const Offset(-6, 5), 2.2, paint);
        canvas.drawCircle(const Offset(6, 5), 2.2, paint);
        canvas.drawLine(
          const Offset(-1.2, -4.2),
          const Offset(-4.6, 3.2),
          paint,
        );
        canvas.drawLine(const Offset(1.2, -4.2), const Offset(4.6, 3.2), paint);
        canvas.drawLine(const Offset(-3.8, 5), const Offset(3.8, 5), paint);
      case MetroIconKind.camera:
        canvas.drawRect(const Rect.fromLTRB(-8, -3, 8, 8), paint);
        canvas.drawCircle(const Offset(0, 2.5), 3, paint);
        canvas.drawLine(const Offset(-4, -3), const Offset(-2, -7), paint);
        canvas.drawLine(const Offset(-2, -7), const Offset(3, -7), paint);
        canvas.drawLine(const Offset(3, -7), const Offset(4, -3), paint);
      case MetroIconKind.mail:
        canvas.drawRect(const Rect.fromLTRB(-9, -6, 9, 7), paint);
        canvas.drawLine(const Offset(-9, -6), Offset.zero, paint);
        canvas.drawLine(const Offset(9, -6), Offset.zero, paint);
      case MetroIconKind.phone:
        canvas.drawCircle(const Offset(6, -6), 3, paint);
        canvas.drawCircle(const Offset(-6, 6), 3, paint);
        canvas.drawLine(
          const Offset(3.6, -3.6),
          const Offset(-3.6, 3.6),
          paint,
        );
      case MetroIconKind.message:
        canvas.drawRect(const Rect.fromLTRB(-8, -7, 8, 4), paint);
        canvas.drawLine(const Offset(-4, 4), const Offset(-1, 8), paint);
        canvas.drawLine(const Offset(-1, 8), const Offset(2, 4), paint);
      case MetroIconKind.settings:
        canvas.drawLine(const Offset(-9, -6), const Offset(9, -6), paint);
        canvas.drawLine(const Offset(-9, 0), const Offset(9, 0), paint);
        canvas.drawLine(const Offset(-9, 6), const Offset(9, 6), paint);
        canvas.drawRect(const Rect.fromLTRB(-2, -8, 2, -4), paint);
        canvas.drawRect(const Rect.fromLTRB(2, -2, 6, 2), paint);
        canvas.drawRect(const Rect.fromLTRB(-6, 4, -2, 8), paint);
      case MetroIconKind.favorite:
        canvas.drawPath(_star(), paint);
      case MetroIconKind.contact:
        canvas.drawCircle(const Offset(0, -5), 3.6, paint);
        canvas.drawArc(
          const Rect.fromLTWH(-8, 2, 16, 14),
          math.pi,
          -math.pi,
          false,
          paint,
        );
      case MetroIconKind.photo:
        canvas.drawRect(const Rect.fromLTRB(-9, -7, 9, 8), paint);
        canvas.drawCircle(const Offset(4, -3), 1.5, paint);
        canvas.drawLine(const Offset(-7, 5), const Offset(-2, 0), paint);
        canvas.drawLine(const Offset(-2, 0), const Offset(2, 4), paint);
        canvas.drawLine(const Offset(2, 4), const Offset(7, -1), paint);
      case MetroIconKind.calendar:
        canvas.drawRect(const Rect.fromLTRB(-8, -6, 8, 9), paint);
        canvas.drawLine(const Offset(-8, -2), const Offset(8, -2), paint);
        canvas.drawLine(const Offset(-4, -6), const Offset(-4, -9), paint);
        canvas.drawLine(const Offset(4, -6), const Offset(4, -9), paint);
      case MetroIconKind.clock:
        canvas.drawCircle(Offset.zero, 8, paint);
        canvas.drawLine(Offset.zero, const Offset(0, -5), paint);
        canvas.drawLine(Offset.zero, const Offset(4, 2), paint);
      case MetroIconKind.accept:
        final path = Path()
          ..moveTo(-6, 0)
          ..lineTo(-2, 5)
          ..lineTo(7, -6);
        canvas.drawPath(path, paint);
      case MetroIconKind.home:
        canvas.drawLine(const Offset(-8, 0), Offset.zero, paint);
        canvas.drawLine(Offset.zero, const Offset(8, 0), paint);
        canvas.drawLine(const Offset(-8, 0), const Offset(0, -8), paint);
        canvas.drawLine(const Offset(0, -8), const Offset(8, 0), paint);
        canvas.drawRect(const Rect.fromLTRB(-6, 0, 6, 8), paint);
      case MetroIconKind.edit:
        canvas.drawLine(const Offset(-7, 7), const Offset(7, -7), paint);
        canvas.drawLine(const Offset(-8, 3), const Offset(-3, 8), paint);
      case MetroIconKind.folder:
        canvas.drawRect(const Rect.fromLTRB(-8, -2, 8, 8), paint);
        canvas.drawLine(const Offset(-8, -2), const Offset(-2, -2), paint);
        canvas.drawLine(const Offset(-2, -2), const Offset(-2, -6), paint);
        canvas.drawLine(const Offset(-2, -6), const Offset(3, -6), paint);
        canvas.drawLine(const Offset(3, -6), const Offset(3, -2), paint);
      case MetroIconKind.download:
        canvas.drawLine(const Offset(0, -8), const Offset(0, 3), paint);
        canvas.drawLine(const Offset(-5, 0), const Offset(0, 5), paint);
        canvas.drawLine(const Offset(5, 0), const Offset(0, 5), paint);
        canvas.drawLine(const Offset(-7, 8), const Offset(7, 8), paint);
      case MetroIconKind.upload:
        canvas.drawLine(const Offset(0, 4), const Offset(0, -5), paint);
        canvas.drawLine(const Offset(-5, -2), const Offset(0, -7), paint);
        canvas.drawLine(const Offset(5, -2), const Offset(0, -7), paint);
        canvas.drawLine(const Offset(-7, 8), const Offset(7, 8), paint);
      case MetroIconKind.play:
        canvas.drawPath(
          Path()
            ..moveTo(-5, -7)
            ..lineTo(-5, 7)
            ..lineTo(7, 0)
            ..close(),
          paint,
        );
      case MetroIconKind.pause:
        canvas.drawRect(const Rect.fromLTRB(-6, -7, -2, 7), paint);
        canvas.drawRect(const Rect.fromLTRB(2, -7, 6, 7), paint);
      case MetroIconKind.list:
        canvas.drawLine(const Offset(-8, -6), const Offset(8, -6), paint);
        canvas.drawLine(const Offset(-8, 0), const Offset(8, 0), paint);
        canvas.drawLine(const Offset(-8, 6), const Offset(8, 6), paint);
      case MetroIconKind.grid:
        canvas.drawRect(const Rect.fromLTRB(-8, -8, -1, -1), paint);
        canvas.drawRect(const Rect.fromLTRB(1, -8, 8, -1), paint);
        canvas.drawRect(const Rect.fromLTRB(-8, 1, -1, 8), paint);
        canvas.drawRect(const Rect.fromLTRB(1, 1, 8, 8), paint);
      case MetroIconKind.info:
        canvas.drawCircle(Offset.zero, 8, paint);
        canvas.drawCircle(const Offset(0, -3.5), 0.8, paint);
        canvas.drawLine(const Offset(0, -1), const Offset(0, 5), paint);
      case MetroIconKind.link:
        canvas.drawRect(const Rect.fromLTRB(-8, -2, 2, 7), paint);
        canvas.drawRect(const Rect.fromLTRB(-2, -7, 8, 2), paint);
      case MetroIconKind.eye:
        canvas.drawLine(const Offset(-8, 0), const Offset(-3, -4), paint);
        canvas.drawLine(const Offset(-3, -4), const Offset(3, -4), paint);
        canvas.drawLine(const Offset(3, -4), const Offset(8, 0), paint);
        canvas.drawLine(const Offset(8, 0), const Offset(3, 4), paint);
        canvas.drawLine(const Offset(3, 4), const Offset(-3, 4), paint);
        canvas.drawLine(const Offset(-3, 4), const Offset(-8, 0), paint);
        canvas.drawCircle(Offset.zero, 2, paint);
      case MetroIconKind.bookmark:
        canvas.drawLine(const Offset(-6, -8), const Offset(6, -8), paint);
        canvas.drawLine(const Offset(6, -8), const Offset(6, 8), paint);
        canvas.drawLine(const Offset(6, 8), Offset.zero, paint);
        canvas.drawLine(Offset.zero, const Offset(-6, 8), paint);
        canvas.drawLine(const Offset(-6, 8), const Offset(-6, -8), paint);
      case MetroIconKind.document:
        canvas.drawRect(const Rect.fromLTRB(-7, -8, 7, 8), paint);
        canvas.drawLine(const Offset(-4, -3), const Offset(4, -3), paint);
        canvas.drawLine(const Offset(-4, 0), const Offset(4, 0), paint);
        canvas.drawLine(const Offset(-4, 3), const Offset(2, 3), paint);
      case MetroIconKind.chevron:
        canvas.drawLine(const Offset(-6, -3), const Offset(0, 4), paint);
        canvas.drawLine(const Offset(0, 4), const Offset(6, -3), paint);
      case MetroIconKind.chevronRight:
        canvas.drawLine(const Offset(-3, -6), const Offset(4, 0), paint);
        canvas.drawLine(const Offset(4, 0), const Offset(-3, 6), paint);
    }
    canvas.restore();
  }

  Path _star() {
    const points = <Offset>[
      Offset(0, -9),
      Offset(2.2, -3),
      Offset(8.6, -2.6),
      Offset(3.6, 1.6),
      Offset(5.2, 8),
      Offset(0, 4.4),
      Offset(-5.2, 8),
      Offset(-3.6, 1.6),
      Offset(-8.6, -2.6),
      Offset(-2.2, -3),
    ];
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    return path..close();
  }

  @override
  bool shouldRepaint(_IconPainter oldDelegate) {
    return oldDelegate.kind != kind || oldDelegate.color != color;
  }
}
