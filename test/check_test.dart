import 'dart:ui' show CheckedState;

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile/metro_mobile.dart';

void main() {
  testWidgets('check box is a square that gains a mark when on', (
    WidgetTester tester,
  ) async {
    var on = false;
    Future<void> pump() {
      return tester.pumpWidget(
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
                    return MetroCheck(
                      label: 'favorite',
                      value: on,
                      onChanged: (bool value) => on = value,
                    );
                  },
            );
          },
        ),
      );
    }

    await pump();
    expect(find.text('favorite'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('metro-check-mark')),
      findsNothing,
    );
    expect(
      tester.getSemantics(find.byType(MetroCheck)).flagsCollection.isChecked,
      CheckedState.isFalse,
    );

    final box = tester.widget<DecoratedBox>(find.byType(DecoratedBox));
    final border = (box.decoration as BoxDecoration).border! as Border;
    expect(border.top.width, 2);
    expect(border.top.color, const Color(0xFFFFFFFF));

    await tester.tap(find.text('favorite'));
    await pump();

    expect(on, isTrue);
    expect(
      find.byKey(const ValueKey<String>('metro-check-mark')),
      findsOneWidget,
    );
    expect(
      tester.getSemantics(find.byType(MetroCheck)).flagsCollection.isChecked,
      CheckedState.isTrue,
    );
  });
}
