part of 'main.dart';

class _Phone extends StatefulWidget {
  const _Phone();
  @override
  State<_Phone> createState() => _PhoneState();
}

class _PhoneState extends State<_Phone> {
  final _host = GlobalKey<MetroTaskHostState>();
  late final _tasks = [
    for (final app in _catalog)
      MetroTask(
        id: app.tile.key! as LocalKey,
        name: app.name,
        icon: app.icon,
        builder: app.tile.destination!,
      ),
  ];
  late final _settingsTask = MetroTask(
    id: const ValueKey('system-settings'),
    name: 'settings',
    icon: const MetroIcon(MetroIconKind.settings),
    builder: _settings,
  );
  late final _searchTask = MetroTask(
    id: const ValueKey('system-search'),
    name: 'search',
    icon: const MetroIcon(MetroIconKind.search),
    builder: (context) => _Search(
      tasks: [..._tasks, _settingsTask],
      open: (task) => _host.currentState!.open(task),
    ),
  );
  final _active = [true, false, false, true];
  static const _labels = ['Wi-Fi', 'Bluetooth', 'flight mode', 'rotation lock'];
  static const _icons = [
    MetroIconKind.wifi,
    MetroIconKind.bluetooth,
    MetroIconKind.flight,
    MetroIconKind.rotationLock,
  ];
  static const _days = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  static const _events = [
    (
      'Messaging',
      MetroIconKind.message,
      'Ada Lovelace',
      'Are you on your way?',
      0,
      2,
    ),
    (
      'Messaging',
      MetroIconKind.message,
      'Grace Hopper',
      'See you at eight.',
      0,
      6,
    ),
    ('Phone', MetroIconKind.phone, 'Missed call', 'Alan Kay', 4, 14),
    (
      'Mail',
      MetroIconKind.mail,
      'Grace Hopper',
      'Photos from the weekend',
      3,
      31,
    ),
    (
      'Calendar',
      MetroIconKind.calendar,
      'Design review',
      '11:00  Meeting room',
      7,
      45,
    ),
  ];
  final _hidden = <int>{};
  final _inbox = _Inbox();
  void _readMessages(String name) {
    setState(() {
      for (final (i, event) in _events.indexed) {
        if (event.$1 == 'Messaging' && event.$3 == name) _hidden.add(i);
      }
    });
  }

  DateTime _now = DateTime.now();
  late DateTime _base;
  late Timer _timer;
  bool _locked = true, _shade = false;
  String get _time => '${_now.hour}:${_now.minute.toString().padLeft(2, '0')}';
  @override
  void initState() {
    super.initState();
    _base = _now;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final next = DateTime.now();
      if (next.minute != _now.minute) setState(() => _now = next);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _inbox.dispose();
    super.dispose();
  }

  void _change(int index, bool value) => setState(() {
    _active[index] = value;
    if (index == 2 && value) {
      _active[0] = false;
      _active[1] = false;
    }
  });

  Widget _bar({bool full = false}) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: SizedBox(
      height: 27,
      child: Row(
        children: [
          MetroIcon(
            _active[2] ? MetroIconKind.flight : MetroIconKind.signal,
            size: 17,
          ),
          if (_active[0]) const MetroIcon(MetroIconKind.wifi, size: 18),
          if (_active[1]) const MetroIcon(MetroIconKind.bluetooth, size: 16),
          if (_active[3]) const MetroIcon(MetroIconKind.rotationLock, size: 14),
          const Spacer(),
          if (full) Text('84%  ', style: MetroTypography.caption.style()),
          const MetroIcon(MetroIconKind.battery, size: 19),
          if (full) Text('   $_time', style: MetroTypography.caption.style()),
        ],
      ),
    ),
  );

  void _open(VoidCallback close, MetroTask task) {
    close();
    setState(() => _locked = false);
    _host.currentState!.open(task);
  }

  Widget _settings(BuildContext context) => ColoredBox(
    color: MetroTheme.of(context).background,
    child: MetroPage(
      actions: [
        MetroCommand(
          icon: const MetroIcon(MetroIconKind.back),
          label: 'back',
          onPressed: () => _host.currentState!.start(),
        ),
      ],
      body: StatefulBuilder(
        builder: (context, refresh) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'SETTINGS',
              style: MetroTypography.appName.style(
                MetroTheme.of(context).foreground,
              ),
            ),
            Text(
              'system',
              style: MetroTypography.pivot.style(
                MetroTheme.of(context).foreground,
              ),
            ),
            MetroListRow(
              title: 'start+theme',
              subtitle: MetroTheme.of(context).accent.name,
              subtitleColor: MetroTheme.of(context).accentText,
              onPressed: () => Navigator.of(
                context,
              ).push(MetroPageRoute<void>(builder: (_) => const _ThemePage())),
            ),
            for (var i = 0; i < 4; i++)
              MetroSwitch(
                label: _labels[i],
                value: _active[i],
                onChanged: (v) {
                  _change(i, v);
                  refresh(() {});
                },
              ),
            const SizedBox(height: 16),
            MetroButton(
              label: 'lock screen',
              onPressed: () {
                _host.currentState!.start();
                setState(() => _locked = true);
              },
            ),
            const SizedBox(height: 12),
            MetroButton(
              label: 'restore notifications',
              onPressed: () {
                setState(() {
                  _hidden.clear();
                  _base = DateTime.now();
                });
                _host.currentState!.start();
              },
            ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final visible = [
      for (var i = 0; i < _events.length; i++)
        if (!_hidden.contains(i)) i,
    ];
    final first = visible.isEmpty ? null : _events[visible.first];
    return MetroPhoneShell(
      locked: _locked,
      onUnlock: () => setState(() => _locked = false),
      onShadeChanged: (v) => setState(() => _shade = v),
      lockScreen: MetroLockScreen(
        wallpaper: const AssetImage('assets/lake.png'),
        time: _time,
        date:
            '${_days[_now.weekday - 1]}\n${_now.day} ${_months[_now.month - 1]}',
        topBar: _bar(),
        detail: SizedBox(
          height: 54,
          child: first == null
              ? null
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(first.$3, style: MetroTypography.section.style()),
                    Text(
                      first.$4,
                      style: MetroTypography.secondary.style(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
        ),
        status: [
          for (final app in visible.map((i) => _events[i].$1).toSet())
            Row(
              children: [
                MetroIcon(_events.firstWhere((e) => e.$1 == app).$2, size: 24),
                Text(
                  ' ${visible.where((i) => _events[i].$1 == app).length}',
                  style: MetroTypography.body.style(),
                ),
              ],
            ),
        ],
      ),
      actionCenter: (close) => MetroActionCenter(
        statusBar: _bar(full: true),
        actions: [
          for (var i = 0; i < 4; i++)
            MetroQuickAction(
              label: _labels[i],
              icon: MetroIcon(_icons[i], size: 30),
              active: _active[i],
              onChanged: (v) => _change(i, v),
            ),
        ],
        notifications: [
          for (final i in visible)
            MetroNotification(
              id: '$i',
              app: _events[i].$1,
              icon: MetroIcon(_events[i].$2, size: 19),
              title: _events[i].$3,
              body: _events[i].$4,
              time: _base.subtract(Duration(minutes: _events[i].$6)),
              onTap: () {
                setState(() => _hidden.add(i));
                _open(
                  close,
                  _tasks.firstWhere(
                    (task) =>
                        task.builder == _homeTiles[_events[i].$5].destination,
                  ),
                );
              },
            ),
        ],
        onDismiss: (n) => setState(() => _hidden.add(int.parse(n.id))),
        onClear: () => setState(() => _hidden.addAll(visible)),
        onSettings: () => _open(close, _settingsTask),
      ),
      child: MetroTaskHost(
        key: _host,
        enabled: !_locked && !_shade,
        apps: _tasks,
        search: _searchTask,
        start: (context) => MetroStartScreen(
          apps: _catalog,
          wallpaper: const AssetImage('assets/lake.png'),
        ),
      ),
    );
  }
}

class _Search extends StatefulWidget {
  const _Search({required this.tasks, required this.open});
  final List<MetroTask> tasks;
  final ValueChanged<MetroTask> open;
  @override
  State<_Search> createState() => _SearchState();
}

class _SearchState extends State<_Search> {
  String _query = '';
  @override
  Widget build(BuildContext context) {
    final results =
        widget.tasks
            .where(
              (t) => t.name.toLowerCase().contains(_query.toLowerCase().trim()),
            )
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 18, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'search',
            style: MetroTypography.pivot.style(
              MetroTheme.of(context).foreground,
            ),
          ),
          const SizedBox(height: 12),
          MetroTextBox(
            placeholder: 'search this phone',
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: 18),
          Text(
            'APPS',
            style: MetroTypography.appName.style(
              MetroTheme.of(context).accentText,
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                if (results.isEmpty)
                  Text(
                    'no results',
                    style: MetroTypography.control.style(
                      MetroTheme.of(context).foreground,
                    ),
                  ),
                for (final task in results)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => widget.open(task),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            color: MetroTheme.of(context).accentColor,
                            alignment: Alignment.center,
                            child: MetroTheme.onFill(
                              context,
                              MetroTheme.of(context).accentColor,
                              task.icon,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            task.name,
                            style: MetroTypography.control.style(
                              MetroTheme.of(context).foreground,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemePage extends StatelessWidget {
  const _ThemePage();

  @override
  Widget build(BuildContext context) {
    final theme = MetroTheme.of(context);
    final gallery = context.findAncestorStateOfType<_MetroGalleryState>()!;
    return MetroScaffold(
      appName: 'settings',
      title: 'start+theme',
      safeArea: false,
      body: ListView(
        children: [
          MetroListPicker<Brightness>(
            label: 'Background',
            value: theme.brightness,
            options: const [
              MetroListPickerOption(value: Brightness.dark, label: 'dark'),
              MetroListPickerOption(value: Brightness.light, label: 'light'),
            ],
            onChanged: (value) =>
                gallery.change(theme.copyWith(brightness: value)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 5),
            child: Text(
              'Accent color',
              style: MetroTypography.secondary.style(theme.foreground),
            ),
          ),
          Semantics(
            button: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                final picked = await Navigator.of(context).push(
                  MetroPageRoute<MetroAccent>(
                    builder: (context) => MetroScaffold(
                      safeArea: false,
                      appName: 'settings',
                      title: 'accent color',
                      body: MetroAccentPicker(
                        value: theme.accent,
                        onChanged: (value) => Navigator.of(context).pop(value),
                      ),
                    ),
                  ),
                );
                if (context.mounted && picked != null) {
                  gallery.change(theme.copyWith(accent: picked));
                }
              },
              child: Container(
                height: 54,
                margin: const EdgeInsets.symmetric(horizontal: 12),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  border: Border.all(color: theme.foreground, width: 2),
                ),
                child: Row(
                  children: [
                    SizedBox.square(
                      dimension: 36,
                      child: ColoredBox(color: theme.accentColor),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      theme.accent.name,
                      style: MetroTypography.control.style(theme.foreground),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          const MetroSectionHeader('preview'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                for (final icon in [
                  MetroIconKind.phone,
                  MetroIconKind.message,
                  MetroIconKind.mail,
                ]) ...[
                  if (icon != MetroIconKind.phone) const SizedBox(width: 6),
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: ColoredBox(
                        color: theme.accentColor,
                        child: Center(
                          child: MetroIcon(
                            icon,
                            size: 46,
                            color: theme.onAccent,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const MetroMessageBubble(
            text: 'See you at eight.',
            time: '18:42',
            outgoing: false,
          ),
          const MetroMessageBubble(
            text: 'I’ll be there.',
            time: '18:43',
            outgoing: true,
          ),
          const SizedBox(height: 14),
          MetroSwitch(
            label: 'Start background photo',
            value: theme.showStartWallpaper,
            onChanged: (value) =>
                gallery.change(theme.copyWith(showStartWallpaper: value)),
          ),
          MetroButton(
            label: 'restore defaults',
            onPressed: () => gallery.change(const MetroThemeData.dark()),
          ),
        ],
      ),
    );
  }
}
