import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'button.dart';

/// One word in a [MetroButtonBar].
class MetroButtonBarItem {
  /// A word titled [label].
  const MetroButtonBarItem(this.label, {this.onPressed, this.primary = false});

  /// The word.
  final String label;

  /// Called when the word is tapped. Null leaves it inert.
  final VoidCallback? onPressed;

  /// Cobalt when true, white otherwise.
  final bool primary;
}

/// Several words in one row, split by a hairline.
///
/// This is the multi-button. Each word is a [MetroButton]. Nothing boxes them.
class MetroButtonBar extends StatelessWidget {
  /// Row of [items], in order.
  const MetroButtonBar({super.key, required this.items});

  /// Words, left to right.
  final List<MetroButtonBarItem> items;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0)
            SizedBox(
              width: 1,
              height: 18,
              child: ColoredBox(color: MetroTheme.of(context).track),
            ),
          MetroButton(
            label: items[i].label,
            onPressed: items[i].onPressed,
            primary: items[i].primary,
          ),
        ],
      ],
    );
  }
}
