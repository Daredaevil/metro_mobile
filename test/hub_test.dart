import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile/metro_mobile.dart';

void main() {
  testWidgets('hub is lowercase and the next title peeks past the edge', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final settled = <int>[];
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
                  return MetroHub(
                    onChanged: settled.add,
                    sections: const [
                      MetroHubSection(title: 'To', child: Text('ada')),
                      MetroHubSection(
                        title: 'Recent photographs',
                        child: Text('today'),
                      ),
                    ],
                  );
                },
          );
        },
      ),
    );

    expect(find.text('to'), findsOneWidget);
    expect(find.text('recent photographs'), findsOneWidget);
    expect(find.text('To'), findsNothing);

    final active = tester.widget<Text>(find.text('to'));
    expect(active.style!.fontWeight, FontWeight.w200);
    expect(active.style!.fontSize, 48);
    expect(active.style!.color, const Color(0xFFFFFFFF));

    final width = tester.getSize(find.byType(MetroHub)).width;
    final nextLeft = tester.getTopLeft(find.text('recent photographs')).dx;
    final nextRight = tester.getTopRight(find.text('recent photographs')).dx;
    expect(tester.getTopLeft(find.text('to')).dx, 12);
    expect(nextLeft, lessThan(width));
    expect(nextRight, greaterThan(width));

    await tester.drag(find.byType(MetroHub), const Offset(-280, 0));
    await tester.pumpAndSettle();

    expect(settled, [1]);
    expect(
      tester.getTopLeft(find.text('recent photographs')).dx,
      closeTo(12, 1),
    );
  });
}
