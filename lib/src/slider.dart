import 'package:flutter/widgets.dart';

import 'theme.dart';

/// A straight track with a square thumb.
///
/// [value] runs from 0 to 1. Cobalt fills from the left up to the thumb.
/// The rest of the track is gray. Dragging the row moves the thumb.
class MetroSlider extends StatelessWidget {
  /// Slider at [value]. [onChanged] receives the next value. A null
  /// [onChanged] leaves the slider inert.
  const MetroSlider({
    super.key,
    required this.value,
    this.onChanged,
    this.color = MetroColors.accent,
    this.track = MetroColors.track,
    this.thumb = MetroColors.foreground,
  });

  /// Position of the thumb, from 0 to 1.
  final double value;

  /// Called with the next value while the thumb is dragged.
  final ValueChanged<double>? onChanged;

  /// Color of the filled part.
  final Color color;

  /// Color of the empty part.
  final Color track;

  /// Color of the square thumb.
  final Color thumb;

  static const double _thumbSize = 18;
  static const double _trackHeight = 8;

  @override
  Widget build(BuildContext context) {
    final filled = value.clamp(0.0, 1.0);
    return Semantics(
      slider: true,
      value: '${(filled * 100).round()}%',
      enabled: onChanged != null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: SizedBox(
          height: 48,
          width: double.infinity,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final width = constraints.maxWidth;
              final travel = (width - _thumbSize).clamp(1.0, double.infinity);
              final left = travel * filled;
              void report(double dx) {
                onChanged?.call(
                  ((dx - _thumbSize / 2) / travel).clamp(0.0, 1.0),
                );
              }

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragUpdate: onChanged == null
                    ? null
                    : (DragUpdateDetails details) =>
                          report(details.localPosition.dx),
                onTapDown: onChanged == null
                    ? null
                    : (TapDownDetails details) =>
                          report(details.localPosition.dx),
                child: Stack(
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: (48 - _trackHeight) / 2,
                      height: _trackHeight,
                      child: ColoredBox(color: track.resolveMetro(context)),
                    ),
                    Positioned(
                      left: 0,
                      top: (48 - _trackHeight) / 2,
                      width: left + _thumbSize / 2,
                      height: _trackHeight,
                      child: ColoredBox(color: color.resolveMetro(context)),
                    ),
                    Positioned(
                      left: left,
                      top: (48 - _thumbSize) / 2,
                      width: _thumbSize,
                      height: _thumbSize,
                      child: ColoredBox(color: thumb.resolveMetro(context)),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
