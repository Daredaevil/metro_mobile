import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile/metro_mobile.dart';

void main() {
  testWidgets('ellipsis opens a text menu above the icons', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    var selected = 0;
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
                  return MetroPage(
                    actions: const [
                      MetroCommand(
                        icon: MetroIcon(MetroIconKind.add),
                        label: 'new',
                      ),
                    ],
                    menu: [
                      MetroMenuItem('select', onPressed: () => selected += 1),
                    ],
                    body: const ColoredBox(color: Color(0xFF000000)),
                  );
                },
          );
        },
      ),
    );

    expect(find.bySemanticsLabel('new'), findsOneWidget);
    expect(find.bySemanticsLabel('more'), findsOneWidget);
    expect(find.text('new'), findsNothing);
    expect(find.text('select'), findsNothing);

    await tester.tap(find.bySemanticsLabel('more'));
    await tester.pumpAndSettle();

    expect(find.text('new'), findsOneWidget);
    expect(find.bySemanticsLabel('new'), findsOneWidget);
    expect(find.text('select'), findsOneWidget);
    final menuTop = tester.getTopLeft(find.text('select')).dy;
    final iconTop = tester.getTopLeft(find.bySemanticsLabel('new')).dy;
    expect(menuTop, lessThan(iconTop));

    await tester.tap(find.text('select'));
    await tester.pumpAndSettle();

    expect(selected, 1);
    expect(find.text('new'), findsNothing);
    expect(find.text('select'), findsNothing);
  });
}
