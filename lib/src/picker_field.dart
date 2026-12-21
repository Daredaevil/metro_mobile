import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'fonts.dart';

/// Shared closed face for the list, date and time pickers.
class PickerField extends StatefulWidget {
  const PickerField({
    super.key,
    required this.label,
    required this.value,
    required this.labelColor,
    required this.onTap,
  });
  final String label;
  final String value;
  final Color labelColor;
  final VoidCallback? onTap;

  @override
  State<PickerField> createState() => _PickerFieldState();
}

class _PickerFieldState extends State<PickerField> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final color = enabled
        ? widget.labelColor.resolveMetro(context)
        : const Color(0xFF777777);
    return Semantics(
      button: true,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapUp: enabled ? (_) => setState(() => _down = false) : null,
        onTapCancel: enabled ? () => setState(() => _down = false) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(widget.label, style: MetroTypography.secondary.style(color)),
              const SizedBox(height: 5),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: color, width: 2),
                  color: enabled && _down
                      ? MetroTheme.of(context).accentColor
                      : null,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                child: Text(
                  widget.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: MetroTypography.control.style(color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
