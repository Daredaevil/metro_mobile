import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'theme.dart';

/// A ring of dots for a wait with no known end.
///
/// Six dots chase around the ring at a steady rate.
class MetroProgressRing extends StatefulWidget {
  /// Ring of [size]. The dots are [color], cobalt by default.
  const MetroProgressRing({
    super.key,
    this.size = 48,
    this.color = MetroColors.accent,
  });

  /// Width and height.
  final double size;

  /// Dot color at full strength.
  final Color color;

  @override
  State<MetroProgressRing> createState() => _MetroProgressRingState();
}

class _MetroProgressRingState extends State<MetroProgressRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin;

  @override
  void initState() {
    super.initState();
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'progress',
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _spin,
          builder: (BuildContext context, Widget? child) {
            return CustomPaint(
              painter: _RingPainter(
                _spin.value,
                widget.color.resolveMetro(context),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.turn, this.color);

  final double turn;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.34;
    final dot = size.width * 0.07;
    const count = 6;
    final head = turn * count;
    for (var i = 0; i < count; i++) {
      final angle = (i / count) * math.pi * 2 - math.pi / 2;
      var distance = (i - head) % count;
      if (distance < 0) distance += count;
      final nearest = distance > count / 2 ? count - distance : distance;
      final opacity = (1 - nearest / (count / 2)).clamp(0.18, 1.0).toDouble();
      final paint = Paint()
        ..color = color.withValues(alpha: opacity)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        center + Offset(math.cos(angle), math.sin(angle)) * radius,
        dot,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) {
    return oldDelegate.turn != turn || oldDelegate.color != color;
  }
}
