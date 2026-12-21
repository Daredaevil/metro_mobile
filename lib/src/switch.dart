import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'fonts.dart';

/// A labeled switch. The label sits on the left. A rectangular thumb slides in a
/// straight track on the right, and the track turns [accent] when [value] is on.
class MetroSwitch extends StatefulWidget {
  /// Switch titled [label]. [onChanged] receives the next value. A null
  /// [onChanged] leaves the switch inert.
  const MetroSwitch({
    super.key,
    required this.label,
    required this.value,
    this.onChanged,
    this.accent = MetroColors.accent,
    this.labelColor = MetroColors.foreground,
    this.onLabel = 'On',
    this.offLabel = 'Off',
    this.thumbColor = MetroColors.foreground,
  });

  /// Text on the left.
  final String label;

  /// Whether the switch is on.
  final bool value;

  /// Called with the next value after a tap or drag.
  final ValueChanged<bool>? onChanged;

  /// Localized state text when enabled.
  final String onLabel;

  /// Localized state text when off.
  final String offLabel;

  /// Track color while on. Defaults to cobalt.
  final Color accent;

  /// Color of [label].
  final Color labelColor;

  /// Color of the thumb.
  final Color thumbColor;

  @override
  State<MetroSwitch> createState() => _MetroSwitchState();
}

class _MetroSwitchState extends State<MetroSwitch>
    with SingleTickerProviderStateMixin {
  static const _travel = 44.0;
  late final _slide = AnimationController(
    vsync: this,
    value: widget.value ? 1 : 0,
  );

  void _settle() {
    _slide.animateTo(
      widget.value ? 1 : 0,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void didUpdateWidget(MetroSwitch oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value || widget.onChanged == null) _settle();
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  void _finish(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    final next = velocity.abs() > 300 ? velocity > 0 : _slide.value >= 0.5;
    if (next != widget.value) widget.onChanged?.call(next);
    _settle();
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onChanged != null;
    final ink = enabled
        ? widget.thumbColor.resolveMetro(context)
        : const Color(0xFF777777);
    return Semantics(
      toggled: widget.value,
      enabled: enabled,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? () => widget.onChanged!(!widget.value) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: ExcludeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.label,
                        style: MetroTypography.secondary.style(
                          enabled ? MetroTheme.of(context).muted : ink,
                        ),
                      ),
                      Text(
                        widget.value ? widget.onLabel : widget.offLabel,
                        style: MetroTypography.control.style(
                          enabled
                              ? widget.labelColor.resolveMetro(context)
                              : ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragStart: enabled
                    ? (details) {
                        _slide.value =
                            (details.localPosition.dx - 10) / _travel;
                      }
                    : null,
                onHorizontalDragUpdate: enabled
                    ? (d) => _slide.value += d.delta.dx / _travel
                    : null,
                onHorizontalDragCancel: enabled ? _settle : null,
                onHorizontalDragEnd: enabled ? _finish : null,
                child: SizedBox(
                  width: 64,
                  height: 48,
                  child: AnimatedBuilder(
                    animation: _slide,
                    builder: (context, child) => Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 56,
                          height: 20,
                          decoration: BoxDecoration(
                            border: Border.all(color: ink, width: 2),
                          ),
                          padding: const EdgeInsets.all(2),
                          child: ColoredBox(
                            color: Color.lerp(
                              MetroTheme.of(context).background,
                              enabled
                                  ? widget.accent.resolveMetro(context)
                                  : const Color(0xFF555555),
                              _slide.value,
                            )!,
                          ),
                        ),
                        Positioned(
                          left: _travel * _slide.value,
                          top: 10,
                          width: 20,
                          height: 28,
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: MetroTheme.of(context).background,
                                width: 2,
                              ),
                            ),
                            child: ColoredBox(color: ink),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
