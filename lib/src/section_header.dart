import 'package:flutter/widgets.dart';

import 'fonts.dart';

/// A group label above a run of rows.
///
/// Drawn small, lowercase, and gray, with open letterspacing. It shares the
/// row's left margin. No line is drawn.
class MetroSectionHeader extends StatelessWidget {
  /// Label for the group. Shown in lowercase.
  const MetroSectionHeader(
    this.label, {
    super.key,
    this.color = const Color(0xFF808080),
  });

  /// Group name.
  final String label;

  /// Color of the label.
  final Color color;

  static const double _size = 15;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 22, 12, 4),
      child: Text(
        label.toLowerCase(),
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.clip,
        style: metroText(
          size: _size,
          weight: FontWeight.w400,
          color: color,
          height: 1.2,
          letterSpacing: 1.8,
        ),
      ),
    );
  }
}
