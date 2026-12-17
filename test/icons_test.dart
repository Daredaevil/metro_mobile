import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile/metro_mobile.dart';

void main() {
  testWidgets('every glyph paints', (WidgetTester tester) async {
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
                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        for (final kind in MetroIconKind.values)
                          MetroIcon(kind),
                      ],
                    ),
                  );
                },
          );
        },
      ),
    );

    expect(find.byType(MetroIcon), findsNWidgets(MetroIconKind.values.length));
    for (final kind in MetroIconKind.values) {
      expect(
        find.descendant(
          of: find.byWidgetPredicate(
            (Widget widget) => widget is MetroIcon && widget.kind == kind,
          ),
          matching: find.byType(CustomPaint),
        ),
        findsOneWidget,
      );
    }
  });
}
