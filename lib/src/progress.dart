import 'package:flutter/widgets.dart';

import 'theme.dart';

/// A flat bar that fills from the left.
///
/// [value] runs from 0 to 1. The filled part is [color], cobalt by default,
/// with square ends. The rest of the bar is [track].
class MetroProgress extends StatelessWidget {
  /// Bar filled to [value].
  const MetroProgress({
    super.key,
    required this.value,
    this.color = MetroColors.accent,
    this.track = MetroColors.track,
  });

  /// How full the bar is, from 0 to 1.
  final double value;

  /// Color of the filled part.
  final Color color;

  /// Color of the empty part.
  final Color track;

  /// Height of the bar.
  static const double barHeight = 8;

  @override
  Widget build(BuildContext context) {
    final filled = value.clamp(0.0, 1.0);
    return Semantics(
      label: 'progress',
      value: '${(filled * 100).round()}%',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
        child: SizedBox(
          height: barHeight,
          width: double.infinity,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              return Stack(
                children: [
                  Positioned.fill(
                    child: ColoredBox(color: track.resolveMetro(context)),
                  ),
                  if (filled > 0)
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: constraints.maxWidth * filled,
                      child: ColoredBox(color: color.resolveMetro(context)),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
