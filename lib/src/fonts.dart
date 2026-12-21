import 'package:flutter/widgets.dart';

/// Shared phone text styles. Sizes are logical pixels before system scaling.
enum MetroTypography {
  appName(15, FontWeight.w600, 1.2, 0.2),
  pivot(56, FontWeight.w300, 1.05, -1.4),
  hub(42, FontWeight.w300, 1.1, -0.9),
  page(36, FontWeight.w300, 1.1, -0.7),
  title(28, FontWeight.w300, 1.15, -0.45),
  control(20, FontWeight.w400, 1.2),
  body(18, FontWeight.w400, 1.3),
  secondary(16, FontWeight.w400, 1.25),
  section(16, FontWeight.w600, 1.2),
  caption(14, FontWeight.w400, 1.15),
  tileCount(36, FontWeight.w300, 1),
  wideTileCount(48, FontWeight.w300, 1);

  const MetroTypography(
    this.size,
    this.weight,
    this.height, [
    this.tracking = 0,
  ]);

  final double size;
  final FontWeight weight;
  final double height;
  final double tracking;

  /// Uses the package font even when called from a host application.
  TextStyle style([Color color = const Color(0xFFFFFFFF)]) => TextStyle(
    fontFamily: 'Selawik',
    package: 'metro_mobile',
    fontSize: size,
    fontWeight: weight,
    height: height,
    letterSpacing: tracking,
    color: color,
    decoration: TextDecoration.none,
  );
}
