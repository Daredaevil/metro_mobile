import 'package:flutter/widgets.dart';

import 'colors.dart';
import 'fonts.dart';

/// One page of a [MetroTabs] strip.
class MetroTab {
  /// A tab titled [label].
  const MetroTab({required this.label, required this.child});

  /// Word on the strip. Drawn in lowercase.
  final String label;

  /// Body shown while this tab is active.
  final Widget child;
}

/// A compact row of words. The active word is white, with a cobalt rule
/// under it.
///
/// This is the small in-page strip. [MetroPivot] remains the huge header.
class MetroTabs extends StatefulWidget {
  /// Strip over [tabs]. [tabs] must not be empty.
  const MetroTabs({
    super.key,
    required this.tabs,
    this.initialIndex = 0,
    this.onChanged,
  }) : assert(tabs.length > 0, 'MetroTabs needs at least one tab.'),
       assert(
         initialIndex >= 0 && initialIndex < tabs.length,
         'initialIndex must point at a tab.',
       );

  /// Tabs, in order.
  final List<MetroTab> tabs;

  /// Tab shown first.
  final int initialIndex;

  /// Called when a tap settles on a different tab.
  final ValueChanged<int>? onChanged;

  @override
  State<MetroTabs> createState() => _MetroTabsState();
}

class _MetroTabsState extends State<MetroTabs>
    with SingleTickerProviderStateMixin {
  static const double _size = 20;
  static const double _gap = 22;

  late final AnimationController _move;
  late int _index;
  int _from = 0;
  int _to = 0;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _from = _index;
    _to = _index;
    _move =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 220),
          value: 1,
        )..addListener(() {
          if (mounted) setState(() {});
        });
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  void _go(int index) {
    if (index == _to && _move.isCompleted) return;
    _from = _index;
    _to = index;
    _index = index;
    _move.forward(from: 0);
    widget.onChanged?.call(index);
  }

  TextStyle _style(Color color) {
    return metroText(
      size: _size,
      weight: FontWeight.w300,
      color: color,
      height: 1.1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final labels = [for (final tab in widget.tabs) tab.label.toLowerCase()];
    final widths = [
      for (final label in labels)
        _width(label, _style(const Color(0xFFFFFFFF)), scaler, direction),
    ];
    final t = Curves.easeOutCubic.transform(_move.value.clamp(0.0, 1.0));
    final fromLeft = _left(_from, widths);
    final toLeft = _left(_to, widths);
    final barLeft = fromLeft + (toLeft - fromLeft) * t;
    final barWidth = widths[_from] + (widths[_to] - widths[_from]) * t;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 36,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Row(
                  children: [
                    for (var i = 0; i < labels.length; i++) ...[
                      if (i > 0) const SizedBox(width: _gap),
                      Semantics(
                        button: true,
                        selected: i == _index,
                        label: labels[i],
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _go(i),
                          child: Text(
                            labels[i],
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.clip,
                            style: _style(
                              i == _index
                                  ? const Color(0xFFFFFFFF)
                                  : const Color(0xFF808080),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Positioned(
                left: 12 + barLeft,
                bottom: 0,
                width: barWidth,
                height: 2,
                child: const ColoredBox(color: metroAccent),
              ),
            ],
          ),
        ),
        KeyedSubtree(
          key: ValueKey<int>(_index),
          child: widget.tabs[_index].child,
        ),
      ],
    );
  }
}

double _left(int index, List<double> widths) {
  var left = 0.0;
  for (var i = 0; i < index; i++) {
    left += widths[i] + _MetroTabsState._gap;
  }
  return left;
}

double _width(
  String text,
  TextStyle style,
  TextScaler scaler,
  TextDirection direction,
) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: direction,
    textScaler: scaler,
    maxLines: 1,
  )..layout();
  return painter.width;
}
