import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile/metro_mobile.dart';

void main() {
  testWidgets('iconic tile shows its count and title', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const SizedBox(
          width: 160,
          height: 160,
          child: MetroTile(
            size: MetroTileSize.medium,
            count: '8',
            title: 'messages',
            background: metroAccent,
          ),
        ),
      ),
    );

    expect(find.text('8'), findsOneWidget);
    expect(find.text('messages'), findsOneWidget);
    final title = tester.widget<Text>(find.text('messages'));
    expect(title.style!.fontWeight, FontWeight.w300);
    expect(title.style!.color, const Color(0xFFFFFFFF));
  });

  testWidgets('flip tile turns to the next face', (WidgetTester tester) async {
    await tester.pumpWidget(
      _app(
        const SizedBox(
          width: 160,
          height: 160,
          child: MetroTile(
            size: MetroTileSize.medium,
            kind: MetroTileKind.flip,
            interval: Duration(milliseconds: 200),
            faces: [
              MetroTileFace(title: 'ada'),
              MetroTileFace(title: 'grace'),
            ],
          ),
        ),
      ),
    );

    expect(find.text('ada'), findsOneWidget);
    expect(find.text('grace'), findsNothing);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 420));
    await tester.pump();
    expect(find.text('grace'), findsOneWidget);
    expect(find.text('ada'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('grid packs medium, small, and wide on four columns', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _app(
        const MetroTileGrid(
          tiles: [
            MetroTile(
              key: ValueKey<String>('medium'),
              size: MetroTileSize.medium,
              title: 'people',
            ),
            MetroTile(
              key: ValueKey<String>('small-a'),
              size: MetroTileSize.small,
              count: '1',
            ),
            MetroTile(
              key: ValueKey<String>('small-b'),
              size: MetroTileSize.small,
              count: '2',
            ),
            MetroTile(
              key: ValueKey<String>('wide'),
              size: MetroTileSize.wide,
              title: 'photos',
            ),
          ],
        ),
      ),
    );

    expect(
      tester.getTopLeft(find.byKey(const ValueKey<String>('medium'))).dx,
      12,
    );
    expect(
      tester.getTopLeft(find.byKey(const ValueKey<String>('medium'))).dy,
      12,
    );
    expect(
      tester.getSize(find.byKey(const ValueKey<String>('medium'))).width,
      162,
    );

    expect(
      tester.getTopLeft(find.byKey(const ValueKey<String>('small-a'))).dx,
      186,
    );
    expect(
      tester.getSize(find.byKey(const ValueKey<String>('small-a'))).width,
      75,
    );

    final wide = find.byKey(const ValueKey<String>('wide'));
    expect(tester.getTopLeft(wide).dx, 12);
    expect(tester.getTopLeft(wide).dy, 186);
    expect(tester.getSize(wide).width, 336);
    expect(tester.getSize(wide).height, 162);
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
              return Align(alignment: Alignment.topLeft, child: child);
            },
      );
    },
  );
}
