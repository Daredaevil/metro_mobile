import 'package:flutter/widgets.dart';

import 'fonts.dart';

/// A two-line row: a large extra-light title and a smaller gray line under it.
///
/// Nothing is drawn between rows. The space around the pair is the separator.
class MetroListRow extends StatelessWidget {
  /// A row titled [title]. [subtitle] is the gray line. [onPressed] makes the
  /// whole row tappable, with no fill or splash.
  const MetroListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.onPressed,
    this.titleColor = const Color(0xFFFFFFFF),
    this.subtitleColor = const Color(0xFF808080),
  });

  /// Primary line.
  final String title;

  /// Secondary line. Omitted when null.
  final String? subtitle;

  /// Called when the row is tapped. Null leaves the row inert.
  final VoidCallback? onPressed;

  /// Color of [title].
  final Color titleColor;

  /// Color of [subtitle].
  final Color subtitleColor;

  static const double _titleSize = 32;
  static const double _subtitleSize = 18;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    final row = Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Column(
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
      ),
    );
    final onPressed = this.onPressed;
    if (onPressed == null) return row;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: row,
    );
  }
}
