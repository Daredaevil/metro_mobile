import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile/metro_mobile.dart';
import 'package:metro_mobile_example/main.dart';

import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Settings changes brightness and accent across the gallery', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final settings = await SharedPreferences.getInstance();
    await tester.pumpWidget(MetroGallery(settings: settings));
    Future<void> tap(String text) async {
      await tester.tap(find.text(text).last);
      await tester.pumpAndSettle();
    }

    await tester.dragFrom(const Offset(180, 4), const Offset(0, 500));
    await tester.pumpAndSettle();
    await tap('ALL SETTINGS');
    await tap('start+theme');
    await tap('dark');
    await tap('light');
    expect(
      tester.widget<Text>(find.text('start+theme')).style!.color,
      const Color(0xff000000),
    );
    await tap('cobalt');
    await tap('magenta');
    expect(find.text('magenta'), findsOneWidget);
    await tester.tap(find.byType(MetroSwitch).last);
    await tester.pumpAndSettle();
    await tester.pumpWidget(const SizedBox.shrink());
    await settings.reload();
    await tester.pumpWidget(MetroGallery(settings: settings));
    await tester.dragFrom(const Offset(180, 670), const Offset(0, -490));
    await tester.pumpAndSettle();
    final restored = tester.widget<MetroApp>(find.byType(MetroApp)).theme;
    expect(
      restored,
      const MetroThemeData.light(
        accent: MetroAccent.magenta,
        showStartWallpaper: false,
      ),
    );
    final messaging = find.byKey(const ValueKey('start-messaging'));
    expect(
      tester
          .widgetList<ColoredBox>(
            find.descendant(of: messaging, matching: find.byType(ColoredBox)),
          )
          .any((box) => box.color == MetroAccent.magenta.color),
      isTrue,
    );
    await tester.tap(find.bySemanticsLabel('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('start-messaging')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.text('threads')).style!.color,
      const Color(0xff000000),
    );
    await tap('Ada Lovelace');
    expect(
      MetroTheme.of(tester.element(find.byType(MetroMessageComposer))).accent,
      MetroAccent.magenta,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
