import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'fonts.dart';

/// An outlined icon command in the centre of a [MetroPage] bar.
class MetroCommand {
  /// A flat [icon] with a semantics [label].
  const MetroCommand({required this.icon, required this.label, this.onPressed});

  /// Glyph shown in the bar.
  final Widget icon;

  /// Command name, also shown when the bar expands.
  final String label;

  /// Called when the icon is tapped.
  final VoidCallback? onPressed;
}

/// A text row in the menu opened by the ellipsis.
class MetroMenuItem {
  /// A menu row titled [label].
  const MetroMenuItem(this.label, {this.onPressed});

  /// Row text, shown as given.
  final String label;

  /// Called after the menu closes.
  final VoidCallback? onPressed;
}

/// A phone page with an application bar along the bottom.
///
/// [actions] are centred ringed icons. When [menu] is not empty, an
/// ellipsis sits on the right and opens those items as text rows above the
/// icons. The menu covers the page; the page itself does not move.
class MetroPage extends StatefulWidget {
  /// Page [body] with an optional bar.
  const MetroPage({
    super.key,
    required this.body,
    this.actions = const <MetroCommand>[],
    this.menu = const <MetroMenuItem>[],
    this.background = MetroColors.background,
    this.foreground = MetroColors.foreground,
  });

  /// Content above the bar.
  final Widget body;

  /// Icon commands, left to right.
  final List<MetroCommand> actions;

  /// Text commands revealed by the ellipsis.
  final List<MetroMenuItem> menu;

  /// Bar and page fill.
  final Color background;

  /// Icon and menu color.
  final Color foreground;

  /// Height of the icon row.
  static const double barHeight = 72;

  @override
  State<MetroPage> createState() => _MetroPageState();
}

const double _menuRowHeight = 48;

class _MetroPageState extends State<MetroPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _menu;

  @override
  void initState() {
    super.initState();
    _menu = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
  }

  @override
  void dispose() {
    _menu.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_menu.status == AnimationStatus.forward || _menu.value == 1) {
      _menu.reverse();
    } else {
      _menu.forward();
    }
  }

  void _choose(MetroMenuItem item) {
    _menu.reverse();
    item.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final showMenu = widget.menu.isNotEmpty;
    return ColoredBox(
      color: widget.background.resolveMetro(context),
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.only(bottom: MetroPage.barHeight),
              child: widget.body,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AnimatedBuilder(
              animation: _menu,
              builder: (BuildContext context, Widget? child) {
                final revealed = Curves.easeOutCubic.transform(_menu.value);
                return ColoredBox(
                  color: widget.background.resolveMetro(context),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_menu.value > 0)
                        ClipRect(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            heightFactor: revealed,
                            child: child,
                          ),
                        ),
                      _IconRow(
                        actions: widget.actions,
                        foreground: widget.foreground.resolveMetro(context),
                        showMenu: showMenu,
                        reveal: revealed,
                        onMenu: _toggle,
                      ),
                    ],
                  ),
                );
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final item in widget.menu)
                    _MenuRow(
                      label: item.label,
                      color: widget.foreground.resolveMetro(context),
                      onPressed: () => _choose(item),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconRow extends StatelessWidget {
  const _IconRow({
    required this.actions,
    required this.foreground,
    required this.showMenu,
    required this.reveal,
    required this.onMenu,
  });

  final List<MetroCommand> actions;
  final Color foreground;
  final bool showMenu;
  final double reveal;
  final VoidCallback onMenu;

  Widget _command(MetroCommand action) => _Pressable(
    label: action.label,
    onPressed: action.onPressed,
    child: SizedBox(
      width: 72,
      height: MetroPage.barHeight,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.translate(
            offset: Offset(0, -9 * reveal),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: foreground, width: 2),
              ),
              padding: const EdgeInsets.all(4),
              child: FittedBox(fit: BoxFit.scaleDown, child: action.icon),
            ),
          ),
          if (reveal > 0)
            Positioned(
              bottom: 2,
              height: 20,
              left: 2,
              right: 2,
              child: ExcludeSemantics(
                child: Opacity(
                  opacity: reveal,
                  child: Center(
                    child: Text(
                      action.label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: MetroTypography.caption.style(foreground),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MetroPage.barHeight,
      child: Row(
        children: [
          if (showMenu) const SizedBox(width: 56),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final action in actions) Flexible(child: _command(action)),
              ],
            ),
          ),
          if (showMenu)
            _Pressable(
              label: 'more',
              selected: reveal > 0.5,
              onPressed: onMenu,
              child: SizedBox(
                width: 56,
                height: MetroPage.barHeight,
                child: Center(child: _Ellipsis(color: foreground)),
              ),
            ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return _Pressable(
      label: label,
      onPressed: onPressed,
      child: SizedBox(
        height: _menuRowHeight,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              label,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.clip,
              style: MetroTypography.control.style(color),
            ),
          ),
        ),
      ),
    );
  }
}

class _Ellipsis extends StatelessWidget {
  const _Ellipsis({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(22, 6),
      painter: _EllipsisPainter(color),
    );
  }
}

class _EllipsisPainter extends CustomPainter {
  const _EllipsisPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final y = size.height / 2;
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(Offset(3 + i * 8, y), 2, paint);
    }
  }

  @override
  bool shouldRepaint(_EllipsisPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _Pressable extends StatefulWidget {
  const _Pressable({
    required this.label,
    required this.child,
    this.onPressed,
    this.selected = false,
  });

  final String label;
  final Widget child;
  final VoidCallback? onPressed;
  final bool selected;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: widget.onPressed != null,
      label: widget.label,
      selected: widget.selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: widget.onPressed == null
            ? null
            : (_) => setState(() => _down = true),
        onTap: widget.onPressed,
        onTapUp: widget.onPressed == null
            ? null
            : (_) => setState(() => _down = false),
        onTapCancel: widget.onPressed == null
            ? null
            : () => setState(() => _down = false),
        child: Opacity(opacity: _down ? 0.45 : 1, child: widget.child),
      ),
    );
  }
}
