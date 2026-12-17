import 'package:flutter/widgets.dart';

import 'colors.dart';
import 'fonts.dart';

/// A labeled switch. The label sits on the left. A square thumb slides in a
/// straight track on the right, and the track turns [accent] when [value] is on.
class MetroSwitch extends StatefulWidget {
  /// Switch titled [label]. [onChanged] receives the next value. A null
  /// [onChanged] leaves the switch inert.
  const MetroSwitch({
    super.key,
    required this.label,
    required this.value,
    this.onChanged,
    this.accent = metroAccent,
    this.labelColor = const Color(0xFFFFFFFF),
    this.thumbColor = const Color(0xFFFFFFFF),
  });

  /// Text on the left.
  final String label;

  /// Whether the switch is on.
  final bool value;

  /// Called with the next value when the row is tapped.
  final ValueChanged<bool>? onChanged;

  /// Track color while on. Defaults to cobalt.
  final Color accent;

  /// Color of [label].
  final Color labelColor;

  /// Color of the square thumb.
  final Color thumbColor;

  static const double _trackWidth = 56;
  static const double _trackHeight = 28;
  static const double _thumb = 22;
  static const double _inset = 3;

  @override
  State<MetroSwitch> createState() => _MetroSwitchState();
}

class _MetroSwitchState extends State<MetroSwitch>
    with SingleTickerProviderStateMixin {
  late final AnimationController _slide;

  @override
  void initState() {
    super.initState();
    _slide = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
      value: widget.value ? 1 : 0,
    );
  }

  @override
  void didUpdateWidget(MetroSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value == oldWidget.value) return;
    if (widget.value) {
      _slide.forward();
    } else {
      _slide.reverse();
    }
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  void _tap() {
    widget.onChanged?.call(!widget.value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onChanged != null;
    return Semantics(
      toggled: widget.value,
      label: widget.label,
      enabled: enabled,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? _tap : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.clip,
                  style: metroText(
                    size: 24,
                    weight: FontWeight.w200,
                    color: enabled
                        ? widget.labelColor
                        : const Color(0xFF808080),
                    height: 1.1,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              AnimatedBuilder(
                animation: _slide,
                builder: (BuildContext context, Widget? child) {
                  final t = Curves.easeOutCubic.transform(_slide.value);
                  final travel =
                      MetroSwitch._trackWidth -
                      MetroSwitch._thumb -
                      MetroSwitch._inset * 2;
                  final track = Color.lerp(
                    const Color(0xFF3A3A3A),
                    widget.accent,
                    t,
                  )!;
                  return SizedBox(
                    width: MetroSwitch._trackWidth,
                    height: MetroSwitch._trackHeight,
                    child: Stack(
                      children: [
                        Positioned.fill(child: ColoredBox(color: track)),
                        Positioned(
                          left: MetroSwitch._inset + travel * t,
                          top: MetroSwitch._inset,
                          width: MetroSwitch._thumb,
                          height: MetroSwitch._thumb,
                          child: child!,
                        ),
                      ],
                    ),
                  );
                },
                child: ColoredBox(color: widget.thumbColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
