import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile/metro_mobile.dart';

void main() {
  testWidgets('section header is small, lowercase, gray, and letterspaced', (
    WidgetTester tester,
  ) async {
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
                  return const MetroSectionHeader('Online');
                },
          );
        },
      ),
    );

    expect(find.text('online'), findsOneWidget);
    expect(find.text('Online'), findsNothing);

    final label = tester.widget<Text>(find.text('online'));
    expect(label.style!.fontSize, 15);
    expect(label.style!.fontWeight, FontWeight.w400);
    expect(label.style!.color, const Color(0xFF808080));
    expect(label.style!.letterSpacing, greaterThan(1));
    expect(tester.getTopLeft(find.text('online')).dx, 12);
  });
}
