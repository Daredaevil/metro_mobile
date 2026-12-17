import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile_example/main.dart';

void main() {
  testWidgets('gallery opens on the pivot', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MetroGallery());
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

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
