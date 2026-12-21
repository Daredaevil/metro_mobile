import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile/metro_mobile.dart';
import 'package:metro_mobile_example/main.dart';

void main() {
  Future<void> setup(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MetroGallery());
  }

  Future<void> pull(WidgetTester tester, double distance) async {
    await tester.dragFrom(const Offset(174, 4), Offset(0, distance));
    await tester.pumpAndSettle();
  }

  testWidgets('short drags return, cancelled unlock and upward flick', (
    tester,
  ) async {
    await setup(tester);
    final lock = find.byType(MetroLockScreen);
    await tester.dragFrom(const Offset(100, 540), const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(lock), Offset.zero);
    final g = await tester.startGesture(const Offset(180, 620));
    await g.moveBy(const Offset(0, -340));
    await tester.pump();
    expect(tester.getTopLeft(lock).dy, lessThan(-300));
    await g.cancel();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(lock), Offset.zero);
    await tester.flingFrom(const Offset(180, 700), const Offset(0, -160), 1400);
    await tester.pumpAndSettle();
    expect(lock, findsNothing);
    await pull(tester, 450);
    expect(find.byType(MetroActionCenter), findsOneWidget);
    await tester.tap(find.text('ALL SETTINGS'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('lock screen'));
    await tester.pumpAndSettle();
    expect(lock, findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('quick actions, full shade, dismissal, clear and Back', (
    tester,
  ) async {
    await setup(tester);
    await pull(tester, 120);
    final center = find.byType(MetroActionCenter);
    expect(find.text('CLEAR ALL').hitTestable(), findsNothing);
    expect(find.text('Bluetooth').hitTestable(), findsOneWidget);
    await tester.tap(find.text('Bluetooth'));
    await tester.pumpAndSettle();
    expect(tester.widget<MetroActionCenter>(center).actions[1].active, isTrue);
    await tester.dragFrom(const Offset(180, 118), const Offset(0, 508));
    await tester.pumpAndSettle();
    expect(find.text('CLEAR ALL').hitTestable(), findsOneWidget);
    await tester.drag(find.text('Missed call'), const Offset(290, 0));
    await tester.pumpAndSettle();
    expect(tester.widget<MetroActionCenter>(center).notifications.length, 4);
    await tester.tap(find.text('CLEAR ALL'));
    await tester.pumpAndSettle();
    expect(find.text('No notifications'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(center, findsNothing);
    expect(find.byType(MetroLockScreen), findsOneWidget);
    expect(find.text('Ada Lovelace'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('notification opens messaging from lock', (tester) async {
    await setup(tester);
    await pull(tester, 490);
    await tester.tap(find.text('Are you on your way?').last);
    await tester.pumpAndSettle();
    expect(find.byType(MetroActionCenter), findsNothing);
    expect(find.byType(MetroLockScreen), findsNothing);
    expect(find.text('threads'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'two-finger sweep clears all alerts and an upward pull closes the panel',
    (tester) async {
      await setup(tester);
      await pull(tester, 480);
      final first = await tester.startGesture(const Offset(60, 200));
      final second = await tester.startGesture(const Offset(65, 260));
      for (final finger in [first, second]) {
        await finger.moveBy(const Offset(135, 2));
      }
      await first.up();
      await second.up();
      await tester.pumpAndSettle();
      expect(find.text('No notifications'), findsOneWidget);
      await tester.dragFrom(const Offset(164, 790), const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(find.byType(MetroActionCenter), findsNothing);
      expect(find.byType(MetroLockScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'phone keys preserve search, switch between live apps and close downwards',
    (tester) async {
      await setup(tester);
      Future<void> tapKey(String key) async {
        await tester.tap(find.bySemanticsLabel(key));
        await tester.pumpAndSettle();
      }

      Future<void> switcher() async {
        await tester.longPress(find.bySemanticsLabel('Back'));
        await tester.pumpAndSettle();
      }

      await tester.dragFrom(const Offset(180, 650), const Offset(0, -500));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('start-messaging')));
      await tester.pumpAndSettle();
      expect(find.text('threads'), findsOneWidget);
      await tapKey('Start');
      expect(find.text('threads'), findsNothing);
      await tapKey('Search');
      await tester.enterText(find.byType(EditableText), 'mail');
      await tester.pumpAndSettle();
      await switcher();
      expect(find.bySemanticsLabel('close search'), findsOneWidget);
      await tester.dragFrom(const Offset(100, 350), const Offset(242, 0));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(180, 350));
      await tester.pumpAndSettle();
      expect(find.text('threads'), findsOneWidget);
      await tapKey('Back');
      expect(find.byType(MetroStartScreen), findsOneWidget);
      await tapKey('Search');
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'mail',
      );
      await switcher();
      await tester.dragFrom(const Offset(180, 300), const Offset(0, 310));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('close search'), findsNothing);
      await tester.tap(find.bySemanticsLabel('close messaging'));
      await tester.pumpAndSettle();
      expect(find.byType(MetroStartScreen), findsOneWidget);
      await tapKey('Search');
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        isEmpty,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'search results return to the query and cancelled dismissals keep the app',
    (tester) async {
      await setup(tester);
      await tester.dragFrom(const Offset(180, 650), const Offset(0, -500));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Search'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'mess');
      await tester.pumpAndSettle();
      await tester.tap(find.text('messaging'));
      await tester.pumpAndSettle();
      expect(find.text('threads'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'mess',
      );
      await tester.longPress(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
      final drag = await tester.startGesture(const Offset(180, 320));
      await drag.moveBy(const Offset(0, 35));
      await drag.moveBy(const Offset(0, 220));
      await tester.pump();
      await drag.cancel();
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('close search'), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('Start returns from a list launch to tiles', (tester) async {
    await setup(tester);
    await tester.dragFrom(const Offset(180, 650), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.dragFrom(const Offset(315, 230), const Offset(-275, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('alarms'));
    await tester.pumpAndSettle();
    expect(find.text('ALARMS'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Start'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('start-messaging')).hitTestable(),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
