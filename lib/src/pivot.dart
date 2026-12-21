import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'fonts.dart';

/// One section of a [MetroPivot].
class MetroPivotItem {
  /// A section titled [title]. The pivot draws that title in lowercase.
  const MetroPivotItem({required this.title, required this.child});

  /// Section name, shown in the header in lowercase.
  final String title;

  /// Body of the section, under the header.
  final Widget child;
}

/// Phone pivot header.
///
/// Titles are light and lowercase. The active title is [activeColor].
/// The next title runs off the right edge and is cut off there. A sideways
/// drag keeps the finger on the page, then the page glides to the nearest
/// section. The header travels only far enough to bring the next title to
/// the left margin, so a short drag of the titles covers a full screen of content.
class MetroPivot extends StatefulWidget {
  /// Pivot over [items]. [items] must not be empty, and [initialIndex] must
  /// point at one of them.
  const MetroPivot({
    super.key,
    required this.items,
    this.appName,
    this.initialIndex = 0,
    this.onChanged,
    this.background = MetroColors.background,
    this.activeColor = MetroColors.foreground,
    this.inactiveColor = MetroColors.inactive,
  }) : assert(items.length > 0, 'MetroPivot needs at least one item.'),
       assert(
         initialIndex >= 0 && initialIndex < items.length,
         'initialIndex must point at an item.',
       );

  /// Optional stationary application name above the moving titles.
  final String? appName;

  /// Sections, in order.
  final List<MetroPivotItem> items;

  /// Section shown first.
  final int initialIndex;

  /// Called when a drag settles on a different section.
  final ValueChanged<int>? onChanged;

  /// Fill behind the header and the pages.
  final Color background;

  /// Color of the title that is settled, or being settled on.
  final Color activeColor;

  /// Color of a title that is waiting off to the side.
  final Color inactiveColor;

  @override
  State<MetroPivot> createState() => _MetroPivotState();
}

class _MetroPivotState extends State<MetroPivot>
    with SingleTickerProviderStateMixin {
  static const double _leftMargin = 12;
  static const double _headerGap = 24;
  static const double _headerPad = 8;

  late final AnimationController _settle;
  double _page = 0;
  double _from = 0;
  double _to = 0;
  double _viewport = 1;
  int _reported = 0;

  @override
  void initState() {
    super.initState();
    final last = widget.items.length - 1;
    final initial = widget.initialIndex > last ? last : widget.initialIndex;
    _page = initial.toDouble();
    _from = _page;
    _to = _page;
    _reported = initial;
    _settle = AnimationController(vsync: this)..addListener(_onTick);
  }

  @override
  void didUpdateWidget(MetroPivot oldWidget) {
    super.didUpdateWidget(oldWidget);
    final last = (widget.items.length - 1).toDouble();
    if (_page > last) {
      _page = last;
      _from = last;
      _to = last;
    }
  }

  @override
  void dispose() {
    _settle.dispose();
    super.dispose();
  }

  void _onTick() {
    if (!mounted) return;
    final t = Curves.easeOutCubic.transform(_settle.value.clamp(0.0, 1.0));
    setState(() {
      _page = _settle.isCompleted ? _to : _from + (_to - _from) * t;
    });
    if (_settle.isCompleted) _report();
  }

  void _report() {
    final index = _page.round().clamp(0, widget.items.length - 1);
    if (index == _reported) return;
    _reported = index;
    widget.onChanged?.call(index);
  }

  void _stop() {
    if (_settle.isAnimating) _settle.stop();
  }

  void _onDragStart(DragStartDetails details) => _stop();

  void _onDragUpdate(DragUpdateDetails details) {
    if (_viewport <= 0) return;
    _stop();
    setState(() {
      _page = _dragged(
        _page,
        -details.delta.dx / _viewport,
        widget.items.length - 1,
      );
    });
  }

  void _onDragEnd(DragEndDetails details) {
    final last = widget.items.length - 1;
    var target = _page.round();
    final vx = details.velocity.pixelsPerSecond.dx;
    if (vx < -700) target = _page.ceil();
    if (vx > 700) target = _page.floor();
    if (target < 0) target = 0;
    if (target > last) target = last;
    _glide(target.toDouble());
  }

  void _glide(double target) {
    _stop();
    if ((_page - target).abs() < 0.001) {
      setState(() => _page = target);
      _report();
      return;
    }
    _from = _page;
    _to = target;
    final pages = (_to - _from).abs().clamp(0.0, 1.0);
    _settle.duration = Duration(milliseconds: (240 + pages * 280).round());
    _settle.forward(from: 0);
  }

  TextStyle _headerStyle(Color color) {
    return MetroTypography.pivot.style(color);
  }

  TextStyle _bodyStyle() {
    return MetroTypography.body.style(widget.activeColor.resolveMetro(context));
  }

  List<double> _widths(TextScaler scaler) {
    final style = _headerStyle(widget.activeColor.resolveMetro(context));
    final direction = Directionality.of(context);
    return [
      for (final item in widget.items)
        _titleWidth(item.title.toLowerCase(), style, scaler, direction),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: widget.background.resolveMetro(context),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          if (!constraints.hasBoundedWidth || !constraints.hasBoundedHeight) {
            throw FlutterError('MetroPivot needs a bounded width and height.');
          }
          _viewport = constraints.maxWidth;
          final scaler =
              MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;
          final widths = _widths(scaler);
          final headerHeight =
              scaler.scale(MetroTypography.pivot.size) *
                  MetroTypography.pivot.height +
              _headerPad;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: _onDragStart,
            onHorizontalDragUpdate: _onDragUpdate,
            onHorizontalDragEnd: _onDragEnd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.appName case final name? when name.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      _leftMargin,
                      12,
                      _leftMargin,
                      0,
                    ),
                    child: Text(
                      name.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: MetroTypography.appName.style(
                        widget.activeColor.resolveMetro(context),
                      ),
                    ),
                  ),
                _PivotHeader(
                  titles: [
                    for (final item in widget.items) item.title.toLowerCase(),
                  ],
                  widths: widths,
                  page: _page,
                  height: headerHeight,
                  styleFor: (int index) {
                    final emphasis = (1 - (_page - index).abs()).clamp(
                      0.0,
                      1.0,
                    );
                    final color = Color.lerp(
                      widget.inactiveColor.resolveMetro(context),
                      widget.activeColor.resolveMetro(context),
                      emphasis,
                    )!;
                    return _headerStyle(color);
                  },
                ),
                Expanded(
                  child: ClipRect(
                    child: Stack(
                      children: [
                        for (var i = 0; i < widget.items.length; i++)
                          Positioned(
                            top: 0,
                            bottom: 0,
                            width: _viewport,
                            left: (i - _page) * _viewport,
                            child: DefaultTextStyle(
                              style: _bodyStyle(),
                              child: widget.items[i].child,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PivotHeader extends StatelessWidget {
  const _PivotHeader({
    required this.titles,
    required this.widths,
    required this.page,
    required this.height,
    required this.styleFor,
  });

  final List<String> titles;
  final List<double> widths;
  final double page;
  final double height;
  final TextStyle Function(int index) styleFor;

  @override
  Widget build(BuildContext context) {
    final shift = _headerShift(page, widths, _MetroPivotState._headerGap);
    var cursor = _MetroPivotState._leftMargin - shift;
    return SizedBox(
      height: height,
      child: ClipRect(
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            for (var i = 0; i < titles.length; i++)
              Positioned(
                left: () {
                  final left = cursor;
                  cursor += widths[i] + _MetroPivotState._headerGap;
                  return left;
                }(),
                top: 0,
                height: height,
                width: widths[i],
                child: Semantics(
                  selected: page.round() == i,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      titles[i],
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.clip,
                      style: styleFor(i),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

double _titleWidth(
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

/// How far the header row has moved at fractional [page].
///
/// Page 0 leaves the first title on the left margin. Each whole page adds
/// that title's width plus [gap]. Past either end the same stride continues,
/// so a rubber-band drag still moves the titles.
double _headerShift(double page, List<double> widths, double gap) {
  if (widths.isEmpty) return 0;
  final last = widths.length - 1;
  if (page <= 0) return (widths.first + gap) * page;
  if (page >= last) {
    var shift = 0.0;
    for (var i = 0; i < last; i++) {
      shift += widths[i] + gap;
    }
    return shift + (widths[last] + gap) * (page - last);
  }
  final whole = page.floor();
  var shift = 0.0;
  for (var i = 0; i < whole; i++) {
    shift += widths[i] + gap;
  }
  return shift + (widths[whole] + gap) * (page - whole);
}

double _dragged(double page, double deltaPages, int last) {
  final max = last.toDouble();
  final proposed = page + deltaPages;
  if (proposed >= 0 && proposed <= max) return proposed;
  final returning =
      (page < 0 && deltaPages > 0) || (page > max && deltaPages < 0);
  if (!returning) return page + deltaPages * 0.28;
  final next = page + deltaPages;
  if (next < 0 || next > max) return next;
  return next.clamp(0.0, max);
}
