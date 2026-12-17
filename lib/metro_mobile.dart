/// Phone-first Metro kit in the spirit of Windows Phone 8.1.
///
/// Apps import this file only. Widgets under `src` are not part of the
/// public API. Host the kit with `WidgetsApp`.
library;

export 'src/app_bar.dart' show MetroCommand, MetroMenuItem, MetroPage;
export 'src/button.dart' show MetroButton;
export 'src/check.dart' show MetroCheck;
export 'src/dialog.dart' show MetroDialogAction, showMetroDialog;
export 'src/colors.dart' show metroAccent;
export 'src/icons.dart' show MetroIcon, MetroIconKind;
export 'src/list_row.dart' show MetroListRow;
export 'src/pivot.dart' show MetroPivot, MetroPivotItem;
export 'src/progress.dart' show MetroProgress;
export 'src/radio.dart' show MetroRadio;
export 'src/slider.dart' show MetroSlider;
export 'src/section_header.dart' show MetroSectionHeader;
export 'src/switch.dart' show MetroSwitch;
export 'src/text_box.dart' show MetroTextBox;
