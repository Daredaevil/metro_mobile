import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile/metro_mobile.dart';

void main() {
  testWidgets('radio selects one circle in the group', (
    WidgetTester tester,
  ) async {
    var kind = 'photo';
    Future<void> pump() {
      return tester.pumpWidget(
        _host(
          Column(
            children: [
              for (final name in const ['photo', 'map'])
                MetroRadio<String>(
                  label: name,
                  value: name,
                  groupValue: kind,
                  onChanged: (String value) => kind = value,
                ),
            ],
          ),
        ),
      );
    }

    await pump();
    await tester.tap(find.text('map'));
    await pump();
    expect(kind, 'map');
  });

  testWidgets('slider moves from a tap on the track', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    double level = 0;
    await tester.pumpWidget(
      _host(
        MetroSlider(value: level, onChanged: (double value) => level = value),
      ),
    );

    await tester.tap(find.byType(MetroSlider));
    expect(level, greaterThan(0));
    expect(level, lessThan(1));
  });

  testWidgets('primary button is cobalt and a dialog closes from its action', (
    WidgetTester tester,
  ) async {
    String? result;
    await tester.pumpWidget(
      _host(
        Builder(
          builder: (BuildContext context) {
            return MetroButton(
              label: 'save',
              primary: true,
              onPressed: () async {
                result = await showMetroDialog<String>(
                  context: context,
                  title: 'saved',
                  message: 'kept on this phone',
                  actions: const [
                    MetroDialogAction('cancel'),
                    MetroDialogAction('ok', value: 'ok', primary: true),
                  ],
                );
              },
            );
          },
        ),
      ),
    );

    final save = tester.widget<Text>(find.text('save'));
    expect(save.style!.color, metroAccent);

    await tester.tap(find.text('save'));
    await tester.pumpAndSettle();
    expect(find.text('saved'), findsOneWidget);
    expect(find.text('kept on this phone'), findsOneWidget);
    expect(tester.getTopLeft(find.text('saved')).dy, lessThan(40));
    expect(
      tester.getCenter(find.text('ok')).dy,
      tester.getCenter(find.text('cancel')).dy,
    );

    await tester.tap(find.text('ok'));
    await tester.pumpAndSettle();
    expect(result, 'ok');
    expect(find.text('saved'), findsNothing);
  });
}

Widget _host(Widget child) {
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
              return Align(alignment: Alignment.topCenter, child: child);
            },
      );
    },
  );
}
