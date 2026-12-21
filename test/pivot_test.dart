import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile/metro_mobile.dart';

void main() {
  testWidgets(
    'pivot is lowercase, the active title is bright, and the next title is cut off',
    (WidgetTester tester) async {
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
                    return MetroPivot(
                      appName: 'Metro',
                      onChanged: settled.add,
                      items: const [
                        MetroPivotItem(title: 'To', child: Text('ada')),
                        MetroPivotItem(
                          title: 'Recent photographs',
                          child: Text('today'),
                        ),
                        MetroPivotItem(title: 'Photos', child: Text('roll')),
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
      final name = find.text('METRO');
      final origin = tester.getTopLeft(name);
      expect(origin.dx, 12);
      expect(active.style!.fontFamily, 'packages/metro_mobile/Selawik');
      final next = tester.widget<Text>(find.text('recent photographs'));
      expect(active.style!.fontWeight, FontWeight.w300);
      expect(active.style!.fontSize, 56);
      expect(active.style!.color, const Color(0xFFFFFFFF));
      expect(next.style!.color, isNot(const Color(0xFFFFFFFF)));

      final width = tester.getSize(find.byType(MetroPivot)).width;
      final activeLeft = tester.getTopLeft(find.text('to')).dx;
      final nextLeft = tester.getTopLeft(find.text('recent photographs')).dx;
      final nextRight = tester.getTopRight(find.text('recent photographs')).dx;
      expect(activeLeft, 12);
      expect(nextLeft, greaterThan(activeLeft));
      expect(nextLeft, lessThan(width));
      expect(nextRight, greaterThan(width));

      await tester.drag(find.byType(MetroPivot), const Offset(-280, 0));
      await tester.pumpAndSettle();

      expect(settled, [1]);
      expect(tester.getTopLeft(name), origin);
      expect(
        tester.getTopLeft(find.text('recent photographs')).dx,
        closeTo(12, 1),
      );
    },
  );
}
