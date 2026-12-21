import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'fonts.dart';

/// A flat text command. There is no box around the word.
///
/// [primary] draws the word in the accent text color.
class MetroButton extends StatelessWidget {
  /// Command titled [label].
  const MetroButton({
    super.key,
    required this.label,
    this.onPressed,
    this.primary = false,
  });

  /// The word on the button.
  final String label;

  /// Called when the word is tapped. Null leaves it inert.
  final VoidCallback? onPressed;

  /// Use the accent for this command.
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final color = !enabled
        ? MetroTheme.of(context).disabled
        : primary
        ? MetroTheme.primaryLabel(context)
        : MetroTheme.of(context).foreground;
    return Semantics(
      button: enabled,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
          child: Text(
            label,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.clip,
            style: MetroTypography.control.style(color),
          ),
        ),
      ),
    );
  }
}
