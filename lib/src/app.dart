import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app_bar.dart';
import 'fonts.dart';
import 'navigation.dart';
import 'theme.dart';

/// Phone-first application root. Theme changes preserve the Navigator.
class MetroApp extends StatefulWidget {
  const MetroApp({
    super.key,
    required this.home,
    this.theme = const MetroThemeData.dark(),
    this.title = '',
    this.navigatorKey,
    this.routes = const {},
    this.navigatorObservers = const [],
    this.debugShowCheckedModeBanner = false,
  });
  final Widget home;
  final MetroThemeData theme;
  final String title;
  final GlobalKey<NavigatorState>? navigatorKey;
  final Map<String, WidgetBuilder> routes;
  final List<NavigatorObserver> navigatorObservers;
  final bool debugShowCheckedModeBanner;
  @override
  State<MetroApp> createState() => _MetroAppState();
}

class _MetroAppState extends State<MetroApp> {
  final _hero = HeroController();
  @override
  Widget build(BuildContext context) => WidgetsApp(
    title: widget.title,
    color: widget.theme.accentColor,
    navigatorKey: widget.navigatorKey,
    debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
    navigatorObservers: [
      if (!widget.navigatorObservers.any((o) => o is HeroController)) _hero,
      ...widget.navigatorObservers,
    ],
    home: widget.home,
    routes: widget.routes,
    pageRouteBuilder: <T>(settings, builder) =>
        MetroPageRoute<T>(builder: builder, settings: settings),
    builder: (context, child) => MetroTheme(
      data: widget.theme,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value:
            (widget.theme.isDark
                    ? SystemUiOverlayStyle.light
                    : SystemUiOverlayStyle.dark)
                .copyWith(
                  statusBarColor: widget.theme.background,
                  systemNavigationBarColor: widget.theme.background,
                  systemNavigationBarIconBrightness: widget.theme.isDark
                      ? Brightness.light
                      : Brightness.dark,
                ),
        child: ColoredBox(
          color: widget.theme.background,
          child: DefaultTextStyle(
            style: MetroTypography.body.style(widget.theme.foreground),
            child: child!,
          ),
        ),
      ),
    ),
  );
}

/// A themed page with optional application name, page heading and command bar.
/// A page without commands uses the full available height.
class MetroScaffold extends StatelessWidget {
  const MetroScaffold({
    super.key,
    required this.body,
    this.appName,
    this.title,
    this.actions = const [],
    this.menu = const [],
    this.safeArea = true,
    this.resizeToAvoidBottomInset = true,
  });
  final Widget body;
  final String? appName, title;
  final List<MetroCommand> actions;
  final List<MetroMenuItem> menu;
  final bool safeArea, resizeToAvoidBottomInset;
  @override
  Widget build(BuildContext context) {
    final theme = MetroTheme.of(context);
    Widget content = DefaultTextStyle(
      style: MetroTypography.body.style(theme.foreground),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (appName != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: Text(
                appName!.toUpperCase(),
                style: MetroTypography.appName.style(theme.foreground),
              ),
            ),
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
              child: Semantics(
                header: true,
                child: Text(
                  title!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: MetroTypography.pivot.style(theme.foreground),
                ),
              ),
            ),
          Expanded(child: body),
        ],
      ),
    );
    if (actions.isNotEmpty || menu.isNotEmpty) {
      content = MetroPage(body: content, actions: actions, menu: menu);
    }
    if (safeArea) content = SafeArea(child: content);
    if (resizeToAvoidBottomInset) {
      content = Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: MediaQuery.removeViewInsets(
          context: context,
          removeBottom: true,
          child: content,
        ),
      );
    }
    return ColoredBox(color: theme.background, child: content);
  }
}
