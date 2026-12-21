import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:metro_mobile/metro_mobile.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'phone.dart';
part 'messaging.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SharedPreferences? settings;
  try {
    settings = await SharedPreferences.getInstance();
  } catch (error) {
    debugPrint('Theme storage unavailable: $error');
  }
  runApp(MetroGallery(settings: settings));
}

const _themeKey = 'startTheme.v1';

MetroThemeData _restoreTheme(SharedPreferences? settings) {
  final saved = settings?.get(_themeKey);
  if (saved is! List || saved.length != 3) {
    return const MetroThemeData.dark();
  }
  return MetroThemeData(
    brightness: saved[0] == 'light' ? Brightness.light : Brightness.dark,
    accent: MetroAccent.values.firstWhere(
      (a) => a.name == saved[1],
      orElse: () => MetroAccent.cobalt,
    ),
    showStartWallpaper: saved[2] != 'solid',
  );
}

/// Phone gallery of the kit.
class MetroGallery extends StatefulWidget {
  const MetroGallery({super.key, this.settings});
  final SharedPreferences? settings;

  @override
  State<MetroGallery> createState() => _MetroGalleryState();
}

class _MetroGalleryState extends State<MetroGallery> {
  late MetroThemeData _theme = _restoreTheme(widget.settings);

  Future<void> change(MetroThemeData value) async {
    setState(() => _theme = value);
    try {
      final saved = await widget.settings?.setStringList(_themeKey, [
        value.brightness.name,
        value.accent.name,
        value.showStartWallpaper ? 'photo' : 'solid',
      ]);
      if (saved == false) debugPrint('Could not save theme');
    } catch (error) {
      debugPrint('Could not save theme: $error');
    }
  }

  @override
  Widget build(BuildContext context) => MetroApp(
    title: 'Metro Mobile',
    theme: _theme,
    home: const SafeArea(child: _Phone()),
  );
}

class _PivotGallery extends StatefulWidget {
  const _PivotGallery();

  @override
  State<_PivotGallery> createState() => _PivotGalleryState();
}

class _PivotGalleryState extends State<_PivotGallery> {
  bool _liveTile = true;
  List<MetroTile> _tiles = _homeTiles;
  bool _favorite = true;
  String _kind = 'photo';
  double _level = 0.62;
  String _alert = 'ring';
  DateTime _day = DateTime(2026, 12, 17);
  DateTime _time = DateTime(2026, 12, 17, 8, 19);
  bool _selecting = false;
  final Set<String> _picked = <String>{};
  final List<(String, String)> _onlinePeople = <(String, String)>[..._online];
  final List<(String, String)> _offlinePeople = <(String, String)>[..._offline];

  @override
  Widget build(BuildContext context) {
    return MetroPage(
      actions: _selecting
          ? [
              MetroCommand(
                icon: const MetroIcon(MetroIconKind.delete),
                label: 'delete',
                onPressed: _deletePicked,
              ),
              MetroCommand(
                icon: const MetroIcon(MetroIconKind.close),
                label: 'cancel',
                onPressed: _stopSelecting,
              ),
            ]
          : const [
              MetroCommand(icon: MetroIcon(MetroIconKind.add), label: 'new'),
              MetroCommand(
                icon: MetroIcon(MetroIconKind.search),
                label: 'search',
              ),
              MetroCommand(icon: MetroIcon(MetroIconKind.pin), label: 'pin'),
            ],
      menu: [
        MetroMenuItem('select', onPressed: _toggleSelect),
        MetroMenuItem('hub', onPressed: _openHub),
        MetroMenuItem(
          'reset start',
          onPressed: () => setState(() => _tiles = _homeTiles),
        ),
        const MetroMenuItem('settings'),
      ],
      body: MetroPivot(
        appName: 'metro mobile',
        items: [
          MetroPivotItem(title: 'home', child: _homePage()),
          MetroPivotItem(title: 'parts', child: _partsPage()),
          MetroPivotItem(title: 'people', child: _peoplePage()),
          MetroPivotItem(title: 'form', child: _formPage()),
          MetroPivotItem(title: 'recent', child: _rows(_recent)),
          MetroPivotItem(title: 'photos', child: _rows(_photos)),
        ],
      ),
    );
  }

  Widget _homePage() {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        MetroTileGrid(
          live: _liveTile,
          tiles: _tiles,
          onChanged: (tiles) => setState(() => _tiles = tiles),
        ),
      ],
    );
  }

  Widget _partsPage() {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        MetroTitleBar(
          title: 'library',
          actions: const [
            MetroCommand(icon: MetroIcon(MetroIconKind.home), label: 'start'),
            MetroCommand(icon: MetroIcon(MetroIconKind.edit), label: 'edit'),
          ],
        ),
        const MetroSectionHeader('marks'),
        const Padding(
          padding: EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Wrap(
            spacing: 18,
            runSpacing: 18,
            children: [
              MetroIcon(MetroIconKind.home),
              MetroIcon(MetroIconKind.edit),
              MetroIcon(MetroIconKind.folder),
              MetroIcon(MetroIconKind.download),
              MetroIcon(MetroIconKind.upload),
              MetroIcon(MetroIconKind.play),
              MetroIcon(MetroIconKind.pause),
              MetroIcon(MetroIconKind.list),
              MetroIcon(MetroIconKind.grid),
              MetroIcon(MetroIconKind.info),
              MetroIcon(MetroIconKind.link),
              MetroIcon(MetroIconKind.eye),
              MetroIcon(MetroIconKind.bookmark),
              MetroIcon(MetroIconKind.document),
              MetroIcon(MetroIconKind.chevron),
              MetroIcon(MetroIconKind.chevronRight),
            ],
          ),
        ),
        const MetroSectionHeader('wait'),
        const Padding(
          padding: EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MetroSkeleton(height: 18, width: 180),
              SizedBox(height: 10),
              MetroSkeleton(height: 12),
              SizedBox(height: 8),
              MetroSkeleton(height: 12, width: 220),
              SizedBox(height: 14),
              MetroSkeleton(height: 72, width: 72),
            ],
          ),
        ),
        MetroTabs(
          tabs: [
            MetroTab(
              label: 'blocks',
              child: Column(
                children: [
                  MetroExpand(
                    title: 'phone book',
                    initiallyExpanded: true,
                    child: const Text('names stay on this phone'),
                  ),
                  const MetroExpand(
                    title: 'saved mail',
                    child: Text('three drafts'),
                  ),
                ],
              ),
            ),
            MetroTab(
              label: 'words',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MetroButtonBar(
                    items: [
                      MetroButtonBarItem(
                        'keep',
                        onPressed: () {},
                        primary: true,
                      ),
                      MetroButtonBarItem('drop', onPressed: () {}),
                    ],
                  ),
                  MetroCommandButton(
                    label: 'new note',
                    subtitle: 'blank page',
                    icon: const MetroIcon(MetroIconKind.document),
                    onPressed: () {},
                  ),
                  MetroCommandButton(
                    label: 'pin tile',
                    subtitle: 'wide, on the start screen',
                    icon: const MetroIcon(MetroIconKind.folder),
                    primary: true,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _peoplePage() {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const MetroSectionHeader('online'),
        for (final (title, subtitle) in _onlinePeople) _person(title, subtitle),
        const MetroSectionHeader('offline'),
        for (final (title, subtitle) in _offlinePeople)
          _person(title, subtitle),
      ],
    );
  }

  Widget _person(String title, String subtitle) {
    return MetroListRow(
      title: title,
      subtitle: subtitle,
      titleTag: title,
      onPressed: () => Navigator.of(context).push(
        MetroPageRoute<void>(
          builder: (context) => MetroPage(
            actions: [
              MetroCommand(
                icon: const MetroIcon(MetroIconKind.back),
                label: 'back',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
            body: SafeArea(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  Text(
                    'PEOPLE',
                    style: MetroTypography.appName.style(
                      MetroTheme.of(context).foreground,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Hero(
                    tag: title,
                    child: Text(
                      title,
                      style: MetroTypography.page.style(
                        MetroTheme.of(context).foreground,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    subtitle,
                    style: MetroTypography.body.style(
                      MetroTheme.of(context).secondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      selected: _selecting ? _picked.contains(title) : null,
      onSelected: (bool on) {
        setState(() {
          if (on) {
            _picked.add(title);
          } else {
            _picked.remove(title);
          }
        });
      },
    );
  }

  Widget _formPage() {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const MetroSectionHeader('phone'),
        MetroSwitch(
          label: 'live tile',
          value: _liveTile,
          onChanged: (bool value) => setState(() => _liveTile = value),
        ),
        MetroCheck(
          label: 'favorite',
          value: _favorite,
          onChanged: (bool value) => setState(() => _favorite = value),
        ),
        const MetroSectionHeader('kind'),
        for (final name in const ['photo', 'map', 'text'])
          MetroRadio<String>(
            label: name,
            value: name,
            groupValue: _kind,
            onChanged: (String value) => setState(() => _kind = value),
          ),
        const MetroSectionHeader('level'),
        MetroSlider(
          value: _level,
          onChanged: (double value) => setState(() => _level = value),
        ),
        MetroProgress(value: _level),
        const Padding(
          padding: EdgeInsets.fromLTRB(12, 16, 12, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: MetroProgressRing(),
          ),
        ),
        const MetroTextBox(placeholder: 'search people'),
        MetroListPicker<String>(
          label: 'alert',
          value: _alert,
          options: const [
            MetroListPickerOption(value: 'ring', label: 'ring'),
            MetroListPickerOption(value: 'vibrate', label: 'vibrate'),
            MetroListPickerOption(value: 'silent', label: 'silent'),
          ],
          onChanged: (String value) => setState(() => _alert = value),
        ),
        MetroDatePicker(
          label: 'date',
          value: _day,
          onChanged: (DateTime value) => setState(() => _day = value),
        ),
        MetroTimePicker(
          label: 'time',
          value: _time,
          onChanged: (DateTime value) => setState(() => _time = value),
        ),
        Row(
          children: [
            MetroButton(
              label: 'clear',
              onPressed: () => setState(() => _level = 0),
            ),
            MetroButton(label: 'save', primary: true, onPressed: _save),
          ],
        ),
      ],
    );
  }

  void _toggleSelect() {
    setState(() {
      _selecting = !_selecting;
      if (!_selecting) _picked.clear();
    });
  }

  void _stopSelecting() {
    setState(() {
      _selecting = false;
      _picked.clear();
    });
  }

  void _deletePicked() {
    setState(() {
      _onlinePeople.removeWhere((row) => _picked.contains(row.$1));
      _offlinePeople.removeWhere((row) => _picked.contains(row.$1));
      _picked.clear();
      _selecting = false;
    });
  }

  void _openHub() {
    Navigator.of(context).push(
      MetroPageRoute<void>(
        builder: (context) {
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
                body: MetroHub(
                  sections: [
                    MetroHubSection(
                      title: 'start',
                      child: ListView(
                        children: [
                          MetroTileGrid(tiles: _tiles, live: _liveTile),
                        ],
                      ),
                    ),
                    MetroHubSection(title: 'people', child: _peoplePage()),
                    MetroHubSection(title: 'photos', child: _rows(_photos)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _save() {
    return showMetroDialog<void>(
      context: context,
      title: 'saved',
      message: 'the form stays on this phone',
      actions: const [MetroDialogAction<void>('ok', primary: true)],
    );
  }
}

Widget _rows(List<(String, String)> rows) {
  return ListView(
    padding: const EdgeInsets.only(top: 4, bottom: 24),
    children: [
      for (final (title, subtitle) in rows)
        MetroListRow(title: title, subtitle: subtitle),
    ],
  );
}

WidgetBuilder _destination(String name, List<(String, String)> rows) {
  return (context) => ColoredBox(
    color: MetroTheme.of(context).background,
    child: SafeArea(
      child: MetroPage(
        actions: [
          MetroCommand(
            icon: const MetroIcon(MetroIconKind.back),
            label: 'back',
            onPressed: () {
              final nav = Navigator.of(context);
              if (nav.canPop()) {
                nav.pop();
              } else {
                context.findAncestorStateOfType<MetroTaskHostState>()?.start();
              }
            },
          ),
        ],
        body: MetroPivot(
          appName: name,
          items: [
            MetroPivotItem(
              title: name == 'messages' ? 'threads' : name,
              child: _rows(rows),
            ),
            MetroPivotItem(title: 'recent', child: _rows(_recent)),
          ],
        ),
      ),
    ),
  );
}

final List<MetroTile> _homeTiles = <MetroTile>[
  MetroTile(
    key: const ValueKey('messages'),
    destination: _messaging,
    size: MetroTileSize.wide,
    kind: MetroTileKind.flip,
    faces: const [
      MetroTileFace(
        title: 'messages',
        count: '8',
        icon: MetroIcon(MetroIconKind.message, size: 38),
        background: MetroColors.accent,
      ),
      MetroTileFace(
        title: 'Ada Lovelace',
        detail: 'Are you on your way?',
        icon: MetroIcon(MetroIconKind.message),
        background: MetroColors.accent,
      ),
    ],
  ),
  MetroTile(
    key: const ValueKey('people'),
    destination: _destination('people', _online),
    size: MetroTileSize.medium,
    background: const Color(0xffda532c),
    icon: const MetroIcon(MetroIconKind.contact),
    content: Semantics(
      label: 'People',
      child: MetroPeopleMosaic(
        portraits: [for (var i = 0; i < 16; i++) _Portrait(i)],
      ),
    ),
  ),
  MetroTile(
    key: const ValueKey('photos'),
    destination: _destination('photos', _photos),
    size: MetroTileSize.medium,
    kind: MetroTileKind.cycle,
    interval: const Duration(milliseconds: 3400),
    faces: const [
      MetroTileFace(
        title: 'camera roll',
        background: Color(0xff5133ab),
        icon: MetroIcon(MetroIconKind.photo),
        content: _Portrait(11),
      ),
      MetroTileFace(
        title: 'albums',
        background: MetroColors.accent,
        icon: MetroIcon(MetroIconKind.photo),
        content: _Portrait(2),
      ),
      MetroTileFace(
        title: 'photos',
        background: MetroColors.accent,
        icon: MetroIcon(MetroIconKind.photo),
        content: _Portrait(4),
      ),
    ],
  ),
  MetroTile(
    key: const ValueKey('mail'),
    destination: _destination('mail', const [
      ('inbox', '8 unread'),
      ('drafts', '3 saved'),
    ]),
    size: MetroTileSize.small,
    title: 'mail',
    count: '8',
    icon: const MetroIcon(MetroIconKind.mail),
    background: const Color(0xFF00ABA9),
  ),
  MetroTile(
    key: const ValueKey('calls'),
    destination: _destination('calls', _recent),
    size: MetroTileSize.small,
    title: 'calls',
    count: '3',
    background: const Color(0xFFD24726),
  ),
  MetroTile(
    key: const ValueKey('clock'),
    destination: _destination('alarms', const [
      ('07:00', 'weekdays'),
      ('08:00', 'weekends'),
    ]),
    size: MetroTileSize.small,
    title: 'alarms',
    icon: const MetroIcon(MetroIconKind.clock),
    background: const Color(0xff5133ab),
  ),
  MetroTile(
    key: const ValueKey('pictures'),
    destination: _destination('pictures', _photos),
    size: MetroTileSize.small,
    title: 'pictures',
    icon: const MetroIcon(MetroIconKind.photo),
    background: const Color(0xFF008A00),
  ),
  MetroTile(
    key: const ValueKey('calendar'),
    destination: _destination('calendar', const [
      ('today', '08:30  coffee'),
      ('tomorrow', '11:00  design review'),
    ]),
    size: MetroTileSize.medium,
    kind: MetroTileKind.flip,
    interval: const Duration(milliseconds: 6800),
    faces: const [
      MetroTileFace(
        title: 'coffee',
        detail: 'today',
        count: '08:30',
        background: Color(0xff5133ab),
      ),
      MetroTileFace(
        title: 'design review',
        detail: 'tomorrow',
        count: '11:00',
        background: Color(0xff5133ab),
      ),
    ],
  ),
  MetroTile(
    key: const ValueKey('weather'),
    destination: _destination('weather', const [
      ('today', '28° · sunny'),
      ('tomorrow', '26° · cloudy'),
    ]),
    size: MetroTileSize.medium,
    kind: MetroTileKind.cycle,
    interval: const Duration(milliseconds: 8100),
    faces: const [
      MetroTileFace(
        title: 'Hyderabad',
        detail: 'sunny',
        count: '28°',
        background: Color(0xff0072c6),
      ),
      MetroTileFace(
        title: 'tomorrow',
        detail: 'cloudy',
        count: '26°',
        background: Color(0xff0072c6),
      ),
    ],
  ),
];

const List<(String, String)> _online = <(String, String)>[
  ('Ada Lovelace', 'mathematician'),
  ('Grace Hopper', 'compiler'),
  ('Linus Torvalds', 'kernel'),
];

const List<(String, String)> _offline = <(String, String)>[
  ('Margaret Hamilton', 'flight software'),
  ('Barbara Liskov', 'programming languages'),
  ('Alan Kay', 'personal computing'),
];

const List<(String, String)> _recent = <(String, String)>[
  ('today', '8:14'),
  ('yesterday', '19:02'),
  ('monday', '11:40'),
  ('sunday', '16:05'),
];

const List<(String, String)> _photos = <(String, String)>[
  ('camera roll', '128'),
  ('screenshots', '14'),
  ('albums', '6'),
];

// One bundled contact sheet keeps all 16 faces in the same image cache entry.
class _Portrait extends StatelessWidget {
  const _Portrait(this.index);
  final int index;
  @override
  Widget build(BuildContext context) => ClipRect(
    child: LayoutBuilder(
      builder: (context, box) {
        final side = box.biggest.longestSide;
        return OverflowBox(
          minWidth: side,
          maxWidth: side,
          minHeight: side,
          maxHeight: side,
          child: FractionallySizedBox(
            widthFactor: 4.08,
            heightFactor: 4.08,
            alignment: Alignment(
              ((index % 4) - 1.5) * 2.04 / 3.08,
              ((index ~/ 4) - 1.5) * 2.04 / 3.08,
            ),
            child: Image.asset(
              'assets/people.png',
              fit: BoxFit.fill,
              excludeFromSemantics: true,
            ),
          ),
        );
      },
    ),
  );
}

const _glass = MetroColors.startTile;

MetroStartApp _app(
  String name,
  MetroIconKind kind,
  MetroTile tile, {
  String? folder,
  bool pinned = true,
  Color color = MetroColors.accent,
}) => MetroStartApp(
  name: name,
  icon: MetroIcon(kind),
  tile: tile,
  folder: folder,
  pinned: pinned,
  color: color,
);

MetroStartApp _shortcut(
  String name,
  MetroIconKind kind,
  WidgetBuilder destination, {
  MetroTileSize size = MetroTileSize.medium,
  String? folder,
  bool pinned = true,
  Color background = _glass,
}) => _app(
  name,
  kind,
  MetroTile(
    key: ValueKey('start-$name'),
    size: size,
    title: name,
    icon: MetroIcon(kind, size: size == MetroTileSize.small ? 32 : 38),
    background: background,
    destination: destination,
  ),
  folder: folder,
  pinned: pinned,
);

final _catalog = <MetroStartApp>[
  _shortcut(
    'theme',
    MetroIconKind.settings,
    (_) => const _ThemePage(),
    pinned: false,
  ),
  _shortcut('phone', MetroIconKind.phone, _homeTiles[4].destination!),
  _app(
    'messaging',
    MetroIconKind.message,
    const MetroTile(
      key: ValueKey('start-messaging'),
      size: MetroTileSize.medium,
      background: _glass,
      title: 'messaging',
      icon: _MessagingIcon(),
      destination: _messaging,
    ),
  ),
  _app(
    'people',
    MetroIconKind.contact,
    _homeTiles[1],
    color: const Color(0xffda532c),
  ),
  _shortcut(
    'mail',
    MetroIconKind.mail,
    _homeTiles[3].destination!,
    size: MetroTileSize.small,
  ),
  _shortcut(
    'camera roll',
    MetroIconKind.camera,
    _homeTiles[2].destination!,
    size: MetroTileSize.small,
  ),
  _shortcut(
    'metro mobile',
    MetroIconKind.grid,
    (_) => const SafeArea(child: _PivotGallery()),
    size: MetroTileSize.small,
  ),
  _shortcut(
    'alarms',
    MetroIconKind.clock,
    _homeTiles[5].destination!,
    size: MetroTileSize.small,
  ),
  _app(
    'calendar',
    MetroIconKind.calendar,
    MetroTile(
      key: const ValueKey('start-calendar'),
      size: MetroTileSize.wide,
      destination: _homeTiles[7].destination!,
      background: _glass,
      content: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('design review', style: MetroTypography.title.style()),
                  Text('11:00', style: MetroTypography.secondary.style()),
                ],
              ),
            ),
            Column(
              children: [
                Text('17', style: MetroTypography.pivot.style()),
                Text('Thursday', style: MetroTypography.secondary.style()),
              ],
            ),
          ],
        ),
      ),
      title: 'calendar',
      icon: const MetroIcon(MetroIconKind.calendar),
    ),
  ),
  _app('photos', MetroIconKind.photo, _homeTiles[2]),
  _app('weather', MetroIconKind.eye, _homeTiles[8], folder: 'everyday'),
  _app('calls', MetroIconKind.phone, _homeTiles[4], folder: 'everyday'),
  _app('pictures', MetroIconKind.photo, _homeTiles[6], folder: 'everyday'),
  _shortcut(
    'favorites',
    MetroIconKind.favorite,
    _destination('favorites', _online),
    folder: 'everyday',
    background: const Color(0xffa20025),
  ),
  _shortcut(
    'contacts',
    MetroIconKind.contact,
    _destination('contacts', _offline),
  ),
  _shortcut('recent', MetroIconKind.list, _destination('recent', _recent)),
  _shortcut(
    'inbox',
    MetroIconKind.mail,
    _destination('inbox', _online),
    pinned: false,
  ),
];
