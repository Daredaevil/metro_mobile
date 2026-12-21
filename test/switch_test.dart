import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile/metro_mobile.dart';

void main() {
  testWidgets('switch slides a tall thumb and turns the track accent', (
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
                    return MetroSwitch(
                      label: 'live tile',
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
    expect(find.text('live tile'), findsOneWidget);
    final label = tester.widget<Text>(find.text('live tile'));
    expect(label.style!.fontWeight, FontWeight.w400);

    await tester.tap(find.text('live tile'));
    await pump();
    await tester.pumpAndSettle();

    expect(on, isTrue);
    expect(find.text('On'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (Widget widget) => widget is ColoredBox && widget.color == metroAccent,
      ),
      findsOneWidget,
    );
    expect(
      tester.getSize(
        find.byWidgetPredicate(
          (Widget widget) =>
              widget is ColoredBox && widget.color == const Color(0xFFFFFFFF),
        ),
      ),
      const Size(16, 24),
    );
    final thumb = find.byWidgetPredicate(
      (w) => w is ColoredBox && w.color == const Color(0xFFFFFFFF),
    );
    await tester.drag(thumb, const Offset(-44, 0));
    await pump();
    await tester.pumpAndSettle();
    expect(on, isFalse);
    expect(find.text('Off'), findsOneWidget);
  });
}
