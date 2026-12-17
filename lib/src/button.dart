import 'package:flutter/widgets.dart';

import 'colors.dart';
import 'fonts.dart';

/// A flat text command. There is no box around the word.
///
/// [primary] draws the word in cobalt. Otherwise the word is white.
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

  /// Cobalt when true, white otherwise.
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final color = !enabled
        ? const Color(0xFF808080)
        : primary
        ? metroAccent
        : const Color(0xFFFFFFFF);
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
            style: metroText(
              size: 20,
              weight: FontWeight.w300,
              color: color,
              height: 1.1,
            ),
          ),
        ),
      ),
    );
  }
}
