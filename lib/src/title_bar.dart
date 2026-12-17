import 'package:flutter/widgets.dart';

import 'app_bar.dart';
import 'fonts.dart';

/// A title for a page that is not a pivot.
///
/// The name sits on the left. [actions] are flat icons packed on the right.
/// The bottom [MetroPage] bar is separate from this row.
class MetroTitleBar extends StatelessWidget {
  /// Title row. [title] is shown as given.
  const MetroTitleBar({
    super.key,
    required this.title,
    this.actions = const <MetroCommand>[],
    this.foreground = const Color(0xFFFFFFFF),
  });

  /// Page name.
  final String title;

  /// Icon commands, left to right, on the right side.
  final List<MetroCommand> actions;

  /// Title and icon color.
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 0, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.clip,
              style: metroText(
                size: 32,
                weight: FontWeight.w200,
                color: foreground,
                height: 1,
                letterSpacing: -0.4,
              ),
            ),
          ),
          for (final action in actions)
            Semantics(
              button: action.onPressed != null,
              label: action.label,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: action.onPressed,
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Center(child: action.icon),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
