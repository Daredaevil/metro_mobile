import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'fonts.dart';

/// One configurable shortcut in the Action Center strip.
class MetroQuickAction {
  const MetroQuickAction({
    required this.label,
    required this.icon,
    required this.active,
    required this.onChanged,
  });
  final String label;
  final Widget icon;
  final bool active;
  final ValueChanged<bool> onChanged;
}

/// A timestamped notification. Use a stable unique id across rebuilds.
class MetroNotification {
  const MetroNotification({
    required this.id,
    required this.app,
    required this.icon,
    required this.title,
    required this.time,
    required this.onTap,
    this.body,
  });
  final String id, app, title;
  final String? body;
  final Widget icon;
  final DateTime time;
  final VoidCallback onTap;
}

/// The full shade. The parent owns notifications and toggle values.
class MetroActionCenter extends StatelessWidget {
  const MetroActionCenter({
    super.key,
    required this.actions,
    required this.notifications,
    required this.onDismiss,
    required this.onClear,
    required this.onSettings,
    this.statusBar,
    this.accent = MetroColors.accent,
  }) : assert(actions.length > 0 && actions.length <= 5);
  final List<MetroQuickAction> actions;
  final List<MetroNotification> notifications;
  final ValueChanged<MetroNotification> onDismiss;
  final VoidCallback onClear, onSettings;
  final Widget? statusBar;
  final Color accent;

  Widget _action(BuildContext context, MetroQuickAction a) => Expanded(
    child: Semantics(
      button: true,
      toggled: a.active,
      container: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => a.onChanged(!a.active),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 105),
                height: 50,
                alignment: Alignment.center,
                color: a.active
                    ? accent.resolveMetro(context)
                    : const Color(0xff454545),
                child: MetroTheme.onFill(
                  context,
                  a.active
                      ? accent.resolveMetro(context)
                      : const Color(0xff454545),
                  a.icon,
                ),
              ),
              const SizedBox(height: 3),
              Align(
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(a.label, style: MetroTypography.caption.style()),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _button(String label, VoidCallback tap) => Semantics(
    button: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: tap,
      child: Container(
        height: 42,
        alignment: Alignment.center,
        child: Text(
          label,
          style: MetroTypography.appName.style().copyWith(fontSize: 13),
        ),
      ),
    ),
  );

  Widget _item(BuildContext context, MetroNotification n) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);
    final stamp = '${n.time.hour}:${n.time.minute.toString().padLeft(2, '0')}';
    return Dismissible(
      key: ValueKey(n.id),
      direction: DismissDirection.startToEnd,
      movementDuration: duration,
      resizeDuration: duration,
      onDismissed: (_) => onDismiss(n),
      child: Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: n.onTap,
          child: Padding(
            padding: const EdgeInsets.only(left: 36, top: 5, bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        n.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: MetroTypography.section.style(),
                      ),
                    ),
                    Text(
                      stamp,
                      style: MetroTypography.caption.style(
                        const Color(0xffbbbbbb),
                      ),
                    ),
                  ],
                ),
                if (n.body != null)
                  Text(
                    n.body!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: MetroTypography.secondary.style(
                      const Color(0xffdddddd),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sorted = notifications.toList()
      ..sort((a, b) => b.time.compareTo(a.time));
    final groups = <String, List<MetroNotification>>{};
    for (final n in sorted) {
      groups.putIfAbsent(n.app, () => []).add(n);
    }
    return ColoredBox(
      color: const Color(0xff202020),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 22),
        child: Column(
          children: [
            SizedBox(height: 30, child: statusBar),
            SizedBox(
              height: 74,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [for (final a in actions) _action(context, a)],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Row(
                children: [
                  if (sorted.isNotEmpty) _button('CLEAR ALL', onClear),
                  const Spacer(),
                  _button('ALL SETTINGS', onSettings),
                ],
              ),
            ),
            Expanded(
              child: _Sweep(
                onClear: onClear,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final entry in groups.entries)
                        KeyedSubtree(
                          key: ValueKey(entry.key),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 12,
                                  bottom: 4,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 26,
                                      height: 26,
                                      alignment: Alignment.center,
                                      color: accent.resolveMetro(context),
                                      child: MetroTheme.onFill(
                                        context,
                                        accent.resolveMetro(context),
                                        entry.value.first.icon,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        entry.key,
                                        style: MetroTypography.secondary.style(
                                          const Color(0xffcccccc),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              for (final n in entry.value) _item(context, n),
                            ],
                          ),
                        ),
                      if (sorted.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 32),
                          child: Text(
                            'No notifications',
                            textAlign: TextAlign.center,
                            style: MetroTypography.secondary.style(
                              const Color(0xffbbbbbb),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Observe the pair without taking single-finger drags away from Dismissible
// or vertical scrolling. Both fingers must travel right together.
class _Sweep extends StatefulWidget {
  const _Sweep({required this.onClear, required this.child});
  final VoidCallback onClear;
  final Widget child;
  @override
  State<_Sweep> createState() => _SweepState();
}

class _SweepState extends State<_Sweep> {
  final _travel = <int, Offset>{};
  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.opaque,
    onPointerDown: (e) => _travel[e.pointer] = Offset.zero,
    onPointerUp: (e) => _travel.remove(e.pointer),
    onPointerCancel: (_) => _travel.clear(),
    onPointerMove: (e) {
      if (!_travel.containsKey(e.pointer)) return;
      _travel[e.pointer] = _travel[e.pointer]! + e.delta;
      if (_travel.length == 2 &&
          _travel.values.every(
            (v) => v.dx > context.size!.width * .32 && v.dy.abs() < v.dx * .5,
          )) {
        _travel.clear();
        widget.onClear();
      }
    },
    child: widget.child,
  );
}
