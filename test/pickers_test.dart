import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:metro_mobile/metro_mobile.dart';

void main() {
  testWidgets('changing month clamps leap day and preserves UTC time', (
    tester,
  ) async {
    DateTime? result;
    await tester.pumpWidget(
      _app(
        MetroDatePicker(
          label: 'date',
          value: DateTime.utc(2024, 1, 31, 16, 22, 3, 4, 5),
          onChanged: (v) => result = v,
        ),
      ),
    );
    await tester.tap(find.text('date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('february'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('done'));
    await tester.pumpAndSettle();
    expect(result, DateTime.utc(2024, 2, 29, 16, 22, 3, 4, 5));
  });

  testWidgets('minute wheel wraps and cancel discards the choice', (
    tester,
  ) async {
    DateTime? result;
    await tester.pumpWidget(
      _app(
        MetroTimePicker(
          label: 'time',
          value: DateTime(2026, 1, 1, 10, 59),
          onChanged: (v) => result = v,
        ),
      ),
    );
    await tester.tap(find.text('time'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('00'));
    await tester.pumpAndSettle();
    expect(
      tester.getCenter(find.text('00')).dy,
      closeTo(tester.getCenter(find.text('am')).dy, 1),
    );
    await tester.tap(find.bySemanticsLabel('cancel'));
    await tester.pumpAndSettle();
    expect(result, isNull);
  });

  testWidgets('six options open a full page and return one choice', (
    tester,
  ) async {
    int? result;
    await tester.pumpWidget(
      _app(
        MetroListPicker<int>(
          label: 'tone',
          value: 0,
          options: [
            for (var i = 0; i < 6; i++)
              MetroListPickerOption(value: i, label: 'tone $i'),
          ],
          onChanged: (v) => result = v,
        ),
      ),
    );
    await tester.tap(find.text('tone'));
    await tester.pumpAndSettle();
    expect(find.byType(MetroPage), findsOneWidget);
    await tester.tap(find.text('tone 5'));
    await tester.pumpAndSettle();
    expect(result, 5);
  });

  testWidgets('short list picker opens a choice at the field', (
    WidgetTester tester,
  ) async {
    var tone = 'ring';
    Future<void> pump() {
      return tester.pumpWidget(
        _app(
          MetroListPicker<String>(
            label: 'alert',
            value: tone,
            options: const [
              MetroListPickerOption(value: 'ring', label: 'ring'),
              MetroListPickerOption(value: 'vibrate', label: 'vibrate'),
              MetroListPickerOption(value: 'silent', label: 'silent'),
            ],
            onChanged: (String value) => tone = value,
          ),
        ),
      );
    }

    await pump();
    expect(find.text('ring'), findsOneWidget);
    await tester.tap(find.text('alert'));
    await tester.pumpAndSettle();
    expect(find.text('vibrate'), findsOneWidget);
    await tester.tap(find.text('vibrate'));
    await tester.pumpAndSettle();
    expect(tone, 'vibrate');
  });

  testWidgets('date drums report the tapped day', (WidgetTester tester) async {
    DateTime? picked;
    await tester.pumpWidget(
      _app(
        MetroDatePicker(
          label: 'date',
          value: DateTime(2026, 12, 17),
          onChanged: (DateTime value) => picked = value,
        ),
      ),
    );

    expect(find.text('17 december 2026'), findsOneWidget);
    await tester.tap(find.text('date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('15'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('done'));
    await tester.pumpAndSettle();
    expect(picked?.day, 15);
    expect(picked?.month, 12);
    expect(picked?.year, 2026);
  });

  testWidgets('time drums switch am to pm', (WidgetTester tester) async {
    DateTime? picked;
    await tester.pumpWidget(
      _app(
        MetroTimePicker(
          label: 'time',
          value: DateTime(2026, 12, 17, 8, 19),
          onChanged: (DateTime value) => picked = value,
        ),
      ),
    );

    expect(find.text('8:19 am'), findsOneWidget);
    expect(MetroTimePicker.format(DateTime(2026, 12, 17, 20, 5)), '8:05 pm');
    await tester.tap(find.text('time'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('pm'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('done'));
    await tester.pumpAndSettle();
    expect(picked?.hour, 20);
    expect(picked?.minute, 19);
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
