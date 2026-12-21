# metro_mobile example

Gallery for the phone kit. It is an Android and iOS app on `MetroApp`. Pull down from the top, open **ALL SETTINGS → start+theme** and choose your background, accent and Start photo setting. The gallery saves these choices locally using `shared_preferences`. The library itself has no storage dependency.

```powershell
flutter pub get
flutter run
```

The pivots are home, parts, people, form, recent, and photos. Parts holds the marks, the breathing blocks, the tabs, the expanding sections, and the button row. Home is a tile grid. The ellipsis menu opens a hub and turns on selection. The form page holds the switch, check, radios, slider, progress bar, progress ring, text box, list picker, date and time drums, and the save dialog.

## Windows build troubleshooting

If Gradle reports that it could not close the Kotlin incremental caches for `shared_preferences_android`, retry in a fresh PowerShell session with incremental Kotlin compilation disabled for that session.

```powershell
$env:GRADLE_OPTS = '-Dorg.gradle.project.kotlin.incremental=false'
flutter build apk --release
```
