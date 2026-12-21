import 'package:flutter/widgets.dart';

import 'theme.dart';

/// A flat block that breathes while its content is still on the way.
///
/// The block is a sharp rectangle in [color]. Its strength eases between dim
/// and solid. There is no sweep and no shine.
class MetroSkeleton extends StatefulWidget {
  /// Block [height] tall. A null [width] takes the width it is given.
  const MetroSkeleton({
    super.key,
    required this.height,
    this.width,
    this.color = MetroColors.track,
  });

  /// Height of the block.
  final double height;

  /// Width of the block. Null fills the parent.
  final double? width;

  /// Fill. Defaults to the empty-track gray.
  final Color color;

  @override
  State<MetroSkeleton> createState() => _MetroSkeletonState();
}

class _MetroSkeletonState extends State<MetroSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath;

  @override
  void initState() {
    super.initState();
    _breath = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Semantics(
      label: 'progress',
      child: AnimatedBuilder(
        animation: _breath,
        builder: (BuildContext context, Widget? child) {
          final t = reduce
              ? 1.0
              : Curves.easeInOut.transform(_breath.value.clamp(0.0, 1.0));
          final alpha = 0.35 + 0.65 * t;
          return ColoredBox(
            color: widget.color.resolveMetro(context).withValues(alpha: alpha),
            child: child,
          );
        },
        child: SizedBox(
          width: widget.width ?? double.infinity,
          height: widget.height,
        ),
      ),
    );
  }
}
