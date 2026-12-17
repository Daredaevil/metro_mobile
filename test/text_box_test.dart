import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile/metro_mobile.dart';

void main() {
  testWidgets('text box outline turns cobalt while focused', (
    WidgetTester tester,
  ) async {
    String? typed;
    await tester.pumpWidget(
      WidgetsApp(
        color: const Color(0xFF000000),
        onGenerateRoute: (RouteSettings settings) {
          return PageRouteBuilder<void>(
            settings: settings,
            pageBuilder:
                (
                  BuildContext context,
                  Animation<double> animation,
                  Animation<double> secondary,
                ) {
                  return MetroTextBox(
                    placeholder: 'search people',
                    onChanged: (String value) => typed = value,
                  );
                },
          );
        },
      ),
    );

    expect(find.text('search people'), findsOneWidget);
    expect(_borderColor(tester), const Color(0xFF808080));

    await tester.tap(find.byType(EditableText));
    await tester.pump();

    expect(_borderColor(tester), metroAccent);

    await tester.enterText(find.byType(EditableText), 'ada');
    await tester.pump();

    expect(typed, 'ada');
    expect(find.text('search people'), findsNothing);
  });
}

Color _borderColor(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(find.byType(DecoratedBox));
  final decoration = box.decoration as BoxDecoration;
  return (decoration.border! as Border).top.color;
}
