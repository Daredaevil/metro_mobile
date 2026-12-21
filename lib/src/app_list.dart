part of 'start_screen.dart';

class _AppList extends StatefulWidget {
  const _AppList({
    super.key,
    required this.apps,
    required this.pinned,
    required this.pin,
  });
  final List<MetroStartApp> apps;
  final bool Function(MetroStartApp) pinned;
  final ValueChanged<MetroStartApp> pin;
  @override
  State<_AppList> createState() => _ListState();
}

class _ListState extends State<_AppList> {
  final _scroll = ScrollController();
  final _search = TextEditingController();
  final _focus = FocusNode();
  final _keys = <String, GlobalKey>{};
  bool _jump = false, _searching = false;
  MetroStartApp? _menu;
  String _letter(String name) {
    final first = name.trim().toLowerCase().characters.firstOrNull ?? '#';
    return RegExp('[a-z]').hasMatch(first) ? first : '#';
  }

  @override
  void dispose() {
    _scroll.dispose();
    _focus.dispose();
    _search.dispose();
    super.dispose();
  }

  bool dismiss() {
    if (_menu == null && !_jump && !_searching) return false;
    _close();
    return true;
  }

  void _close() {
    setState(() {
      if (_menu != null) {
        _menu = null;
        return;
      }
      _jump = false;
      _searching = false;
      _search.clear();
    });
  }

  void _go(String letter) {
    setState(() => _jump = false);
    final item = _keys[letter]?.currentContext;
    if (item != null) {
      Scrollable.ensureVisible(
        item,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _launch(MetroTile tile) {
    if (TaskLaunchTarget.of(context)?.launch(tile.key, false) != null) return;
    if (tile.destination != null) {
      Navigator.of(context)
          .push(MetroPageRoute<void>(builder: tile.destination!));
    } else {
      tile.onPressed?.call();
    }
  }

  Widget _row(MetroStartApp app) => Column(
    children: [
      Semantics(
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _launch(app.tile),
          onLongPress: () => setState(() => _menu = app),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  color: app.color.resolveMetro(context),
                  child: MetroTheme.onFill(
                    context,
                    app.color.resolveMetro(context),
                    app.icon,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    app.name,
                    style: MetroTypography.control.style(
                      MetroTheme.of(context).foreground,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      if (_menu == app)
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            _close();
            if (!widget.pinned(app)) {
              _close();
              widget.pin(app);
            }
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            color: MetroTheme.of(context).surface,
            child: Text(
              widget.pinned(app) ? 'already pinned' : 'pin to start',
              style: MetroTypography.control.style(
                MetroTheme.of(context).foreground,
              ),
            ),
          ),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final groups = <String, List<MetroStartApp>>{};
    for (final app in widget.apps) {
      if (!app.name.toLowerCase().contains(_search.text.toLowerCase())) {
        continue;
      }
      groups.putIfAbsent(_letter(app.name), () => []).add(app);
    }
    final letters = groups.keys.toList()..sort();
    for (final group in groups.values) {
      group.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
    }
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 8, 0),
          child: Column(
            children: [
              if (_searching)
                Row(
                  children: [
                    Expanded(
                      child: MetroTextBox(
                        controller: _search,
                        focusNode: _focus,
                        placeholder: 'search apps',
                        onChanged: (_) => setState(() => _menu = null),
                      ),
                    ),
                    _action(
                      context,
                      'close search',
                      MetroIconKind.close,
                      _close,
                    ),
                  ],
                ),
              Expanded(
                child: SingleChildScrollView(
                  controller: _scroll,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (letters.isEmpty)
                        Text(
                          'no results',
                          style: MetroTypography.control.style(
                            MetroTheme.of(context).foreground,
                          ),
                        ),
                      for (final letter in letters) ...[
                        if (!_searching)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: GestureDetector(
                              key: _keys.putIfAbsent(letter, GlobalKey.new),
                              behavior: HitTestBehavior.opaque,
                              onTap: () => setState(() {
                                _menu = null;
                                _jump = true;
                              }),
                              child: Container(
                                width: 48,
                                height: 48,
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                padding: const EdgeInsets.only(left: 5),
                                alignment: Alignment.bottomLeft,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: MetroTheme.of(context).accentColor,
                                    width: 2,
                                  ),
                                ),
                                child: Text(
                                  letter,
                                  style: MetroTypography.page.style(
                                    MetroTheme.of(context).accentColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        for (final app in groups[letter]!) _row(app),
                      ],
                      const SizedBox(height: 36),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!_searching)
          Positioned(
            top: 14,
            right: 8,
            child: _action(context, 'search apps', MetroIconKind.search, () {
              setState(() => _searching = true);
              _focus.requestFocus();
            }, circle: true),
          ),
        if (_jump)
          Positioned.fill(
            child: ColoredBox(
              color: MetroTheme.of(context).background,
              child: Center(
                child: LayoutBuilder(
                  builder: (context, box) => SizedBox(
                    width: (box.maxHeight * 4 / 7 + 4).clamp(220.0, 600.0),
                    child: GridView.count(
                      shrinkWrap: true,
                      crossAxisCount: 4,
                      padding: const EdgeInsets.all(10),
                      mainAxisSpacing: 7,
                      crossAxisSpacing: 7,
                      children: [
                        for (final l in '#abcdefghijklmnopqrstuvwxyz'.split(''))
                          GestureDetector(
                            onTap: groups.containsKey(l) ? () => _go(l) : null,
                            child: Container(
                              color: groups.containsKey(l)
                                  ? MetroTheme.of(context).accentColor
                                  : MetroTheme.of(context).surface,
                              alignment: Alignment.bottomLeft,
                              padding: const EdgeInsets.all(5),
                              child: Text(
                                l,
                                style: MetroTypography.page.style(
                                  groups.containsKey(l)
                                      ? MetroTheme.of(context).onAccent
                                      : const Color(0xff888888),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
