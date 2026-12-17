import 'package:flutter/widgets.dart';

import 'app_bar.dart';
import 'fonts.dart';
import 'icons.dart';
import 'list_row.dart';

/// One choice in a [MetroListPicker].
class MetroListPickerOption<T> {
  /// Choice [value] titled [label].
  const MetroListPickerOption({required this.value, required this.label});

  /// Value reported when this row is chosen.
  final T value;

  /// Row text.
  final String label;
}

/// A row that opens a full-screen list of choices.
///
/// The current choice sits on the right in gray. Choosing a row closes the
/// list and reports that value.
class MetroListPicker<T> extends StatelessWidget {
  /// Picker titled [label], showing the option whose value equals [value].
  const MetroListPicker({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    this.onChanged,
    this.labelColor = const Color(0xFFFFFFFF),
  });

  /// Name of the field.
  final String label;

  /// Current choice.
  final T value;

  /// Choices, in order.
  final List<MetroListPickerOption<T>> options;

  /// Called with the choice that was tapped.
  final ValueChanged<T>? onChanged;

  /// Color of [label].
  final Color labelColor;

  String get _current {
    for (final option in options) {
      if (option.value == value) return option.label;
    }
    return '';
  }

  Future<void> _open(BuildContext context) async {
    final enabled = onChanged != null;
    if (!enabled) return;
    final picked = await Navigator.of(context).push<T>(
      PageRouteBuilder<T>(
        transitionDuration: const Duration(milliseconds: 180),
        reverseTransitionDuration: const Duration(milliseconds: 180),
        pageBuilder:
            (
              BuildContext context,
              Animation<double> animation,
              Animation<double> secondary,
            ) {
              return _PickerPage<T>(
                title: label,
                value: value,
                options: options,
              );
            },
        transitionsBuilder:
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
      ),
    );
    if (picked != null) onChanged?.call(picked);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled ? () => _open(context) : null,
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
            Text(
              _current,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.clip,
              style: metroText(
                size: 18,
                weight: FontWeight.w300,
                color: const Color(0xFF808080),
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickerPage<T> extends StatelessWidget {
  const _PickerPage({
    required this.title,
    required this.value,
    required this.options,
  });

  final String title;
  final T value;
  final List<MetroListPickerOption<T>> options;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF000000),
      child: SafeArea(
        child: MetroPage(
          actions: [
            MetroCommand(
              icon: const MetroIcon(MetroIconKind.back),
              label: 'back',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                child: Text(
                  title.toLowerCase(),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.clip,
                  style: metroText(
                    size: 40,
                    weight: FontWeight.w200,
                    color: const Color(0xFFFFFFFF),
                    height: 1,
                    letterSpacing: -0.6,
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    for (final option in options)
                      MetroListRow(
                        title: option.label,
                        selected: option.value == value,
                        onSelected: (bool _) {
                          Navigator.of(context).pop(option.value);
                        },
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
