import 'package:flutter/widgets.dart';

const String metroFontFamily = 'Source Sans 3';
const String metroFontPackage = 'metro_mobile';

/// Source Sans text with no underline. WidgetsApp does not supply a default.
TextStyle metroText({
  required double size,
  required FontWeight weight,
  required Color color,
  double height = 1.2,
  double letterSpacing = 0,
}) {
  return TextStyle(
    fontFamily: metroFontFamily,
    package: metroFontPackage,
    fontWeight: weight,
    fontSize: size,
    height: height,
    letterSpacing: letterSpacing,
    color: color,
    decoration: TextDecoration.none,
  );
}
