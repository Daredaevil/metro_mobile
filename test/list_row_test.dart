import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile/metro_mobile.dart';

void main() {
  testWidgets('row is a large extra-light title over a smaller gray line', (
    WidgetTester tester,
  ) async {
    var taps = 0;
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
                  return MetroListRow(
                    title: 'Ada Lovelace',
                    subtitle: 'mathematician',
                    onPressed: () => taps += 1,
                  );
                },
          );
        },
      ),
    );

    final title = tester.widget<Text>(find.text('Ada Lovelace'));
    final subtitle = tester.widget<Text>(find.text('mathematician'));
    expect(title.style!.fontWeight, FontWeight.w200);
    expect(title.style!.fontSize, 32);
    expect(title.style!.color, const Color(0xFFFFFFFF));
    expect(subtitle.style!.fontSize, lessThan(title.style!.fontSize!));
    expect(subtitle.style!.color, const Color(0xFF808080));

    await tester.tap(find.text('Ada Lovelace'));
    expect(taps, 1);
  });

  testWidgets('selection puts a square check on the right of the row', (
    WidgetTester tester,
  ) async {
    var selected = false;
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
                    return MetroListRow(
                      title: 'Ada Lovelace',
                      subtitle: 'mathematician',
                      selected: selected,
                      onSelected: (bool value) => selected = value,
                    );
                  },
            );
          },
        ),
      );
    }

    await pump();
    expect(find.byKey(const ValueKey<String>('metro-row-mark')), findsNothing);
    await tester.tap(find.text('Ada Lovelace'));
    expect(selected, isTrue);
    selected = true;
    await pump();
    expect(
      find.byKey(const ValueKey<String>('metro-row-mark')),
      findsOneWidget,
    );
  });
}
