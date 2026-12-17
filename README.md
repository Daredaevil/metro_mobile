# metro_mobile

Phone-first Flutter widgets in the spirit of Windows Phone 8.1. Type is large and extra-light, surfaces are flat, and the accent is cobalt.

The kit is for a handset. Import `package:metro_mobile/metro_mobile.dart`. Host it with `WidgetsApp`.

<p>
  <img src="screenshots/home.png" width="220" alt="Home pivot with iconic, flip, and cycle tiles">
  <img src="screenshots/hub.png" width="220" alt="Hub with the next section peeking in">
  <img src="screenshots/people.png" width="220" alt="People pivot with two-line rows">
</p>
<p>
  <img src="screenshots/select.png" width="220" alt="People rows in selection, one checked">
  <img src="screenshots/form.png" width="220" alt="Form with a progress ring, list picker, and date">
  <img src="screenshots/date.png" width="220" alt="Date drums on day, month, and year">
</p>
<p>
  <img src="screenshots/parts.png" width="220" alt="Parts pivot with original marks, breathing blocks, and an open section">
  <img src="screenshots/buttons.png" width="220" alt="Words tab with a button row and command buttons">
</p>

The red DEBUG ribbon in those shots is Flutter's debug build of the example gallery.

## Install

The package is distributed from Git. It is not published on pub.dev.

```yaml
dependencies:
  metro_mobile:
    git:
      url: https://github.com/Daredaevil/metro_mobile.git
      ref: v0.3.0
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
| `MetroListRow` | Large extra-light title, smaller gray line, no divider. A square check appears on the right during selection. |
| `MetroSectionHeader` | Small lowercase gray label, letterspaced, on the row margin. |
| `MetroPage` | Page with a bottom bar. Flat icons on the left, ellipsis menu on the right. |
| `MetroIcon` | Flat strokes: add, search, pin, back, mail, photo, and the rest of the phone set. |
| `MetroTile` | Small, medium, or wide. Iconic, flip, or cycle. |
| `MetroTileGrid` | Start-screen packing. Four small columns, medium is two by two, wide is full width. |
| `MetroHub` | Sideways sections. The next title peeks in. |
| `MetroProgressRing` | Six dots chasing, for a wait with no known end. |
| `MetroListPicker` | Current choice on the right. A tap opens a full-screen list. |
| `MetroDatePicker` | Drums for day, month, and year. |
| `MetroTimePicker` | Drums for hour, minute, and am or pm. |
| `MetroSwitch` | Label on the left, square thumb in a straight track. The track turns cobalt when on. |
| `MetroCheck` | Square outline, cobalt check when on. |
| `MetroRadio` | Circle outline, cobalt disc when selected. |
| `MetroSlider` | Square thumb. Cobalt fills from the left up to the thumb. |
| `MetroProgress` | Flat cobalt bar, square ends, filling from the left. |
| `MetroTextBox` | Flat rectangle. The border turns cobalt while the field is focused. |
| `MetroButton` | The word alone. Primary words are cobalt. |
| `MetroButtonBar` | Several words in one row, split by a hairline. |
| `MetroCommandButton` | A full-width title, an optional gray line, and an optional mark. |
| `MetroExpand` | A section that opens downward. The plus becomes a bar. |
| `MetroTabs` | A compact row of words. A cobalt rule sits under the active word. |
| `MetroTitleBar` | A page name on the left and flat icons on the right. |
| `MetroSkeleton` | A sharp gray block that breathes. |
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
