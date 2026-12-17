import 'package:flutter/widgets.dart';

import 'colors.dart';
import 'fonts.dart';

/// A two-line row: a large extra-light title and a smaller gray line under it.
///
/// Nothing is drawn between rows. The space around the pair is the separator.
/// When [selected] is set, a square check sits on the right and the row is in
/// selection.
class MetroListRow extends StatelessWidget {
  /// A row titled [title]. [subtitle] is the gray line. [onPressed] makes the
  /// whole row tappable, with no fill or splash. [selected] shows the check.
  const MetroListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.onPressed,
    this.selected,
    this.onSelected,
    this.titleColor = const Color(0xFFFFFFFF),
    this.subtitleColor = const Color(0xFF808080),
  });

  /// Primary line.
  final String title;

  /// Secondary line. Omitted when null.
  final String? subtitle;

  /// Called when the row is tapped, outside of selection.
  final VoidCallback? onPressed;

  /// Selection mark. Null leaves the row in its ordinary form.
  final bool? selected;

  /// Called with the next selection when the row is tapped in selection.
  final ValueChanged<bool>? onSelected;

  /// Color of [title].
  final Color titleColor;

  /// Color of [subtitle].
  final Color subtitleColor;

  static const double _titleSize = 32;
  static const double _subtitleSize = 18;
  static const double _box = 22;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    final selected = this.selected;
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.clip,
          style: metroText(
            size: _titleSize,
            weight: FontWeight.w200,
            color: titleColor,
            height: 1.1,
            letterSpacing: -0.4,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.clip,
            style: metroText(
              size: _subtitleSize,
              weight: FontWeight.w300,
              color: subtitleColor,
              height: 1.2,
            ),
          ),
        ],
      ],
    );
    final body = selected == null
        ? texts
        : Row(
            children: [
              Expanded(child: texts),
              const SizedBox(width: 12),
              SizedBox(
                width: _box,
                height: _box,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: const Color(0xFFFFFFFF),
                      width: 2,
                    ),
                  ),
                  child: selected
                      ? CustomPaint(
                          key: const ValueKey<String>('metro-row-mark'),
                          painter: const _RowMark(metroAccent),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
            ],
          );
    final row = Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: body,
    );
    final selecting = selected != null;
    final tappable = selecting ? onSelected != null : onPressed != null;
    final child = Semantics(selected: selected, button: tappable, child: row);
    if (!tappable) return child;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (selecting) {
          onSelected?.call(!selected);
        } else {
          onPressed?.call();
        }
      },
      child: child,
    );
  }
}

class _RowMark extends CustomPainter {
  const _RowMark(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;
    final path = Path()
      ..moveTo(size.width * 0.22, size.height * 0.52)
      ..lineTo(size.width * 0.42, size.height * 0.72)
      ..lineTo(size.width * 0.78, size.height * 0.28);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_RowMark oldDelegate) => oldDelegate.color != color;
}
