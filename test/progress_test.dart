import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile/metro_mobile.dart';

void main() {
  testWidgets('progress fills from the left with square cobalt', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
                    alignment: Alignment.topCenter,
                    child: MetroProgress(value: 0.5),
                  );
                },
          );
        },
      ),
    );

    final fill = find.byWidgetPredicate(
      (Widget widget) => widget is ColoredBox && widget.color == metroAccent,
    );
    final track = find.byWidgetPredicate(
      (Widget widget) =>
          widget is ColoredBox && widget.color == const Color(0xFF3A3A3A),
    );
    expect(fill, findsOneWidget);
    expect(tester.getSize(fill).height, MetroProgress.barHeight);
    expect(tester.getSize(fill).width, tester.getSize(track).width / 2);
    expect(tester.getTopLeft(fill).dx, tester.getTopLeft(track).dx);
  });
}
