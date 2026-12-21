import 'package:flutter/widgets.dart';

import 'theme.dart';
import 'fonts.dart';
import 'icons.dart';
import 'navigation.dart';
import 'start_wallpaper.dart';
import 'text_box.dart';
import 'tile.dart';
import 'tile_grid.dart';

part 'app_list.dart';

/// An app in the alphabetical list and its initial Start placement.
class MetroStartApp {
  const MetroStartApp({
    required this.name,
    required this.icon,
    required this.tile,
    this.pinned = true,
    this.folder,
    this.color = MetroColors.accent,
  });
  final String name;
  final Widget icon;

  /// Supply a unique local key and a destination or onPressed callback.
  final MetroTile tile;
  final Color color;
  final bool pinned;

  /// Apps sharing a non-null name start together in a live folder.
  final String? folder;
}

/// A two-page launcher. The initial app catalog seeds a session-local layout.
class MetroStartScreen extends StatefulWidget {
  const MetroStartScreen({
    super.key,
    required this.apps,
    this.wallpaper,
    this.columns = 4,
    this.live = true,
  }) : assert(columns == 4 || columns == 6);
  final List<MetroStartApp> apps;

  /// Visible through transparent or translucent face backgrounds.
  final ImageProvider? wallpaper;
  final int columns;
  final bool live;
  @override
  State<MetroStartScreen> createState() => _StartState();
}

class _Folder {
  _Folder(this.name, this.tiles);
  final key = UniqueKey();
  String name;
  List<MetroTile> tiles;
}

// A change in content height also changes the wallpaper crop at rest.
class _StartScroll extends ScrollController {
  void refresh() => notifyListeners();
}

class _StartState extends State<MetroStartScreen> {
  final _pages = PageController();
  Listenable? _homeRequests;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final requests = TaskLaunchTarget.of(context)?.homeRequests;
    if (requests == _homeRequests) return;
    _homeRequests?.removeListener(_goHome);
    _homeRequests = requests;
    requests?.addListener(_goHome);
  }

  void _goHome() {
    if (_editing || _innerEditing) Navigator.of(context).maybePop();
    if (_open != null) _toggle(_open!);
    if (_apps) {
      _list.currentState?.dismiss();
      _page(0);
    }
  }

  final _scroll = _StartScroll();
  final _viewport = GlobalKey();
  final _list = GlobalKey<_ListState>();
  final _band = GlobalKey();
  final _folders = <Key, _Folder>{};
  final _name = TextEditingController();
  final _focus = FocusNode();
  List<MetroTile> _tiles = [];
  _Folder? _open;
  Key? _lastBand;
  bool _apps = false,
      _editing = false,
      _innerEditing = false,
      _renaming = false;
  bool get _reduced => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  @override
  void initState() {
    super.initState();
    assert(
      widget.apps.every((a) => a.tile.key is LocalKey) &&
          widget.apps.map((a) => a.tile.key).toSet().length ==
              widget.apps.length,
      'Each app needs a unique local tile key',
    );
    final groups = <String, _Folder>{};
    for (final app in widget.apps.where((a) => a.pinned)) {
      final name = app.folder;
      if (name == null) {
        _tiles.add(app.tile);
      } else {
        final folder = groups.putIfAbsent(name, () {
          final f = _Folder(name, []);
          _folders[f.key] = f;
          _tiles.add(_cover(f, MetroTileSize.medium));
          return f;
        });
        folder.tiles.add(app.tile);
      }
    }
  }

  @override
  void dispose() {
    _homeRequests?.removeListener(_goHome);
    _pages.dispose();
    _scroll.dispose();
    _name.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _page(int page) {
    if (_reduced) {
      _pages.jumpToPage(page);
    } else {
      _pages.animateToPage(
        page,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  MetroTile _cover(_Folder f, MetroTileSize size) => MetroTile(
    key: f.key,
    size: size,
    background: MetroColors.startTile,
    title: f.name,
    icon: const MetroIcon(MetroIconKind.folder),
    content: _Preview(tiles: f.tiles),
    onPressed: () => _toggle(f),
  );

  void _refresh(_Folder f) {
    final i = _tiles.indexWhere((t) => t.key == f.key);
    if (i >= 0) _tiles[i] = _cover(f, _tiles[i].size);
  }

  void _toggle(_Folder f) {
    setState(() {
      _renaming = false;
      _innerEditing = false;
      _lastBand = f.key;
      _open = _open == f ? null : f;
    });
    if (_reduced) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
    }
  }

  void _reveal() {
    if (!mounted || _open == null || _apps || !_scroll.hasClients) return;
    final band = _band.currentContext?.findRenderObject();
    if (band == null) return;
    _scroll.position.ensureVisible(
      band,
      alignment: .4,
      duration: _reduced ? Duration.zero : const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _group(MetroTile source, MetroTile target) {
    final incoming = _folders.remove(source.key)?.tiles ?? [source];
    final folder = _folders[target.key] ?? _Folder('name folder', [target]);
    folder.tiles = [...folder.tiles, ...incoming];
    _folders[folder.key] = folder;
    _tiles.remove(source);
    _tiles[_tiles.indexOf(target)] = _cover(
      folder,
      target.size == MetroTileSize.small ? MetroTileSize.medium : target.size,
    );
    _open = null;
    _toggle(folder);
  }

  void _contents(_Folder folder, List<MetroTile> value) {
    setState(() {
      final removed = folder.tiles.where(
        (t) => !value.any((v) => v.key == t.key),
      );
      final i = _tiles.indexWhere((t) => t.key == folder.key);
      _tiles.insertAll(i + 1, removed);
      folder.tiles = value;
      if (value.isEmpty) {
        _tiles.removeAt(i);
        _folders.remove(folder.key);
        _open = null;
        _innerEditing = false;
      } else {
        _refresh(folder);
      }
    });
  }

  void _save() {
    final folder = _open;
    if (folder == null) return;
    setState(() {
      if (_name.text.trim().isNotEmpty) folder.name = _name.text.trim();
      _renaming = false;
      _refresh(folder);
    });
  }

  Widget _expanded(_Folder f) => Container(
    key: _band,
    margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      border: Border.symmetric(
        horizontal: BorderSide(
          color: MetroTheme.of(context).foreground,
          width: 2,
        ),
      ),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 54,
          child: _renaming
              ? Row(
                  children: [
                    Expanded(
                      child: MetroTextBox(
                        controller: _name,
                        focusNode: _focus,
                        placeholder: 'name folder',
                      ),
                    ),
                    _action(context, 'save name', MetroIconKind.accept, _save),
                  ],
                )
              : GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _toggle(f),
                  onLongPress: () {
                    _name.text = f.name;
                    _name.selection = TextSelection(
                      baseOffset: 0,
                      extentOffset: _name.text.length,
                    );
                    setState(() => _renaming = true);
                    _focus.requestFocus();
                  },
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          f.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: MetroTypography.title.style(
                            MetroTheme.of(context).foreground,
                          ),
                        ),
                      ),
                      const RotatedBox(
                        quarterTurns: 1,
                        child: MetroIcon(MetroIconKind.back, size: 22),
                      ),
                    ],
                  ),
                ),
        ),
        MetroTileGrid(
          tiles: f.tiles,
          live: widget.live,
          columns: widget.columns,
          gap: 8,
          padding: const EdgeInsets.only(bottom: 10),
          removeLabel: 'move to Start',
          removeOnDragOutside: true,
          onEditingChanged: (v) => setState(() => _innerEditing = v),
          onChanged: (value) => _contents(f, value),
        ),
      ],
    ),
  );

  bool _pinned(MetroStartApp app) =>
      _tiles.any((t) => t.key == app.tile.key) ||
      _folders.values.any((f) => f.tiles.any((t) => t.key == app.tile.key));

  void _pin(MetroStartApp app) {
    if (!_pinned(app)) setState(() => _tiles.add(app.tile));
    _page(0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final end = _scroll.position.maxScrollExtent;
      if (_reduced) {
        _scroll.jumpTo(end);
      } else {
        _scroll.animateTo(
          end,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  Widget _start(BuildContext context, BoxConstraints box) {
    final body = SingleChildScrollView(
      key: _viewport,
      controller: _scroll,
      child: Column(
        children: [
          MetroTileGrid(
            gap: 8,
            padding: const EdgeInsets.all(10),
            tiles: _tiles,
            columns: widget.columns,
            live: widget.live && !_apps,
            expandedKey: _lastBand,
            onExpansionEnd: _reveal,
            onReflowEnd: _scroll.refresh,
            expansion: _open == null
                ? const SizedBox(width: double.infinity)
                : _expanded(_open!),
            onEditingChanged: (v) => setState(() => _editing = v),
            onGroup: _group,
            onChanged: (tiles) => setState(() {
              _tiles = tiles;
              _folders.removeWhere((key, f) => !tiles.any((t) => t.key == key));
              if (!_folders.containsKey(_open?.key)) _open = null;
            }),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 12, 10, 28),
            child: Align(
              alignment: Alignment.centerRight,
              child: _action(
                context,
                'all apps',
                MetroIconKind.chevronRight,
                () => _page(1),
                circle: true,
              ),
            ),
          ),
        ],
      ),
    );

    return StartWallpaper(
      image: MetroTheme.of(context).showStartWallpaper
          ? widget.wallpaper
          : null,
      viewport: _viewport,
      frame: box.biggest,
      scroll: _scroll,
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: (_) {
          _scroll.refresh();
          return false;
        },
        child: body,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: MetroTheme.of(context).background,
    child: PopScope(
      canPop: !_apps && _open == null,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop || _editing || _innerEditing) return;
        if (_apps) {
          if (_list.currentState?.dismiss() != true) _page(0);
        } else if (_renaming) {
          setState(() => _renaming = false);
        } else if (_open != null) {
          _toggle(_open!);
        }
      },
      child: PageView(
        controller: _pages,
        physics: _editing || _innerEditing || _renaming
            ? const NeverScrollableScrollPhysics()
            : const ClampingScrollPhysics(),
        onPageChanged: (i) => setState(() => _apps = i == 1),
        children: [
          LayoutBuilder(builder: _start),
          _AppList(key: _list, apps: widget.apps, pinned: _pinned, pin: _pin),
        ],
      ),
    ),
  );
}

Widget _action(
  BuildContext context,
  String label,
  MetroIconKind icon,
  VoidCallback tap, {
  bool circle = false,
}) => Semantics(
  container: true,
  label: label,
  button: true,
  child: GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: tap,
    child: SizedBox.square(
      dimension: 48,
      child: Center(
        child: Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: circle
              ? BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: MetroTheme.of(context).foreground,
                    width: 2,
                  ),
                )
              : null,
          child: MetroIcon(icon, size: 23),
        ),
      ),
    ),
  ),
);

class _Preview extends StatelessWidget {
  const _Preview({required this.tiles});
  final List<MetroTile> tiles;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(7, 7, 7, 32),
        child: LayoutBuilder(
          builder: (context, box) {
            final cols = box.maxWidth > box.maxHeight * 1.8 ? 4 : 2;
            return Stack(
              children: [
                for (final (i, t) in tiles.take(cols * 2).indexed)
                  Positioned(
                    left: i % cols * box.maxWidth / cols,
                    top: i ~/ cols * box.maxHeight / 2,
                    width: box.maxWidth / cols - 3,
                    height: box.maxHeight / 2 - 3,
                    child: ColoredBox(
                      color: MetroTheme.of(context).accentColor,
                      child: FittedBox(
                        fit: BoxFit.fill,
                        child: SizedBox(
                          width:
                              150 *
                              (box.maxWidth / cols - 3) /
                              (box.maxHeight / 2 - 3),
                          height: 150,
                          child: t.withSize(MetroTileSize.medium),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    ),
  );
}
