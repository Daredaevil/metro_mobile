import 'package:flutter/widgets.dart';

import 'button.dart';
import 'fonts.dart';

/// A text action in a [showMetroDialog].
class MetroDialogAction<T> {
  /// Action titled [label]. Closing the dialog returns [value].
  const MetroDialogAction(this.label, {this.value, this.primary = false});

  /// The word on the action.
  final String label;

  /// Value returned when this action is chosen.
  final T? value;

  /// Cobalt when true, white otherwise.
  final bool primary;
}

/// Opens a sharp dialog. The page behind it dims. The dialog leaves only
/// when an action is chosen.
Future<T?> showMetroDialog<T>({
  required BuildContext context,
  required String title,
  String? message,
  required List<MetroDialogAction<T>> actions,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: false,
    barrierLabel: title,
    barrierColor: const Color(0xCC000000),
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondary,
        ) {
          return _MetroDialog<T>(
            title: title,
            message: message,
            actions: actions,
          );
        },
    transitionBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondary,
          Widget child,
        ) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: child,
          );
        },
  );
}

class _MetroDialog<T> extends StatelessWidget {
  const _MetroDialog({
    required this.title,
    required this.actions,
    this.message,
  });

  final String title;
  final String? message;
  final List<MetroDialogAction<T>> actions;

  @override
  Widget build(BuildContext context) {
    final message = this.message;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF000000),
            border: Border.all(color: const Color(0xFFFFFFFF), width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    title,
                    style: metroText(
                      size: 28,
                      weight: FontWeight.w200,
                      color: const Color(0xFFFFFFFF),
                      height: 1.1,
                    ),
                  ),
                ),
                if (message != null) ...[
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      message,
                      style: metroText(
                        size: 18,
                        weight: FontWeight.w300,
                        color: const Color(0xFF808080),
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (final action in actions)
                      MetroButton(
                        label: action.label,
                        primary: action.primary,
                        onPressed: () =>
                            Navigator.of(context).pop(action.value),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
