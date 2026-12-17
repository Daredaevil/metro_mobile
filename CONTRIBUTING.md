# Contributing

Issues and pull requests are welcome. The kit is small on purpose. A change should keep the phone look already in the gallery.

## Run the checks

Flutter 3.50 or newer.

```powershell
flutter pub get
flutter analyze
flutter test
cd example
flutter pub get
flutter analyze
flutter test
```

## The look

- Host apps use `WidgetsApp`. The kit imports `package:flutter/widgets.dart` only.
- Corners stay square. Shadows, gradients, and Material or Cupertino widgets stay out of `lib/`.
- A circle is a disc or a ring, used for the radio mark and the icon strokes that need one.
- Motion follows the finger, then settles by decelerating. Nothing overshoots or bounces.
- Type is Source Sans 3. Set `package: 'metro_mobile'` on text styles so an app finds the font.
- New widgets are exported from `lib/metro_mobile.dart`. Keep implementation in `lib/src`.
- The accent is `metroAccent`, cobalt `#0050EF`.

## Pull requests

Describe the control you changed and how you checked it. Include a screenshot when the pixels moved.
