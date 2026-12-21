import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile/metro_mobile.dart';
import 'package:metro_mobile_example/main.dart';

void main() {
  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> setup(WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const MetroGallery());
    await tester.dragFrom(const Offset(180, 670), const Offset(0, -490));
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const ValueKey('start-messaging')));
  }

  testWidgets(
    'read clears the matching alert, draft survives Start and Back, reply updates preview',
    (tester) async {
      await setup(tester);
      await tap(tester, find.text('Ada Lovelace'));
      await tester.dragFrom(const Offset(180, 3), const Offset(0, 480));
      await tester.pumpAndSettle();
      final alerts = tester
          .widget<MetroActionCenter>(find.byType(MetroActionCenter))
          .notifications;
      expect(alerts.any((n) => n.title == 'Ada Lovelace'), isFalse);
      expect(alerts.any((n) => n.title == 'Grace Hopper'), isTrue);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      const reply = 'Almost there.\nTwo minutes!';
      await tester.enterText(find.byType(EditableText), reply);
      await tap(tester, find.bySemanticsLabel('Start'));
      await tap(tester, find.byKey(const ValueKey('start-messaging')));
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        reply,
      );
      await tap(tester, find.bySemanticsLabel('Back'));
      expect(
        tester.widget<MetroThreadRow>(find.byType(MetroThreadRow).first).draft,
        isTrue,
      );
      await tap(tester, find.text('Ada Lovelace'));
      await tap(tester, find.bySemanticsLabel('send'));
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        isEmpty,
      );
      expect(find.text(reply), findsOneWidget);
      await tap(tester, find.bySemanticsLabel('Back'));
      final row = tester.widget<MetroThreadRow>(
        find.byType(MetroThreadRow).first,
      );
      expect(row.preview, reply);
      expect(row.unread || row.draft, isFalse);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  testWidgets('new recipient, empty send ignored and conversation goes first', (
    tester,
  ) async {
    await setup(tester);
    await tap(tester, find.bySemanticsLabel('new message'));
    await tester.enterText(find.byType(EditableText), 'Linus');
    await tester.pumpAndSettle();
    await tap(tester, find.text('Linus Torvalds'));
    await tester.enterText(find.byType(EditableText), '   ');
    await tap(tester, find.bySemanticsLabel('send'));
    expect(find.byType(MetroMessageBubble), findsNothing);
    await tester.enterText(find.byType(EditableText), '  Hello  ');
    await tester.pump();
    await tap(tester, find.bySemanticsLabel('send'));
    expect(find.text('Hello'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('Back'));
    expect(
      tester.widget<MetroThreadRow>(find.byType(MetroThreadRow).first).name,
      'Linus Torvalds',
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a compact screen keeps the composer above the keyboard', (
    tester,
  ) async {
    await setup(tester);
    await tap(tester, find.text('Grace Hopper'));
    tester.view.physicalSize = const Size(320, 568);
    tester.view.viewInsets = const FakeViewPadding(bottom: 308);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(EditableText),
      'First line\nSecond line\nThird line',
    );
    await tester.pump();
    expect(
      tester.getBottomRight(find.bySemanticsLabel('send')).dy,
      lessThan(260),
    );
    await tap(tester, find.bySemanticsLabel('send'));
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      isEmpty,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
