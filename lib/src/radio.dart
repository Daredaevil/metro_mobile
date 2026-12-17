import 'package:flutter/widgets.dart';

import 'colors.dart';
import 'fonts.dart';

/// One choice in a group. The label sits on the left. A circle sits on the
/// right, and a cobalt disc fills it when [value] matches [groupValue].
class MetroRadio<T> extends StatelessWidget {
  /// Choice titled [label]. Tapping reports [value] through [onChanged].
  const MetroRadio({
    super.key,
    required this.label,
    required this.value,
    required this.groupValue,
    this.onChanged,
    this.color = metroAccent,
    this.labelColor = const Color(0xFFFFFFFF),
  });

  /// Text on the left.
  final String label;

  /// Value this choice represents.
  final T value;

  /// Value of the selected choice in the group.
  final T? groupValue;

  /// Called with [value] when this choice is tapped.
  final ValueChanged<T>? onChanged;

  /// Color of the disc.
  final Color color;

  /// Color of [label].
  final Color labelColor;

  static const double _box = 22;

  @override
  Widget build(BuildContext context) {
    final selected = value == groupValue;
    final enabled = onChanged != null;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: label,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => onChanged?.call(value) : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.clip,
                  style: metroText(
                    size: 24,
                    weight: FontWeight.w200,
                    color: enabled ? labelColor : const Color(0xFF808080),
                    height: 1.1,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              CustomPaint(
                size: const Size.square(_box),
                painter: _RadioMark(selected: selected, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RadioMark extends CustomPainter {
  const _RadioMark({required this.selected, required this.color});

  final bool selected;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final ring = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, size.width / 2 - 1, ring);
    if (!selected) return;
    final disc = Paint()..color = color;
    canvas.drawCircle(center, 5, disc);
  }

  @override
  bool shouldRepaint(_RadioMark oldDelegate) {
    return oldDelegate.selected != selected || oldDelegate.color != color;
  }
}
