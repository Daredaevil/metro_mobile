import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile_example/main.dart';

void main() {
  testWidgets('Start opens the pivot gallery', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MetroGallery());
    await tester.dragFrom(const Offset(180, 710), const Offset(0, -450));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('start-metro mobile')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 750));
    await tester.pump();
    expect(find.text('people'), findsOneWidget);
    expect(find.text('recent'), findsOneWidget);
    expect(find.text('Ada Lovelace'), findsOneWidget);
    expect(find.text('mathematician'), findsOneWidget);
    expect(find.text('live tile'), findsOneWidget);
    expect(find.text('search people'), findsOneWidget);
    expect(find.text('favorite'), findsOneWidget);
    expect(find.text('online'), findsOneWidget);
    expect(find.text('offline'), findsOneWidget);
    expect(find.text('messages'), findsOneWidget);

    await tester.tap(find.text('messages'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    expect(find.text('threads'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('back'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    expect(find.text('threads'), findsNothing);

    for (var i = 0; i < 2; i++) {
      await tester.dragFrom(const Offset(320, 60), const Offset(-280, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
    }
    await tester.tap(find.text('Ada Lovelace'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('PEOPLE'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(find.text('Ada Lovelace'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();
    expect(find.text('PEOPLE'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
