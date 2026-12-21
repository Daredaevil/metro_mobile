import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'fonts.dart';

/// A text action in a [showMetroDialog].
class MetroDialogAction<T> {
  /// Action titled [label]. Closing the dialog returns [value].
  const MetroDialogAction(this.label, {this.value, this.primary = false});

  /// The word on the action.
  final String label;

  /// Value returned when this action is chosen.
  final T? value;

  /// Fill the action with the active accent when true.
  final bool primary;
}

/// Slides a full-width message panel down from the top of the phone.
Future<T?> showMetroDialog<T>({
  required BuildContext context,
  required String title,
  String? message,
  required List<MetroDialogAction<T>> actions,
}) {
  final themes = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context, rootNavigator: true).context,
  );
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: false,
    barrierLabel: title,
    barrierColor: const Color(0x99000000),
    transitionDuration: const Duration(milliseconds: 180),
    pageBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondary,
        ) {
          return themes.wrap(
            _MetroDialog<T>(title: title, message: message, actions: actions),
          );
        },
    transitionBuilder: (context, animation, secondary, child) {
      if (MediaQuery.disableAnimationsOf(context)) {
        return Align(alignment: Alignment.topCenter, child: child);
      }
      return Align(
        alignment: Alignment.topCenter,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0, -1),
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(animation),
          child: child,
        ),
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
    return Align(
      heightFactor: 1,
      alignment: Alignment.topCenter,
      child: ColoredBox(
        color: MetroTheme.of(context).surface,
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  namesRoute: true,
                  header: true,
                  child: Text(
                    title,
                    style: MetroTypography.title.style(
                      MetroTheme.of(context).foreground,
                    ),
                  ),
                ),
                if (message != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    message,
                    style: MetroTypography.body.style(
                      MetroTheme.of(context).foreground,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final columns =
                        actions.length == 2 &&
                            constraints.maxWidth >= 280 &&
                            MediaQuery.textScalerOf(context).scale(18) <= 24
                        ? 2
                        : 1;
                    return Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        for (final action in actions)
                          SizedBox(
                            width:
                                (constraints.maxWidth - 12 * (columns - 1)) /
                                columns,
                            child: _DialogButton(
                              label: action.label,
                              primary: action.primary,
                              onTap: () =>
                                  Navigator.of(context).pop(action.value),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DialogButton extends StatefulWidget {
  const _DialogButton({
    required this.label,
    required this.primary,
    required this.onTap,
  });
  final String label;
  final bool primary;
  final VoidCallback onTap;

  @override
  State<_DialogButton> createState() => _DialogButtonState();
}

class _DialogButtonState extends State<_DialogButton> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    final white = MetroTheme.of(context).foreground;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _down = true),
        onTapCancel: () => setState(() => _down = false),
        onTapUp: (_) => setState(() => _down = false),
        onTap: widget.onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: white, width: 2),
            color: _down
                ? white
                : widget.primary
                ? MetroTheme.of(context).accentColor
                : null,
          ),
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            style: MetroTypography.body.style(
              _down
                  ? MetroTheme.of(context).background
                  : widget.primary
                  ? MetroTheme.of(context).onAccent
                  : white,
            ),
          ),
        ),
      ),
    );
  }
}
