import 'package:flutter/widgets.dart';

import 'app_bar.dart';
import 'button.dart';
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
    this.labelColor = const Color(0xFFFFFFFF),
  }) : assert(months.length == 12, 'MetroDatePicker needs twelve month names.');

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
    if (picked != null) onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    return _FieldRow(
      label: label,
      value: format(value, months),
      enabled: onChanged != null,
      labelColor: labelColor,
      onTap: () => _open(context),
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
    this.labelColor = const Color(0xFFFFFFFF),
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
    if (picked != null) onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    return _FieldRow(
      label: label,
      value: format(value),
      enabled: onChanged != null,
      labelColor: labelColor,
      onTap: () => _open(context),
    );
  }
}

Future<T?> _push<T>(BuildContext context, Widget page) {
  return Navigator.of(context).push<T>(
    PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 180),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      pageBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondary,
          ) {
            return page;
          },
      transitionsBuilder:
          (
            BuildContext context,
            Animation<double> animation,
            Animation<double> secondary,
            Widget child,
          ) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutCubic,
              ),
              child: child,
            );
          },
    ),
  );
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({
    required this.label,
    required this.value,
    required this.enabled,
    required this.labelColor,
    required this.onTap,
  });

  final String label;
  final String value;
  final bool enabled;
  final Color labelColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? onTap : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.clip,
                style: metroText(
                  size: 24,
                  weight: FontWeight.w200,
                  color: enabled ? labelColor : const Color(0xFF808080),
                  height: 1.1,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              value,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.clip,
              style: metroText(
                size: 18,
                weight: FontWeight.w300,
                color: const Color(0xFF808080),
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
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
  late int _day = widget.value.day;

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
    Navigator.of(context).pop(
      DateTime(
        _year,
        _month,
        _day,
        widget.value.hour,
        widget.value.minute,
        widget.value.second,
      ),
    );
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
          labels: widget.months,
          index: _month - 1,
          onChanged: (int index) => _set(month: index + 1),
        ),
        _Drum(
          key: const ValueKey<String>('metro-date-year'),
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
      DateTime(
        widget.value.year,
        widget.value.month,
        widget.value.day,
        hour,
        _minute,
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
      color: const Color(0xFF000000),
      child: SafeArea(
        child: MetroPage(
          actions: [
            MetroCommand(
              icon: const MetroIcon(MetroIconKind.back),
              label: 'back',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Text(
                  title.toLowerCase(),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.clip,
                  style: metroText(
                    size: 40,
                    weight: FontWeight.w200,
                    color: const Color(0xFFFFFFFF),
                    height: 1,
                    letterSpacing: -0.6,
                  ),
                ),
              ),
              Expanded(
                child: Stack(
                  children: [
                    Row(children: drums),
                    const IgnorePointer(
                      child: Center(
                        child: SizedBox(
                          height: _Drum.extent,
                          width: double.infinity,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.fromBorderSide(
                                BorderSide(color: Color(0xFFFFFFFF), width: 2),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              MetroButton(label: 'done', primary: true, onPressed: onDone),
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
    required this.index,
    required this.onChanged,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  static const double extent = 56;

  @override
  State<_Drum> createState() => _DrumState();
}

class _DrumState extends State<_Drum> {
  late final ScrollController _scroll;
  bool _fixing = false;

  @override
  void initState() {
    super.initState();
    _scroll = ScrollController(initialScrollOffset: widget.index * _Drum.extent)
      ..addListener(() {
        if (mounted) setState(() {});
      });
  }

  @override
  void didUpdateWidget(_Drum oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.index == oldWidget.index || !_scroll.hasClients) return;
    final dest = widget.index * _Drum.extent;
    if ((_scroll.offset - dest).abs() <= 1) return;
    _fixing = true;
    _scroll.jumpTo(dest);
    _fixing = false;
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _settle() {
    if (_fixing || !_scroll.hasClients) return;
    final last = widget.labels.length - 1;
    final target = (_scroll.offset / _Drum.extent).round().clamp(0, last);
    final dest = target * _Drum.extent;
    if ((_scroll.offset - dest).abs() > 0.5) {
      _scroll.animateTo(
        dest,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    if (target != widget.index) widget.onChanged(target);
  }

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final pad = (constraints.maxHeight - _Drum.extent) / 2;
          final center = _scroll.hasClients
              ? _scroll.offset / _Drum.extent
              : widget.index.toDouble();
          return NotificationListener<ScrollNotification>(
            onNotification: (ScrollNotification notification) {
              if (notification is ScrollEndNotification) _settle();
              return false;
            },
            child: ListView.builder(
              controller: _scroll,
              itemExtent: _Drum.extent,
              padding: EdgeInsets.symmetric(vertical: pad < 0 ? 0 : pad),
              itemCount: widget.labels.length,
              itemBuilder: (BuildContext context, int index) {
                final distance = (index - center).abs();
                final active = distance < 0.5;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    _scroll.animateTo(
                      index * _Drum.extent,
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                    );
                    widget.onChanged(index);
                  },
                  child: Center(
                    child: Text(
                      widget.labels[index],
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.clip,
                      style: metroText(
                        size: active ? 28 : 20,
                        weight: active ? FontWeight.w200 : FontWeight.w300,
                        color: active
                            ? const Color(0xFFFFFFFF)
                            : const Color(0xFF808080),
                        height: 1,
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

int _daysInMonth(int year, int month) {
  final next = month == 12
      ? DateTime(year + 1, 1, 1)
      : DateTime(year, month + 1, 1);
  return next.subtract(const Duration(days: 1)).day;
}
