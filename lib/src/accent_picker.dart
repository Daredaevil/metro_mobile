import 'package:flutter/widgets.dart';

import 'fonts.dart';
import 'icons.dart';
import 'theme.dart';

/// The standard phone swatches. Use in a bounded panel or a full page.
class MetroAccentPicker extends StatelessWidget {
  const MetroAccentPicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelBuilder,
  });
  final MetroAccent value;
  final ValueChanged<MetroAccent> onChanged;
  final String Function(MetroAccent)? labelBuilder;
  @override
  Widget build(BuildContext context) {
    final theme = MetroTheme.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final columns = box.maxWidth >= 520 ? 5 : 4;
        final side = (box.maxWidth - 24 - (columns - 1) * 8) / columns;
        return GridView.count(
          crossAxisCount: columns,
          padding: const EdgeInsets.all(12),
          crossAxisSpacing: 8,
          mainAxisSpacing: 10,
          childAspectRatio:
              side / (side + MediaQuery.textScalerOf(context).scale(21)),
          children: [
            for (final accent in MetroAccent.values)
              Semantics(
                container: true,
                button: true,
                selected: value == accent,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(accent),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ColoredBox(
                          color: accent.color,
                          child: Align(
                            alignment: Alignment.topRight,
                            child: value == accent
                                ? Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: MetroIcon(
                                      MetroIconKind.accept,
                                      color: MetroThemeData.inkFor(
                                        accent.color,
                                      ),
                                      size: 24,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          labelBuilder?.call(accent) ?? accent.name,
                          maxLines: 1,
                          style: MetroTypography.caption.style(
                            theme.foreground,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
