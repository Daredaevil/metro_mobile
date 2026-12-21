import 'package:flutter/widgets.dart';

/// The twenty standard Windows Phone 8 accent choices, in picker order.
enum MetroAccent {
  lime(0xffa4c400),
  green(0xff60a917),
  emerald(0xff008a00),
  teal(0xff00aba9),
  cyan(0xff1ba1e2),
  cobalt(0xff0050ef),
  indigo(0xff6a00ff),
  violet(0xffaa00ff),
  pink(0xfff472d0),
  magenta(0xffd80073),
  crimson(0xffa20025),
  red(0xffe51400),
  orange(0xfffa6800),
  amber(0xfff0a30a),
  yellow(0xffe3c800),
  brown(0xff825a2c),
  olive(0xff6d8764),
  steel(0xff647687),
  mauve(0xff76608a),
  taupe(0xff87794e);

  const MetroAccent(this.argb);
  final int argb;
  Color get color => Color(argb);
}

/// Background and accent are independent, like the phone's start+theme settings.
@immutable
class MetroThemeData {
  const MetroThemeData({
    this.brightness = Brightness.dark,
    this.accent = MetroAccent.cobalt,
    this.showStartWallpaper = true,
  });
  const MetroThemeData.dark({
    this.accent = MetroAccent.cobalt,
    this.showStartWallpaper = true,
  }) : brightness = Brightness.dark;
  const MetroThemeData.light({
    this.accent = MetroAccent.cobalt,
    this.showStartWallpaper = true,
  }) : brightness = Brightness.light;
  final Brightness brightness;
  final MetroAccent accent;

  /// When disabled, adaptive Start tiles use the solid accent instead.
  final bool showStartWallpaper;
  bool get isDark => brightness == Brightness.dark;
  Color get accentColor => accent.color;
  Color get background =>
      isDark ? const Color(0xff000000) : const Color(0xffffffff);
  Color get foreground =>
      isDark ? const Color(0xffffffff) : const Color(0xff000000);
  Color get secondary =>
      isDark ? const Color(0xffaaaaaa) : const Color(0xff555555);
  Color get muted => isDark ? const Color(0xffbbbbbb) : const Color(0xff444444);
  Color get track => isDark ? const Color(0xff3a3a3a) : const Color(0xffc5c5c5);
  Color get surface =>
      isDark ? const Color(0xff1f1f1f) : const Color(0xffe6e6e6);
  Color get disabled =>
      isDark ? const Color(0xff777777) : const Color(0xff888888);
  Color get onAccent => inkFor(accentColor);
  static Color inkFor(Color fill) => fill.computeLuminance() > .179
      ? const Color(0xff000000)
      : const Color(0xffffffff);

  /// For small text on the page. Keep solid swatches at their exact hue.
  Color get accentText {
    final base = accentColor;
    for (var i = 0; i <= 20; i++) {
      final color = Color.lerp(base, foreground, i / 20)!;
      final l = color.computeLuminance() + .05;
      if ((isDark ? l / .05 : 1.05 / l) >= 4.5) return color;
    }
    return foreground;
  }

  MetroThemeData copyWith({
    Brightness? brightness,
    MetroAccent? accent,
    bool? showStartWallpaper,
  }) => MetroThemeData(
    brightness: brightness ?? this.brightness,
    accent: accent ?? this.accent,
    showStartWallpaper: showStartWallpaper ?? this.showStartWallpaper,
  );
  @override
  bool operator ==(Object other) =>
      other is MetroThemeData &&
      other.brightness == brightness &&
      other.accent == accent &&
      other.showStartWallpaper == showStartWallpaper;
  @override
  int get hashCode => Object.hash(brightness, accent, showStartWallpaper);
}

/// A local theme. Unwrapped widgets retain the classic dark cobalt defaults.
class MetroTheme extends InheritedTheme {
  const MetroTheme({super.key, required this.data, required super.child});
  final MetroThemeData data;
  static MetroThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MetroTheme>()?.data ??
      const MetroThemeData.dark();

  /// Preserve the original primary label color outside a themed app.
  static Color primaryLabel(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<MetroTheme>()
          ?.data
          .accentText ??
      MetroAccent.cobalt.color;

  /// Scope foreground-dependent widgets, such as icons, to a solid swatch.
  static Widget onFill(BuildContext context, Color fill, Widget child) =>
      MetroTheme(
        data: of(context).copyWith(
          brightness: MetroThemeData.inkFor(fill) == const Color(0xff000000)
              ? Brightness.light
              : Brightness.dark,
        ),
        child: child,
      );

  @override
  bool updateShouldNotify(MetroTheme oldWidget) => oldWidget.data != data;
  @override
  Widget wrap(BuildContext context, Widget child) =>
      MetroTheme(data: data, child: child);
}

/// Const defaults for existing non-null Color parameters. Ordinary colors,
/// including literal white, black and cobalt, are always explicit overrides.
class MetroColors extends Color {
  const MetroColors._(super.value);
  static const accent = MetroColors._(0xff0050ef);

  /// A translucent photo window on Start, or the accent without a photo.
  static const startTile = MetroColors._(0x37000000);
  static const foreground = MetroColors._(0xffffffff);
  static const background = MetroColors._(0xff000000);
  static const secondary = MetroColors._(0xffaaaaaa);
  static const track = MetroColors._(0xff3a3a3a);
  static const inactive = MetroColors._(0x80ffffff);
  static const subtle = MetroColors._(0xb3ffffff);
}

extension ResolveMetroColor on Color {
  Color resolveMetro(BuildContext context) {
    if (this is! MetroColors) return this;
    final theme = MetroTheme.of(context);
    if (identical(this, MetroColors.foreground)) return theme.foreground;
    if (identical(this, MetroColors.background)) return theme.background;
    if (identical(this, MetroColors.secondary)) return theme.secondary;
    if (identical(this, MetroColors.track)) return theme.track;
    if (identical(this, MetroColors.inactive)) {
      return theme.foreground.withAlpha(128);
    }
    if (identical(this, MetroColors.subtle)) {
      return theme.foreground.withAlpha(179);
    }
    return theme.accentColor;
  }
}
