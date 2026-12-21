import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'theme.dart';

/// A page that swings into view around the left edge of the display.
/// Push with Navigator.push. Back plays the same motion in reverse.
class MetroPageRoute<T> extends PageRouteBuilder<T> {
  MetroPageRoute({
    required WidgetBuilder builder,
    super.settings,
    bool fromTile = false,
  }) : super(
         allowSnapshotting: false,
         transitionDuration: Duration(milliseconds: fromTile ? 640 : 320),
         reverseTransitionDuration: Duration(
           milliseconds: fromTile ? 500 : 250,
         ),
         pageBuilder: (context, animation, secondary) => builder(context),
         transitionsBuilder: (context, animation, secondary, child) =>
             metroPageTransition(context, animation, child, fromTile),
       );
}

Widget metroPageTransition(
  BuildContext context,
  Animation<double> animation,
  Widget child,
  bool fromTile,
) {
  if (MediaQuery.disableAnimationsOf(context)) return child;
  final t = animation.value;
  final start = fromTile ? 0.56 : 0.0;
  final enter = Interval(start, 1, curve: Curves.easeOutCubic).transform(t);
  final cover = fromTile ? const Interval(0.485, 0.56).transform(t) : enter;
  return IgnorePointer(
    ignoring: !animation.isCompleted,
    child: ColoredBox(
      color: MetroTheme.of(context).background.withValues(alpha: cover),
      child: Opacity(
        opacity: (enter * 3).clamp(0.0, 1.0),
        child: Transform(
          alignment: Alignment.centerLeft,
          transform: Matrix4.identity()
            ..setEntry(3, 2, -0.0014)
            ..rotateY((1 - enter) * math.pi / 2),
          child: child,
        ),
      ),
    ),
  );
}

/// Binds Start destinations to a multitasking host when one is present.
class TaskLaunchTarget extends InheritedWidget {
  const TaskLaunchTarget({
    required this.launch,
    required this.homeRequests,
    required super.child,
    super.key,
  });
  final Animation<double>? Function(Key? key, bool fromTile) launch;
  final Listenable homeRequests;
  static TaskLaunchTarget? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<TaskLaunchTarget>();
  @override
  bool updateShouldNotify(TaskLaunchTarget oldWidget) => false;
}

/// Binds a tile to its packed position without changing the tile's key.
class TileLaunchTarget extends StatelessWidget {
  const TileLaunchTarget({
    required this.launch,
    required this.child,
    super.key,
  });
  final void Function(WidgetBuilder) launch;
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
