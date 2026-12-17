import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile/metro_mobile.dart';

void main() {
  testWidgets('expand opens its body', (WidgetTester tester) async {
    final opened = <bool>[];
    await tester.pumpWidget(
      _app(
        MetroExpand(
          title: 'phone book',
          onChanged: opened.add,
          child: const Text('names'),
        ),
      ),
    );

    await tester.tap(find.text('phone book'));
    await tester.pumpAndSettle();
    expect(opened, [true]);
    expect(tester.getSize(find.text('names')).height, greaterThan(0));
  });

  testWidgets('tabs move the cobalt rule to the tapped word', (
    WidgetTester tester,
  ) async {
    final indexes = <int>[];
    await tester.pumpWidget(
      _app(
        MetroTabs(
          onChanged: indexes.add,
          tabs: const [
            MetroTab(label: 'blocks', child: Text('alpha')),
            MetroTab(label: 'words', child: Text('beta')),
          ],
        ),
      ),
    );

    expect(find.text('alpha'), findsOneWidget);
    expect(find.text('beta'), findsNothing);
    final bar = find.byWidgetPredicate(
      (Widget widget) => widget is ColoredBox && widget.color == metroAccent,
    );
    final before = tester.getTopLeft(bar).dx;

    await tester.tap(find.text('words'));
    await tester.pumpAndSettle();

    expect(indexes, [1]);
    expect(find.text('beta'), findsOneWidget);
    expect(find.text('alpha'), findsNothing);
    expect(tester.getTopLeft(bar).dx, greaterThan(before));
  });

  testWidgets('skeleton is a sharp block of the given size', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const Align(
          alignment: Alignment.topLeft,
          child: MetroSkeleton(width: 120, height: 16),
        ),
      ),
    );

    expect(tester.getSize(find.byType(MetroSkeleton)), const Size(120, 16));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a skeleton with no width fills its parent', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const Align(
          alignment: Alignment.topLeft,
          child: SizedBox(width: 200, child: MetroSkeleton(height: 12)),
        ),
      ),
    );

    expect(tester.getSize(find.byType(MetroSkeleton)), const Size(200, 12));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('button bar and command button report taps', (
    WidgetTester tester,
  ) async {
    var kept = 0;
    var noted = 0;
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            MetroButtonBar(
              items: [
                MetroButtonBarItem('keep', onPressed: () => kept += 1),
                MetroButtonBarItem('drop', onPressed: () {}),
              ],
            ),
            MetroCommandButton(
              label: 'new note',
              subtitle: 'blank page',
              onPressed: () => noted += 1,
            ),
            const MetroTitleBar(title: 'library'),
          ],
        ),
      ),
    );

    expect(find.text('blank page'), findsOneWidget);
    expect(find.text('library'), findsOneWidget);
    await tester.tap(find.text('keep'));
    await tester.tap(find.text('new note'));
    expect(kept, 1);
    expect(noted, 1);
  });
}

Widget _app(Widget child) {
  return WidgetsApp(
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
              return child;
            },
      );
    },
  );
}
