import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'app_bar.dart';
import 'fonts.dart';
import 'icons.dart';
import 'list_row.dart';
import 'navigation.dart';
import 'picker_field.dart';

/// One choice in a [MetroListPicker].
class MetroListPickerOption<T> {
  /// Choice [value] titled [label].
  const MetroListPickerOption({required this.value, required this.label});

  /// Value reported when this row is chosen.
  final T value;

  /// Row text.
  final String label;
}

/// Up to five options open at the field. Longer lists use a full page.
class MetroListPicker<T> extends StatelessWidget {
  /// Picker titled [label], showing the option whose value equals [value].
  const MetroListPicker({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    this.onChanged,
    this.labelColor = MetroColors.foreground,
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
    final navigator = Navigator.of(context);
    final themes = InheritedTheme.capture(from: context, to: navigator.context);
    final box = context.findRenderObject()! as RenderBox;
    final fieldWidth = box.size.width;
    final origin = box.localToGlobal(
      Offset.zero,
      ancestor: navigator.overlay!.context.findRenderObject(),
    );
    final route = options.length > 5
        ? MetroPageRoute<T>(
            builder: (_) => themes.wrap(
              _PickerPage<T>(title: label, value: value, options: options),
            ),
          )
        : RawDialogRoute<T>(
            barrierDismissible: true,
            barrierLabel: 'dismiss',
            barrierColor: const Color(0x66000000),
            transitionDuration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 150),
            pageBuilder: (context, animation, secondary) => themes.wrap(
              Builder(
                builder: (context) =>
                    _shortList(context, animation, origin, fieldWidth),
              ),
            ),
          );
    final picked = await navigator.push<T>(route);
    if (context.mounted && picked != null) onChanged?.call(picked);
  }

  Widget _shortList(
    BuildContext context,
    Animation<double> animation,
    Offset origin,
    double fieldWidth,
  ) {
    final insets = MediaQuery.paddingOf(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final scaler = MediaQuery.textScalerOf(context);
    final rowHeight =
        scaler.scale(MetroTypography.control.size) *
            MetroTypography.control.height +
        24;
    final fieldTop =
        origin.dy +
        8 +
        scaler.scale(MetroTypography.secondary.size) *
            MetroTypography.secondary.height +
        5;
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = (constraints.maxHeight - insets.vertical - keyboard)
            .clamp(0.0, double.infinity);
        final height = (rowHeight * options.length).clamp(0.0, available);
        final top = fieldTop.clamp(
          insets.top,
          insets.top + (available - height),
        );
        final width = (fieldWidth - 24).clamp(0.0, constraints.maxWidth);
        return Stack(
          children: [
            Positioned(
              top: top,
              left: (origin.dx + 12).clamp(0.0, constraints.maxWidth - width),
              width: width,
              child: SizeTransition(
                alignment: Alignment.topCenter,
                sizeFactor: animation.drive(
                  CurveTween(curve: Curves.easeOutCubic),
                ),
                child: SizedBox(
                  height: height,
                  child: ColoredBox(
                    color: MetroTheme.of(context).foreground,
                    child: ListView(
                      padding: EdgeInsets.zero,
                      itemExtent: rowHeight,
                      children: [
                        for (final option in options) _choice(context, option),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _choice(BuildContext context, MetroListPickerOption<T> option) {
    final selected = option.value == value;
    final theme = MetroTheme.of(context);
    final panel = theme.copyWith(
      brightness: theme.isDark ? Brightness.light : Brightness.dark,
    );
    return Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.of(context).pop(option.value),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              option.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: MetroTypography.control.style(
                selected ? panel.accentText : MetroTheme.of(context).background,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => PickerField(
    label: label,
    value: _current,
    labelColor: labelColor,
    onTap: onChanged == null || options.isEmpty ? null : () => _open(context),
  );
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
      color: MetroTheme.of(context).background,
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
                  style: MetroTypography.page.style(
                    MetroTheme.of(context).foreground,
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  children: [
                    for (final option in options)
                      MetroListRow(
                        title: option.label,
                        titleColor: option.value == value
                            ? MetroTheme.of(context).accentText
                            : MetroTheme.of(context).foreground,
                        onPressed: () {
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
