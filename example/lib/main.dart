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

  @override
  Widget build(BuildContext context) {
    return MetroPage(
      actions: const [
        MetroCommand(icon: MetroIcon(MetroIconKind.add), label: 'new'),
        MetroCommand(icon: MetroIcon(MetroIconKind.search), label: 'search'),
        MetroCommand(icon: MetroIcon(MetroIconKind.pin), label: 'pin'),
      ],
      menu: const [
        MetroMenuItem('select'),
        MetroMenuItem('pin to start'),
        MetroMenuItem('settings'),
      ],
      body: MetroPivot(
        items: [
          MetroPivotItem(title: 'people', child: _peoplePage()),
          MetroPivotItem(title: 'form', child: _formPage()),
          MetroPivotItem(title: 'recent', child: _rows(_recent)),
          MetroPivotItem(title: 'photos', child: _rows(_photos)),
        ],
      ),
    );
  }

  Widget _peoplePage() {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const MetroSectionHeader('online'),
        for (final (title, subtitle) in _online)
          MetroListRow(title: title, subtitle: subtitle),
        const MetroSectionHeader('offline'),
        for (final (title, subtitle) in _offline)
          MetroListRow(title: title, subtitle: subtitle),
      ],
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
        const MetroTextBox(placeholder: 'search people'),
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
