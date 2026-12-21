import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile/metro_mobile.dart';

Widget _app(Widget child) => WidgetsApp(
  color: const Color(0xff000000),
  onGenerateRoute: (settings) => PageRouteBuilder<void>(
    settings: settings,
    pageBuilder: (context, a, b) => Align(
      alignment: Alignment.topLeft,
      child: SizedBox(width: 360, child: child),
    ),
  ),
);

Widget _frame(Widget child) => WidgetsApp(
  color: const Color(0xff000000),
  builder: (context, _) => Center(child: child),
);
void main() {
  const a = ValueKey('a'), b = ValueKey('b');
  testWidgets(
    'hold and drag reflows Start, preserves state and leaves Back for editing',
    (tester) async {
      var taps = 0;
      var tiles = [
        MetroTile(
          key: a,
          size: MetroTileSize.medium,
          title: 'a',
          onPressed: () => taps++,
        ),
        const MetroTile(key: b, size: MetroTileSize.medium, title: 'b'),
      ];
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, update) => MetroTileGrid(
              tiles: tiles,
              onChanged: (value) => update(() => tiles = value),
            ),
          ),
        ),
      );
      final first = find.byKey(a), second = find.byKey(b);
      final state = tester.state(first);
      final left = tester.getCenter(first), right = tester.getCenter(second);
      final touch = await tester.startGesture(left);
      await tester.pump(const Duration(milliseconds: 600));
      await touch.moveTo(right);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.getCenter(second), left);
      await touch.up();
      await tester.pumpAndSettle();
      expect(tiles.last.key, a);
      expect(tester.state(first), same(state));
      expect(taps, 0);
      final cancel = await tester.startGesture(right);
      await cancel.moveBy(const Offset(-30, 0));
      await cancel.moveTo(left);
      await tester.pump();
      await cancel.cancel();
      await tester.pumpAndSettle();
      expect(tiles.last.key, a);
      expect(tester.getCenter(first), right);
      for (final size in [
        MetroTileSize.small,
        MetroTileSize.wide,
        MetroTileSize.medium,
      ]) {
        await tester.tap(find.bySemanticsLabel('resize to ${size.name}'));
        await tester.pumpAndSettle();
        expect(tiles.last.size, size);
        expect(tester.state(first), same(state));
      }
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('unpin'), findsNothing);
      await tester.tap(first);
      await tester.pumpAndSettle();
      expect(taps, 1);
      await tester.longPress(first);
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('unpin'));
      await tester.pumpAndSettle();
      expect(tiles.single.key, b);
    },
  );

  testWidgets('People turns one square, pauses and expands to six columns', (
    tester,
  ) async {
    Widget wall(double width, bool enabled) => _frame(
      Align(
        child: SizedBox(
          width: width,
          height: 150,
          child: TickerMode(
            enabled: enabled,
            child: MetroPeopleMosaic(
              interval: const Duration(milliseconds: 300),
              portraits: [for (var i = 0; i < 20; i++) Text('$i')],
            ),
          ),
        ),
      ),
    );
    final photos = find.descendant(
      of: find.byType(MetroPeopleMosaic),
      matching: find.byType(Text),
    );
    Set<String> names() =>
        tester.widgetList<Text>(photos).map((t) => t.data!).toSet();
    await tester.pumpWidget(wall(150, true));
    final before = names();
    expect(before.length, 7);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 480));
    expect(names(), isNot(before));
    expect(before.difference(names()).length, lessThanOrEqualTo(1));
    await tester.pumpWidget(wall(300, false));
    final wide = names();
    expect(wide.length, greaterThan(10));
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 480));
    expect(names(), wide);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('live data changes arm a static cycle, reduced motion stops it', (
    tester,
  ) async {
    Widget cycle(int count, bool reduced) => _frame(
      MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: SizedBox(
          height: 160,
          child: MetroTile(
            size: MetroTileSize.wide,
            kind: MetroTileKind.cycle,
            interval: const Duration(milliseconds: 250),
            faces: [
              for (var i = 0; i < count; i++) MetroTileFace(title: 'face $i'),
            ],
          ),
        ),
      ),
    );
    await tester.pumpWidget(cycle(1, false));
    await tester.pumpWidget(cycle(2, false));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(milliseconds: 180));
    expect(
      tester.getTopLeft(find.text('face 1')).dy,
      greaterThan(tester.getTopLeft(find.text('face 0')).dy),
    );
    await tester.pumpWidget(cycle(2, true));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('face 1'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets(
    'six columns fit wide and medium, editing still works when paused',
    (tester) async {
      var tiles = const [
        MetroTile(
          key: a,
          size: MetroTileSize.wide,
          kind: MetroTileKind.flip,
          interval: Duration(milliseconds: 200),
          faces: [
            MetroTileFace(title: 'start'),
            MetroTileFace(title: 'next'),
          ],
        ),
        MetroTile(key: b, size: MetroTileSize.medium, title: 'photos'),
      ];
      await tester.pumpWidget(
        _app(
          StatefulBuilder(
            builder: (context, update) => MetroTileGrid(
              columns: 6,
              live: false,
              tiles: tiles,
              onChanged: (v) => update(() => tiles = v),
            ),
          ),
        ),
      );
      expect(tester.getTopLeft(find.byKey(b)).dy, 12);
      expect(tester.getTopLeft(find.byKey(b)).dx, 244);
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(find.text('start'), findsOneWidget);
      await tester.longPress(find.byKey(a));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('resize to medium'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byKey(b)).dx, closeTo(131, 1));
      await tester.tapAt(const Offset(470, 320));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('unpin'), findsNothing);
    },
  );
}
