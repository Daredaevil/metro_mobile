import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile/metro_mobile.dart';

void main() {
  testWidgets('progress ring is a fixed square of chasing dots', (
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
                  return const Align(
                    alignment: Alignment.topLeft,
                    child: MetroProgressRing(),
                  );
                },
          );
        },
      ),
    );

    expect(find.byType(MetroProgressRing), findsOneWidget);
    expect(
      tester.getSize(find.byType(MetroProgressRing)),
      const Size.square(48),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(CustomPaint), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
