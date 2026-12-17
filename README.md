# metro_mobile

Phone-first Flutter widgets in the spirit of Windows Phone 8.1. Type is large and extra-light, surfaces are flat, and the accent is cobalt.

The kit is for a handset. Import `package:metro_mobile/metro_mobile.dart`. Host it with `WidgetsApp`.

<p>
  <img src="screenshots/people.png" width="220" alt="People pivot with two-line rows and an application bar">
  <img src="screenshots/form.png" width="220" alt="Form pivot with switch, check, radios, slider, progress, and a text box">
  <img src="screenshots/dialog.png" width="220" alt="Sharp saved dialog over the form">
</p>

The red DEBUG ribbon in those shots is Flutter's debug build of the example gallery.

## Install

The package is distributed from Git. It is not published on pub.dev.

```yaml
dependencies:
  metro_mobile:
    git:
      url: https://github.com/Daredaevil/metro_mobile.git
      ref: v0.1.0
```

Flutter 3.50 or newer, and Dart 3.14.3 or newer.

Source Sans 3 ExtraLight and Light ship with the package. The font is under the [SIL Open Font License](fonts/OFL.txt). The code is [MIT](LICENSE).

## Use

```dart
import 'package:flutter/widgets.dart';
import 'package:metro_mobile/metro_mobile.dart';

class PeoplePage extends StatelessWidget {
  const PeoplePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MetroPage(
      body: MetroPivot(
        items: [
          MetroPivotItem(
            title: 'people',
            child: ListView(
              children: const [
                MetroSectionHeader('online'),
                MetroListRow(
                  title: 'Ada Lovelace',
                  subtitle: 'mathematician',
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        MetroCommand(
          icon: MetroIcon(MetroIconKind.add),
          label: 'new',
        ),
      ],
      menu: [
        MetroMenuItem('settings'),
      ],
    );
  }
}
```

`MetroPivot` lowercases its titles. The active word is white. The next word runs off the right edge. A drag follows the finger, then the page settles with a decelerating glide. The header moves only the width of the title, while the page moves a full screen.

## Controls

| Widget | What it draws |
| --- | --- |
| `MetroPivot` | Extra-light lowercase sections. The next title is cut off at the right edge. |
| `MetroListRow` | Large extra-light title, smaller gray line, no divider. |
| `MetroSectionHeader` | Small lowercase gray label, letterspaced, on the row margin. |
| `MetroPage` | Page with a bottom bar. Flat icons on the left, ellipsis menu on the right. |
| `MetroIcon` | Add, search, and pin, drawn with strokes. |
| `MetroSwitch` | Label on the left, square thumb in a straight track. The track turns cobalt when on. |
| `MetroCheck` | Square outline, cobalt check when on. |
| `MetroRadio` | Circle outline, cobalt disc when selected. |
| `MetroSlider` | Square thumb. Cobalt fills from the left up to the thumb. |
| `MetroProgress` | Flat cobalt bar, square ends, filling from the left. |
| `MetroTextBox` | Flat rectangle. The border turns cobalt while the field is focused. |
| `MetroButton` | The word alone. Primary words are cobalt. |
| `showMetroDialog` | Sharp rectangle. It closes when an action is chosen. |

`metroAccent` is cobalt, `#0050EF`.

## Example

The gallery in [`example/`](example/) is an Android and iOS app that shows every control.

```powershell
cd example
flutter pub get
flutter run
```

## Develop

```powershell
flutter pub get
flutter analyze
flutter test
```

Public widgets are exported from `lib/metro_mobile.dart`. Files under `lib/src` can change without notice.

See [CONTRIBUTING.md](CONTRIBUTING.md) for the look the kit keeps, and [CHANGELOG.md](CHANGELOG.md) for releases.
