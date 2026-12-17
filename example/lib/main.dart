import 'package:flutter/widgets.dart';
import 'package:metro_mobile/metro_mobile.dart';

void main() {
  runApp(const MetroGallery());
}

/// Phone gallery of the kit.
class MetroGallery extends StatelessWidget {
  const MetroGallery({super.key});

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      color: const Color(0xFF000000),
      onGenerateRoute: (RouteSettings settings) {
        return PageRouteBuilder<void>(
          settings: settings,
          pageBuilder:
              (
                BuildContext context,
                Animation<double> animation,
                Animation<double> secondary,
              ) {
                return const ColoredBox(
                  color: Color(0xFF000000),
                  child: SafeArea(child: _PivotGallery()),
                );
              },
        );
      },
    );
  }
}

class _PivotGallery extends StatefulWidget {
  const _PivotGallery();

  @override
  State<_PivotGallery> createState() => _PivotGalleryState();
}

class _PivotGalleryState extends State<_PivotGallery> {
  bool _liveTile = true;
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
        const MetroMenuItem('pin to start'),
        const MetroMenuItem('settings'),
      ],
      body: MetroPivot(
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
      children: const [MetroTileGrid(tiles: _homeTiles)],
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
      PageRouteBuilder<void>(
        pageBuilder:
            (
              BuildContext context,
              Animation<double> animation,
              Animation<double> secondary,
            ) {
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
                    body: MetroHub(
                      sections: [
                        MetroHubSection(
                          title: 'start',
                          child: ListView(
                            children: [MetroTileGrid(tiles: _homeTiles)],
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

const List<MetroTile> _homeTiles = <MetroTile>[
  MetroTile(
    size: MetroTileSize.wide,
    count: '8',
    title: 'messages',
    icon: MetroIcon(MetroIconKind.message),
    background: metroAccent,
  ),
  MetroTile(
    size: MetroTileSize.medium,
    kind: MetroTileKind.flip,
    interval: Duration(seconds: 4),
    faces: [
      MetroTileFace(
        title: 'ada',
        detail: 'writing',
        background: Color(0xFF008A00),
      ),
      MetroTileFace(
        title: 'grace',
        detail: 'compiling',
        background: Color(0xFF008A00),
      ),
    ],
  ),
  MetroTile(
    size: MetroTileSize.medium,
    kind: MetroTileKind.cycle,
    interval: Duration(seconds: 4),
    faces: [
      MetroTileFace(title: 'camera roll', background: Color(0xFF5133AB)),
      MetroTileFace(title: 'screenshots', background: Color(0xFFD24726)),
      MetroTileFace(title: 'albums', background: metroAccent),
    ],
  ),
  MetroTile(
    size: MetroTileSize.small,
    icon: MetroIcon(MetroIconKind.mail),
    background: Color(0xFF00ABA9),
  ),
  MetroTile(
    size: MetroTileSize.small,
    count: '3',
    background: Color(0xFFD24726),
  ),
  MetroTile(
    size: MetroTileSize.small,
    icon: MetroIcon(MetroIconKind.calendar),
    background: Color(0xFF5133AB),
  ),
  MetroTile(
    size: MetroTileSize.small,
    icon: MetroIcon(MetroIconKind.photo),
    background: Color(0xFF008A00),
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
