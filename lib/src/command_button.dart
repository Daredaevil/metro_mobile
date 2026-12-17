import 'package:flutter/widgets.dart';

import 'colors.dart';
import 'fonts.dart';

/// A full-width command with a title, an optional gray line, and an optional
/// mark.
///
/// There is still no box. The row dims while the finger is down.
class MetroCommandButton extends StatefulWidget {
  /// Command titled [label].
  const MetroCommandButton({
    super.key,
    required this.label,
    this.subtitle,
    this.icon,
    this.onPressed,
    this.primary = false,
  });

  /// The large word.
  final String label;

  /// Gray line under [label].
  final String? subtitle;

  /// Mark on the left.
  final Widget? icon;

  /// Called when the row is tapped. Null leaves it inert.
  final VoidCallback? onPressed;

  /// Cobalt title when true, white otherwise.
  final bool primary;

  @override
  State<MetroCommandButton> createState() => _MetroCommandButtonState();
}

class _MetroCommandButtonState extends State<MetroCommandButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final titleColor = !enabled
        ? const Color(0xFF808080)
        : widget.primary
        ? metroAccent
        : const Color(0xFFFFFFFF);
    return Semantics(
      button: enabled,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapUp: enabled ? (_) => setState(() => _down = false) : null,
        onTapCancel: enabled ? () => setState(() => _down = false) : null,
        onTap: widget.onPressed,
        child: Opacity(
          opacity: _down ? 0.45 : 1,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
            child: Row(
              children: [
                if (widget.icon != null) ...[
                  widget.icon!,
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.label,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.clip,
                        style: metroText(
                          size: 24,
                          weight: FontWeight.w200,
                          color: titleColor,
                          height: 1.1,
                        ),
                      ),
                      if (widget.subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          widget.subtitle!,
                          maxLines: 1,
                          softWrap: false,
                          overflow: TextOverflow.clip,
                          style: metroText(
                            size: 16,
                            weight: FontWeight.w300,
                            color: const Color(0xFF808080),
                            height: 1.2,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
