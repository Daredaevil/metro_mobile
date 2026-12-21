import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'fonts.dart';

/// A group label above a run of rows.
///
/// Drawn small, lowercase, and gray, in semibold. It shares the
/// row's left margin. No line is drawn.
class MetroSectionHeader extends StatelessWidget {
  /// Label for the group. Shown in lowercase.
  const MetroSectionHeader(
    this.label, {
    super.key,
    this.color = MetroColors.secondary,
  });

  /// Group name.
  final String label;

  /// Color of the label.
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 22, 12, 4),
      child: Text(
        label.toLowerCase(),
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.clip,
        style: MetroTypography.section.style(color.resolveMetro(context)),
      ),
    );
  }
}
