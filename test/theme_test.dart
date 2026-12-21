import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile/metro_mobile.dart';

void main() {
  test('classic swatches and contrasting text on both backgrounds', () {
    expect(MetroAccent.values.map((a) => a.color.toARGB32()), [
      0xffa4c400,
      0xff60a917,
      0xff008a00,
      0xff00aba9,
      0xff1ba1e2,
      0xff0050ef,
      0xff6a00ff,
      0xffaa00ff,
      0xfff472d0,
      0xffd80073,
      0xffa20025,
      0xffe51400,
      0xfffa6800,
      0xfff0a30a,
      0xffe3c800,
      0xff825a2c,
      0xff6d8764,
      0xff647687,
      0xff76608a,
      0xff87794e,
    ]);
    expect(const MetroThemeData().accentColor, metroAccent);
    for (final a in MetroAccent.values) {
      for (final b in Brightness.values) {
        final t = MetroThemeData(brightness: b, accent: a);
        final l = t.accentText.computeLuminance() + .05;
        expect(t.isDark ? l / .05 : 1.05 / l, greaterThanOrEqualTo(4.5));
      }
    }
  });
  testWidgets(
    'MetroApp updates an open route, respects explicit colors and retains state',
    (tester) async {
      final key = GlobalKey<NavigatorState>();
      Widget app(MetroThemeData theme) => MetroApp(
        navigatorKey: key,
        theme: theme,
        home: const MetroScaffold(title: 'first', body: SizedBox()),
        routes: {
          '/form': (_) => const MetroScaffold(
            appName: 'test',
            title: 'form',
            body: Column(
              children: [
                MetroTextBox(placeholder: 'title'),
                MetroProgress(value: .6),
                MetroProgress(value: .2, color: metroAccent),
                MetroListRow(title: 'inherited'),
                MetroListRow(title: 'override', titleColor: Color(0xffffffff)),
              ],
            ),
          ),
        },
      );
      await tester.pumpWidget(app(const MetroThemeData.dark()));
      expect(
        SystemChrome.latestStyle?.statusBarIconBrightness,
        Brightness.light,
      );
      key.currentState!.pushNamed('/form');
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'saved');
      await tester.pumpWidget(
        app(const MetroThemeData.light(accent: MetroAccent.magenta)),
      );
      await tester.pumpAndSettle();
      expect(
        SystemChrome.latestStyle?.statusBarIconBrightness,
        Brightness.dark,
      );
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'saved',
      );
      expect(
        tester.widget<Text>(find.text('form')).style!.color,
        const Color(0xff000000),
      );
      expect(
        tester.widget<Text>(find.text('inherited')).style!.color,
        const Color(0xff000000),
      );
      expect(
        tester.widget<Text>(find.text('override')).style!.color,
        const Color(0xffffffff),
      );
      final colors = tester
          .widgetList<ColoredBox>(find.byType(ColoredBox))
          .map((b) => b.color);
      expect(colors, contains(MetroAccent.magenta.color));
      expect(colors, contains(metroAccent));
      key.currentState!.pop();
      await tester.pumpAndSettle();
      expect(find.text('first'), findsOneWidget);
    },
  );
  testWidgets('local light theme crosses a dialog route', (tester) async {
    await tester.pumpWidget(
      MetroApp(
        home: MetroTheme(
          data: const MetroThemeData.light(accent: MetroAccent.green),
          child: Builder(
            builder: (context) => MetroButton(
              label: 'show',
              onPressed: () => showMetroDialog<void>(
                context: context,
                title: 'confirm',
                actions: const [MetroDialogAction('ok', primary: true)],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('show'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.text('confirm')).style!.color,
      const Color(0xff000000),
    );
    expect(
      MetroTheme.of(tester.element(find.text('ok'))).accent,
      MetroAccent.green,
    );
    await tester.tap(find.text('ok'));
    await tester.pumpAndSettle();
  });
}
