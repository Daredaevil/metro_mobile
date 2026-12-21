import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile/metro_mobile.dart';

Widget launcher(List<String> names, ValueChanged<String> launch) => WidgetsApp(
  color: const Color(0xff000000),
  onGenerateRoute: (settings) => PageRouteBuilder<void>(
    settings: settings,
    pageBuilder: (context, a, b) => Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: 360,
        height: 540,
        child: MetroStartScreen(
          apps: [
            for (final name in names)
              MetroStartApp(
                name: name,
                icon: const MetroIcon(MetroIconKind.mail),
                pinned: name != 'inbox',
                tile: MetroTile(
                  key: ValueKey(name),
                  size: MetroTileSize.medium,
                  title: name,
                  onPressed: () => launch(name),
                ),
              ),
          ],
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('hold over tile, rename, launch from folder and move back out', (
    tester,
  ) async {
    String? opened;
    await tester.pumpWidget(
      launcher(['mail', 'phone', 'games'], (v) => opened = v),
    );
    final finger = await tester.startGesture(
      tester.getCenter(find.text('mail')),
    );
    await tester.pump(const Duration(milliseconds: 550));
    await finger.moveTo(
      tester.getCenter(find.text('phone')) - const Offset(0, 55),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 520));
    await finger.up();
    await tester.pumpAndSettle();
    expect(find.byType(MetroTileGrid), findsNWidgets(2));
    await tester.longPress(find.text('name folder').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'work');
    await tester.tap(find.bySemanticsLabel('save name'));
    await tester.pumpAndSettle();
    expect(find.text('work'), findsNWidgets(2));
    final inner = find.descendant(
      of: find.byType(MetroTileGrid).last,
      matching: find.text('mail'),
    );
    await tester.tap(inner);
    expect(opened, 'mail');
    await tester.longPress(inner);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('move to Start'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MetroTileGrid), findsOneWidget);
    expect(find.text('mail'), findsOneWidget);
    expect(find.text('work'), findsOneWidget);
    await tester.tap(find.text('work'));
    await tester.pumpAndSettle();
    final phone = find.descendant(
      of: find.byType(MetroTileGrid).last,
      matching: find.text('phone'),
    );
    final drag = await tester.startGesture(tester.getCenter(phone));
    await tester.pump(const Duration(milliseconds: 550));
    await drag.moveTo(const Offset(80, 32));
    await tester.pump();
    await drag.up();
    await tester.pumpAndSettle();
    expect(find.text('work'), findsNothing);
    expect(find.text('phone'), findsOneWidget);
    expect(find.byType(MetroTileGrid), findsOneWidget);
  });

  testWidgets('swipe, letter jump, search, pin and Back', (tester) async {
    String? opened;
    await tester.pumpWidget(
      launcher([
        'zoo',
        'mail',
        'inbox',
        'games',
        'photos',
        'alarms',
        'calls',
      ], (v) => opened = v),
    );
    Future<void> apps() async {
      await tester.dragFrom(const Offset(330, 100), const Offset(-300, 0));
      await tester.pumpAndSettle();
    }

    await apps();
    expect(
      tester.getTopLeft(find.text('alarms')).dy,
      lessThan(tester.getTopLeft(find.text('calls')).dy),
    );
    await tester.tap(find.text('a'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('z').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('zoo'));
    expect(opened, 'zoo');
    await tester.tap(find.bySemanticsLabel('search apps'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'INB');
    await tester.pumpAndSettle();
    expect(find.text('zoo'), findsNothing);
    await tester.longPress(find.text('inbox'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('pin to start'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('inbox')), findsOneWidget);
    await apps();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MetroTileGrid), findsOneWidget);
  });
}
