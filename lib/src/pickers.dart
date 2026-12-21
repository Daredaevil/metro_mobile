import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'app_bar.dart';
import 'navigation.dart';
import 'picker_field.dart';
import 'fonts.dart';
import 'icons.dart';

/// English month names, lowercase, for [MetroDatePicker].
const List<String> metroMonths = <String>[
  'january',
  'february',
  'march',
  'april',
  'may',
  'june',
  'july',
  'august',
  'september',
  'october',
  'november',
  'december',
];

/// A row that opens three drums: day, month, and year.
class MetroDatePicker extends StatelessWidget {
  /// Date field titled [label]. [months] has twelve names.
  const MetroDatePicker({
    super.key,
    required this.label,
    required this.value,
    this.onChanged,
    this.months = metroMonths,
    this.firstYear = 1990,
    this.lastYear = 2035,
    this.labelColor = MetroColors.foreground,
  }) : assert(firstYear <= lastYear),
       assert(months.length == 12, 'MetroDatePicker needs twelve month names.');

  /// Name of the field.
  final String label;

  /// Current date. The time of day is kept when the date changes.
  final DateTime value;

  /// Called with the date chosen on done.
  final ValueChanged<DateTime>? onChanged;

  /// Twelve month names, in order.
  final List<String> months;

  /// First year on the drum.
  final int firstYear;

  /// Last year on the drum.
  final int lastYear;

  /// Color of [label].
  final Color labelColor;

  /// "17 december 2026", using [months].
  static String format(DateTime value, [List<String> months = metroMonths]) {
    final month = months[value.month - 1];
    return '${value.day} $month ${value.year}';
  }

  Future<void> _open(BuildContext context) async {
    if (onChanged == null) return;
    final picked = await _push<DateTime>(
      context,
      _DatePage(
        title: label,
        value: value,
        months: months,
        firstYear: firstYear,
        lastYear: lastYear,
      ),
    );
    if (context.mounted && picked != null) onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    return PickerField(
      label: label,
      value: format(value, months),
      labelColor: labelColor,
      onTap: onChanged == null ? null : () => _open(context),
    );
  }
}

/// A row that opens three drums: hour, minute, and am or pm.
class MetroTimePicker extends StatelessWidget {
  /// Time field titled [label]. The clock is 12-hour.
  const MetroTimePicker({
    super.key,
    required this.label,
    required this.value,
    this.onChanged,
    this.labelColor = MetroColors.foreground,
  });

  /// Name of the field.
  final String label;

  /// Current time. The calendar day is kept when the time changes.
  final DateTime value;

  /// Called with the time chosen on done.
  final ValueChanged<DateTime>? onChanged;

  /// Color of [label].
  final Color labelColor;

  /// "8:19 am".
  static String format(DateTime value) {
    final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
    final minute = value.minute.toString().padLeft(2, '0');
    final period = value.hour >= 12 ? 'pm' : 'am';
    return '$hour:$minute $period';
  }

  Future<void> _open(BuildContext context) async {
    if (onChanged == null) return;
    final picked = await _push<DateTime>(
      context,
      _TimePage(title: label, value: value),
    );
    if (context.mounted && picked != null) onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    return PickerField(
      label: label,
      value: format(value),
      labelColor: labelColor,
      onTap: onChanged == null ? null : () => _open(context),
    );
  }
}

Future<T?> _push<T>(BuildContext context, Widget page) {
  final nav = Navigator.of(context);
  final themes = InheritedTheme.capture(from: context, to: nav.context);
  return nav.push(MetroPageRoute<T>(builder: (_) => themes.wrap(page)));
}

class _DatePage extends StatefulWidget {
  const _DatePage({
    required this.title,
    required this.value,
    required this.months,
    required this.firstYear,
    required this.lastYear,
  });

  final String title;
  final DateTime value;
  final List<String> months;
  final int firstYear;
  final int lastYear;

  @override
  State<_DatePage> createState() => _DatePageState();
}

class _DatePageState extends State<_DatePage> {
  late int _year = widget.value.year
      .clamp(widget.firstYear, widget.lastYear)
      .toInt();
  late int _month = widget.value.month;
  late int _day = widget.value.day.clamp(1, _days);

  int get _days => _daysInMonth(_year, _month);

  void _set({int? year, int? month, int? day}) {
    setState(() {
      _year = year ?? _year;
      _month = month ?? _month;
      final days = _daysInMonth(_year, _month);
      final next = day ?? _day;
      _day = next > days ? days : next;
    });
  }

  void _done() {
    Navigator.of(context)
        .pop(widget.value.copyWith(year: _year, month: _month, day: _day));
  }

  @override
  Widget build(BuildContext context) {
    final years = <String>[
      for (var year = widget.firstYear; year <= widget.lastYear; year++)
        '$year',
    ];
    return _DrumPage(
      title: widget.title,
      onDone: _done,
      drums: [
        _Drum(
          key: const ValueKey<String>('metro-date-day'),
          labels: [for (var day = 1; day <= _days; day++) '$day'],
          index: _day - 1,
          onChanged: (int index) => _set(day: index + 1),
        ),
        _Drum(
          key: const ValueKey<String>('metro-date-month'),
          flex: 3,
          labels: widget.months,
          index: _month - 1,
          onChanged: (int index) => _set(month: index + 1),
        ),
        _Drum(
          key: const ValueKey<String>('metro-date-year'),
          loop: false,
          labels: years,
          index: _year - widget.firstYear,
          onChanged: (int index) => _set(year: widget.firstYear + index),
        ),
      ],
    );
  }
}

class _TimePage extends StatefulWidget {
  const _TimePage({required this.title, required this.value});

  final String title;
  final DateTime value;

  @override
  State<_TimePage> createState() => _TimePageState();
}

class _TimePageState extends State<_TimePage> {
  late int _hour12 = widget.value.hour % 12 == 0 ? 12 : widget.value.hour % 12;
  late int _minute = widget.value.minute;
  late bool _pm = widget.value.hour >= 12;

  void _done() {
    final hour = !_pm
        ? (_hour12 == 12 ? 0 : _hour12)
        : (_hour12 == 12 ? 12 : _hour12 + 12);
    Navigator.of(context).pop(
      widget.value.copyWith(
        hour: hour,
        minute: _minute,
        second: 0,
        millisecond: 0,
        microsecond: 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _DrumPage(
      title: widget.title,
      onDone: _done,
      drums: [
        _Drum(
          key: const ValueKey<String>('metro-time-hour'),
          labels: [for (var hour = 1; hour <= 12; hour++) '$hour'],
          index: _hour12 - 1,
          onChanged: (int index) => setState(() => _hour12 = index + 1),
        ),
        _Drum(
          key: const ValueKey<String>('metro-time-minute'),
          labels: [
            for (var minute = 0; minute < 60; minute++)
              minute.toString().padLeft(2, '0'),
          ],
          index: _minute,
          onChanged: (int index) => setState(() => _minute = index),
        ),
        _Drum(
          key: const ValueKey<String>('metro-time-period'),
          loop: false,
          labels: const <String>['am', 'pm'],
          index: _pm ? 1 : 0,
          onChanged: (int index) => setState(() => _pm = index == 1),
        ),
      ],
    );
  }
}

class _DrumPage extends StatelessWidget {
  const _DrumPage({
    required this.title,
    required this.drums,
    required this.onDone,
  });

  final String title;
  final List<Widget> drums;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: MetroTheme.of(context).background,
      child: SafeArea(
        child: MetroPage(
          actions: [
            MetroCommand(
              icon: const MetroIcon(MetroIconKind.accept),
              label: 'done',
              onPressed: onDone,
            ),
            MetroCommand(
              icon: const MetroIcon(MetroIconKind.close),
              label: 'cancel',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Text(
                  title.toUpperCase(),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.clip,
                  style: MetroTypography.appName.style(
                    MetroTheme.of(context).foreground,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  child: LayoutBuilder(
                    builder: (context, bounds) {
                      // Keep a whole odd number of tiles visible at rest.
                      final count = (bounds.maxHeight / _Drum.extent).floor();
                      final rows = count.isEven ? count - 1 : count;
                      return Center(
                        child: SizedBox(
                          height: rows < 1
                              ? bounds.maxHeight
                              : rows * _Drum.extent,
                          child: Row(children: drums),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Drum extends StatefulWidget {
  const _Drum({
    super.key,
    required this.labels,
    this.flex = 2,
    this.loop = true,
    required this.index,
    required this.onChanged,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  static const double extent = 88;
  final int flex;
  final bool loop;

  @override
  State<_Drum> createState() => _DrumState();
}

class _DrumState extends State<_Drum> {
  late final _scroll = FixedExtentScrollController(
    initialItem: (widget.loop ? 1000 * widget.labels.length : 0) + widget.index,
    keepScrollOffset: false,
  );

  @override
  void didUpdateWidget(_Drum oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_scroll.hasClients) return;
    final count = widget.labels.length;
    final current = _scroll.selectedItem;
    // A month or year change may shorten the day column.
    if (oldWidget.labels.length != count ||
        (oldWidget.index != widget.index && current % count != widget.index)) {
      _scroll.jumpToItem(current ~/ count * count + widget.index);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Widget _cell(BuildContext context, int index) {
    final logical = index % widget.labels.length;
    final selected = widget.index == logical;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (MediaQuery.disableAnimationsOf(context)) {
          _scroll.jumpToItem(index);
        } else {
          _scroll.animateToItem(
            index,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
          );
        }
      },
      child: Semantics(
        selected: selected,
        child: Container(
          margin: const EdgeInsets.all(3),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          color: selected
              ? MetroTheme.of(context).accentColor
              : MetroTheme.of(context).surface,
          alignment: Alignment.center,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              widget.labels[logical],
              style: MetroTypography.title.style(
                selected
                    ? MetroTheme.of(context).onAccent
                    : MetroTheme.of(context).muted,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: widget.flex,
      child: ListWheelScrollView.useDelegate(
        controller: _scroll,
        physics: const FixedExtentScrollPhysics(
          parent: ClampingScrollPhysics(),
        ),
        itemExtent: _Drum.extent,
        diameterRatio: 100,
        perspective: 0.0001,
        onSelectedItemChanged: (index) {
          final logical = index % widget.labels.length;
          if (logical != widget.index) widget.onChanged(logical);
        },
        childDelegate: ListWheelChildBuilderDelegate(
          builder: _cell,
          childCount: widget.loop ? null : widget.labels.length,
        ),
      ),
    );
  }
}

int _daysInMonth(int year, int month) => DateTime.utc(year, month + 1, 0).day;
