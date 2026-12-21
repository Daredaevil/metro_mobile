# metro_mobile

Phone-first Flutter widgets in the spirit of Windows Phone 8.1. Light headings sit above regular-weight text on flat surfaces with a choice of 20 accents.

## Themes

[Watch the theme change in the gallery](screenshots/theme.mp4). Pull down the Action Center and choose **ALL SETTINGS → start+theme**. Tap the color swatch to open the full palette. Background and accent change independently. Turn off **Start background photo** to show solid accent tiles. The demo saves all three choices locally across restarts. **restore defaults** returns to dark, cobalt and the lake photo.

<p>
  <img src="screenshots/theme-dark.png" width="220" alt="Dark background and cobalt tile preview">
  <img src="screenshots/accents.png" width="220" alt="Twenty accent colors with a check on cobalt">
  <img src="screenshots/theme-light.png" width="220" alt="Light background with magenta tiles and conversation bubbles">
</p>

```dart
import 'package:flutter/widgets.dart';
import 'package:metro_mobile/metro_mobile.dart';

void main() => runApp(const MetroApp(
  theme: MetroThemeData.light(accent: MetroAccent.teal),
  home: MetroScaffold(
    appName: 'music',
    title: 'albums',
    body: MetroProgress(value: 0.65),
  ),
));
```

- `MetroApp` defaults to dark with cobalt. Rebuild it with `theme.copyWith(accent: picked)` to update an open route while keeping navigation and form state.
- `MetroTheme.of(context)` reads the nearest theme. Wrap a subtree in `MetroTheme(data: ..., child: ...)` to override it inside an existing app.
- `MetroScaffold` handles page headings, safe areas, keyboard space and an optional command bar through `actions` and `menu`.
- `MetroAccentPicker` takes a `value` and an `onChanged` callback. Use `MetroAccent.values` for a custom picker.
- Use `MetroColors.accent` for a solid tile or `MetroColors.startTile` for a photo window that falls back to the accent when the wallpaper is absent or `showStartWallpaper` is false. Literal colors including `metroAccent` stay fixed. For custom content, use `theme.accentColor` for fills, `theme.onAccent` for the ink above them and `theme.accentText` for readable labels on the page.

## Gallery

<p>
  <img src="screenshots/commands.png" width="220" alt="Home pivot with expanded command labels and menu">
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

<p>
  <img src="screenshots/alert.png" width="220" alt="Short list opened over its field">
  <img src="screenshots/time.png" width="220" alt="Time selector with confirm and cancel commands">
  <img src="screenshots/dialog.png" width="220" alt="Top message panel">
</p>

## Messaging

[Watch the demo open a thread, send a reply and search contacts](screenshots/messaging.mp4).

<p>
  <img src="screenshots/threads.png" width="210" alt="Lumia message threads with unread names">
  <img src="screenshots/conversation.png" width="210" alt="Incoming and outgoing bubbles above a draft">
  <img src="screenshots/new-message.png" width="210" alt="Recipient picker in Messaging">
</p>

Open **messaging** on Start. Tap a thread to read it, or press **+** and choose a contact or enter a number. The composer grows as you type. Sending a reply updates the preview and moves the thread to the top. Opening a thread updates the unread count on Start and removes its matching alert. Drafts survive Back and app switching.

The gallery keeps conversations in memory for the current session. It does not send SMS, access device contacts or connect to a messaging service.

- `MetroThreadRow` takes a name, preview, formatted time and optional draft and unread flags.
- `MetroMessageBubble` uses `outgoing` to position the message and its tail.
- `MetroMessageComposer` takes a host-owned text controller and an `onSend` callback. Whitespace alone cannot be sent. Clear the controller after accepting the message.

See the [Messaging example](example/lib/messaging.dart) for wiring and compact keyboard layouts.

## Phone keys and multitasking

[Watch a launch, Start, Search and the task switcher](screenshots/tasks.mp4).

<p>
  <img src="screenshots/phone-keys.png" width="210" alt="Start with Back, Start and Search keys">
  <img src="screenshots/tasks.png" width="210" alt="Messaging between Start and Search in the app switcher">
  <img src="screenshots/search.png" width="210" alt="Search the gallery app catalog">
</p>

After unlocking, tap **Back** to step through the current app and its launch history. **Start** returns to the tiles while keeping apps in memory. **Search** filters the gallery's local app catalog. Hold **Back** to open the switcher. Swipe sideways to browse, tap to resume, or drag a card down to close it. The upper-right X also closes an app. Start stays available.

Use `MetroNavigationBar` on its own with four callbacks, or use `MetroTaskHost` to keep a Navigator for each running app. Match each `MetroTask.id` to the local key of its Start tile. Provide a search task and a Start builder. See [the gallery wiring](example/lib/phone.dart) for external launches from notifications. Each task owns its route history and keeps its widget state until closed. These tasks run inside Flutter and do not enumerate or control other apps on the device.

## Lock screen and Action Center

[Watch the two pull-down stops, notification dismissal and swipe to unlock](screenshots/lock-action.mp4).

<p>
  <img src="screenshots/lock.png" width="210" alt="Lock screen with local time and message counts">
  <img src="screenshots/quick-actions.png" width="210" alt="Quick actions over the lock screen">
  <img src="screenshots/action-center.png" width="210" alt="Action Center with alerts grouped by app">
</p>

The gallery starts locked. Swipe up to reveal Start. A short upward drag settles back into place. Pull down from the top edge for quick actions, then pull the handle farther for notifications. Swipe up from the handle or use Back to close the panel.

- Tap an alert to open its app. Swipe right on a row to dismiss it. Sweep right with two fingers or use **CLEAR ALL** to empty the list.
- **ALL SETTINGS** lets you change the four quick actions, lock the demo again or restore its sample notifications.
- The gallery uses the local clock and simulated notifications, battery and radio states. It never changes device settings or authenticates a user.

Use `MetroPhoneShell` inside a bounded route. Pass a `MetroLockScreen` as `lockScreen`, provide a `locked` flag and set it to false in `onUnlock`. The `actionCenter` builder receives a close callback. Set `allowWhileLocked: false` to disable the panel while locked. For access across pages, place the task host in the shell as shown in [the example](example/lib/phone.dart).

The host supplies formatted time and date strings, optional detail content and up to five status widgets. `MetroActionCenter` accepts one to five controlled `MetroQuickAction` entries and groups `MetroNotification` entries by app, newest first. Give every alert a unique stable ID and remove it from the list in `onDismiss`.

## Start screen

[Watch Start scroll, open a folder and jump through the app list](screenshots/start-screen.mp4).

<p>
  <img src="screenshots/start.png" width="210" alt="Start tiles sharing a mountain wallpaper">
  <img src="screenshots/start-folder.png" width="210" alt="Everyday folder expanded between tile rows">
  <img src="screenshots/start-apps.png" width="210" alt="Alphabetical list with search and jump headers">
</p>

After unlocking, tap the small four-square tile below Mail to open the original component gallery, or swipe left and choose **metro mobile**.

- **Wallpaper**. Supply an image provider and use transparent or translucent tile backgrounds. A single image lines up across the tiles and scrolls more slowly than the grid. Opaque tiles keep their own fill. Reduced motion keeps the wallpaper stationary.
- **Live folders**. Hold a tile, drag it over another and wait for the target to brighten before releasing. A quicker drop reorders. Tap a folder to expand it inline. Hold its name band to rename it. Resize and rearrange its contents like other tiles. Drag an item beyond the folder or use its upper handle to return it to Start.
- **All apps**. Swipe left or tap the arrow at the bottom. Tap a letter for the alphabet grid, or use search. Hold an unpinned app and select **pin to start**. Swipe right or use Back to return.

```dart
MetroStartScreen(
  wallpaper: const AssetImage('assets/lake.png'),
  apps: [
    MetroStartApp(
      name: 'mail',
      icon: const MetroIcon(MetroIconKind.mail),
      tile: MetroTile(
        key: const ValueKey('mail'),
        size: MetroTileSize.medium,
        background: const Color(0x33000000),
        title: 'mail',
        icon: const MetroIcon(MetroIconKind.mail),
        destination: buildInbox,
      ),
    ),
  ],
)
```

Register the wallpaper in your app assets. The gallery bundles a generated landscape. Give each app a unique local tile key. Set `folder` to the same name to group apps initially, or `pinned: false` to put an app only in the list. The catalog seeds a session-local layout. Use a new screen key to reset it. The list uses English a-z headings, grouping other initials under #.

## Live tiles and Start editing

[Watch the gallery flip, rearrange and resize tiles](screenshots/live-tiles.mp4).

<p>
  <img src="screenshots/home.png" width="220" alt="Start with messages, People, photos, calendar and weather">
  <img src="screenshots/start-edit.png" width="220" alt="People with unpin and resize handles">
  <img src="screenshots/start-wide.png" width="220" alt="Wide People tile with six columns">
</p>

Hold a tile and drag over another to preview the new order. Release to commit. The lower arrow cycles sizes and the upper pin removes the tile. Tap the selection, tap empty space or use Back to finish. Gallery edits last for the session. Choose **reset start** in the overflow menu to restore the original layout.

Give editable tiles stable keys. Store the updated list in the parent and pass it back on rebuild. Omit `onChanged` for a fixed grid. Tiles pack in reading order, filling available gaps. Set `columns: 6` for three medium tiles across.

```dart
// Inside a State class
List<MetroTile> tiles = const [
  MetroTile(
    key: ValueKey('mail'),
    size: MetroTileSize.medium,
    title: 'mail',
    count: '8',
    icon: MetroIcon(MetroIconKind.mail),
    background: metroAccent,
  ),
];

Widget start() => MetroTileGrid(
  tiles: tiles,
  onChanged: (updated) => setState(() => tiles = updated),
);
```

Use `MetroTileFace.content` for full-bleed artwork. Flip tiles turn around a horizontal axis and cycle tiles slide upward. Small tiles keep their first face static. For People, set `MetroTile.content` to `MetroPeopleMosaic(portraits: photos)` and supply unkeyed widgets that fill a square. The wall turns one square at a time in a 3 by 3 or 6 by 3 arrangement. The gallery uses generated fictional portraits and sample data. No contacts or network access is required.

Set `MetroTileGrid.live` to false to pause ambient changes while retaining editing and launch motion. System reduced motion also stops automatic turns.

## Tile launches and navigation

[Watch Messages and People open and return to Start](screenshots/tile-launch.mp4).

Give a tile a `destination` to open a page. The grid swings the other tiles away first, then the selected tile. System Back and `Navigator.pop` reverse the movement. The example gallery demonstrates all nine destinations.

```dart
MetroTileGrid(
  tiles: [
    MetroTile(
      size: MetroTileSize.wide,
      title: 'messages',
      background: metroAccent,
      destination: (context) => const MetroPage(
        body: SafeArea(child: MetroListRow(title: 'inbox')),
      ),
    ),
  ],
)
```

Use `onPressed` for a custom action. Choose one of `destination` and `onPressed` per tile. Standalone tiles and `Navigator.of(context).push(MetroPageRoute<void>(builder: buildPage))` use the page turn alone. System reduced motion skips the rotation.

To carry a contact name into a detail view, give `MetroListRow.titleTag` and the destination `Hero` the same unique tag. `MetroApp` registers a `HeroController` automatically. With a plain `WidgetsApp`, register one in `navigatorObservers`. See the gallery’s People pivot for an example.

## Typography

Set `MetroPivot(appName: 'people', items: items)` to keep an uppercase app name above the moving titles. Omit `appName` for a compact header.

Use `Text('inbox', style: MetroTypography.title.style())` in a custom widget. Pass a color to `style` to override white. Sizes are logical pixels before system text scaling.

| Role | Size | Weight |
| --- | --- | --- |
| Pivot / hub / page | 56 / 42 / 36 | Light |
| List or dialog title | 28 | Light |
| Control / body / secondary / caption | 20 / 18 / 16 / 14 | Regular |
| Section / app name | 16 / 15 | Semibold |
| Tile count / wide tile count | 36 / 48 | Light |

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

The default typeface is [Microsoft Selawik](https://github.com/microsoft/Selawik), an open-source alternative to Segoe UI. The package includes [Selawik](fonts/Selawik-LICENSE.txt) and [Source Sans 3](fonts/OFL.txt) under the SIL Open Font License. The code is [MIT](LICENSE).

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
| `MetroListRow` | Large light title, smaller gray line, no divider. A square check appears on the right during selection. |
| `MetroSectionHeader` | Small semibold lowercase label aligned with the row margin. |
| `MetroPage` | Page with a bottom bar. Centred circular commands. The ellipsis reveals labels and menu items. |
| `MetroIcon` | Flat strokes: add, search, pin, back, mail, photo, and the rest of the phone set. |
| `MetroTile` | Iconic, flip, or cycle. Tappable tiles tilt towards the press unless reduced motion is enabled. |
| `MetroTileGrid` | Four or six small columns with optional rearranging, resizing and unpinning. |
| `MetroPeopleMosaic` | Animated portrait squares for medium and wide tiles. |
| `MetroHub` | Sideways sections. The next title peeks in. |
| `MetroProgressRing` | Six dots chasing, for a wait with no known end. |
| `MetroListPicker` | Up to five choices expand at the field. Longer lists open on a separate page. |
| `MetroDatePicker` | Looping day and month columns, bounded years, and confirm and cancel commands. |
| `MetroTimePicker` | Looping hour and minute columns with an AM/PM selector. |
| `MetroSwitch` | Tap the row or drag the thumb. Customize the state text with `onLabel` and `offLabel`. |
| `MetroCheck` | Leading square with a check mark and an accented press state. |
| `MetroRadio` | Circle outline, accent disc when selected. |
| `MetroSlider` | Square thumb. Cobalt fills from the left up to the thumb. |
| `MetroProgress` | Flat accent bar, square ends, filling from the left. |
| `MetroTextBox` | Flat rectangle. The border uses the accent while the field is focused. |
| `MetroButton` | The word alone. Primary words use the accent. |
| `MetroButtonBar` | Several words in one row, split by a hairline. |
| `MetroCommandButton` | A full-width title, an optional gray line, and an optional mark. |
| `MetroExpand` | A section that opens downward. The plus becomes a bar. |
| `MetroTabs` | A compact row of words. An accent rule sits under the active word. |
| `MetroTitleBar` | A page name on the left and flat icons on the right. |
| `MetroSkeleton` | A sharp gray block that breathes. |
| `showMetroDialog` | Top message panel with outlined actions. Back dismisses without returning a choice. |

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
