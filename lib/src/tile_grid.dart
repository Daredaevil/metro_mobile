import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'navigation.dart';
import 'tile.dart';

/// Packs [MetroTile]s the way a Lumia start screen does.
///
/// The default grid is four small columns. A medium tile takes two by two. A wide
/// tile takes the full width and the height of a medium tile. The gap is 12.
class MetroTileGrid extends StatefulWidget {
  /// Grid of [tiles], inset by [padding].
  const MetroTileGrid({
    super.key,
    required this.tiles,
    this.gap = 12,
    this.columns = 4,
    this.live = true,
    this.onChanged,
    this.onGroup,
    this.expandedKey,
    this.expansion,
    this.removeLabel = 'unpin',
    this.removeOnDragOutside = false,
    this.onEditingChanged,
    this.onExpansionEnd,
    this.onReflowEnd,
    this.padding = const EdgeInsets.fromLTRB(12, 12, 12, 12),
  }) : assert(columns == 4 || columns == 6);

  /// Four small columns by default, or six for the denser Start layout.
  final int columns;

  /// Turn off automatic face changes without disabling editing or launches.
  final bool live;

  /// Tiles in reading order.
  final List<MetroTile> tiles;

  /// Enables hold-to-edit. Supply unique, stable keys and rebuild with the
  /// returned list after a move, resize or unpin.
  final ValueChanged<List<MetroTile>>? onChanged;

  /// Called after holding a dragged tile over the center of another tile.
  final void Function(MetroTile source, MetroTile target)? onGroup;

  /// Key of the tile whose row opens to show [expansion].
  final Key? expandedKey;

  /// Inline content inserted below the selected row.
  final Widget? expansion;

  /// Accessible name of the upper edit handle.
  final String removeLabel;

  /// For nested grids, dragging past the outer edge invokes the same list
  /// change as the upper handle. Off by default for ordinary Start tiles.
  final bool removeOnDragOutside;

  /// Reports transitions into or out of edit mode.
  final ValueChanged<bool>? onEditingChanged;

  /// Called after the inline panel finishes changing height.
  final VoidCallback? onExpansionEnd;

  /// Called for each tile that finishes sliding into a new position.
  final VoidCallback? onReflowEnd;

  /// Space between tiles.
  final double gap;

  /// Space around the grid.
  final EdgeInsets padding;

  @override
  State<MetroTileGrid> createState() => _MetroTileGridState();
}

class _MetroTileGridState extends State<MetroTileGrid> {
  Animation<double>? _route;
  int? _selected;

  void _launch(int index, WidgetBuilder builder) {
    if (_route != null) return;
    final flight = TaskLaunchTarget.of(context)
        ?.launch(widget.tiles[index].key, true);
    if (flight != null) {
      if (flight.isDismissed) return;
      setState(() {
        _route = flight;
        _selected = index;
      });
      flight.addStatusListener(_finishFlight);
      return;
    }
    final route = MetroPageRoute<void>(builder: builder, fromTile: true);
    Navigator.of(context).push(route);
    setState(() {
      _route = route.animation;
      _selected = index;
    });
    // Navigator.push completes at pop, before the return animation finishes.
    route.completed.whenComplete(() {
      if (!mounted) return;
      setState(() {
        _route = null;
        _selected = null;
      });
    });
  }

  void _finishFlight(AnimationStatus status) {
    if (!mounted || status != AnimationStatus.dismissed) return;
    _route?.removeStatusListener(_finishFlight);
    setState(() {
      _route = null;
      _selected = null;
    });
  }

  Widget _flight(int index, double left, double width) {
    final tile = TileLaunchTarget(
      launch: (builder) => _launch(index, builder),
      child: widget.tiles[index],
    );
    final animation = _route;
    final selected = index == _selected;
    // Spread delays across a bounded interval even for a long Start screen.
    final order = index > (_selected ?? index) ? index - 1 : index;
    final stagger = math.min(
      1 / 20,
      0.23 / math.max(1, widget.tiles.length - 2),
    );
    final delay = selected ? 0.31 : order * stagger;
    return AnimatedBuilder(
      animation: animation ?? kAlwaysDismissedAnimation,
      child: tile,
      builder: (context, child) {
        final t =
            animation == null ||
                MediaQuery.maybeDisableAnimationsOf(context) == true
            ? 0.0
            : animation.value;
        final turn = Interval(
          delay,
          delay + 0.25,
          curve: Curves.easeInQuad,
        ).transform(t);
        // All tiles hinge on the same off-screen vertical axis.
        final hinge = left + width * 0.12;
        final matrix = Matrix4.identity();
        if (turn > 0) {
          final center = width / 2 - left;
          matrix
            ..translateByDouble(center, 0, 0, 1)
            ..multiply(Matrix4.identity()..setEntry(3, 2, -0.28 / width))
            ..translateByDouble(-center - hinge, 0, 0, 1)
            ..rotateY(-turn * math.pi / 2)
            ..translateByDouble(hinge, 0, 0, 1);
        }
        return Opacity(
          opacity: 1 - const Interval(0.62, 1).transform(turn),
          child: Transform(
            alignment: Alignment.centerLeft,
            transform: matrix,
            child: child,
          ),
        );
      },
    );
  }

  Key? _editing;
  Offset? _origin;
  Offset _delta = Offset.zero;
  int? _target;
  Timer? _hover;
  int? _candidate;
  bool _group = false;
  bool _outside = false;

  @override
  void dispose() {
    _hover?.cancel();
    _route?.removeStatusListener(_finishFlight);
    super.dispose();
  }

  void _clearDrag() {
    _hover?.cancel();
    _candidate = null;
    _group = false;
    _outside = false;
    _origin = null;
    _target = null;
    _delta = Offset.zero;
  }

  void _done() {
    widget.onEditingChanged?.call(false);
    setState(() {
      _editing = null;
      _clearDrag();
    });
  }

  @override
  void didUpdateWidget(MetroTileGrid oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onChanged == null ||
        !widget.tiles.any((t) => t.key == _editing)) {
      _editing = null;
      _clearDrag();
    }
  }

  void _begin(int i, Offset point) {
    if (_route != null) return;
    if (_editing == null) widget.onEditingChanged?.call(true);
    setState(() {
      _clearDrag();
      _editing = widget.tiles[i].key;
      _origin = point;
    });
  }

  void _move(Offset point, List<Rect> rects) {
    if (_origin == null) return;
    final local = (context.findRenderObject()! as RenderBox).globalToLocal(
      point,
    );
    setState(() {
      _delta = point - _origin!;
      _outside =
          widget.removeOnDragOutside &&
          !(Offset.zero & context.size!).inflate(12).contains(local);
      _target = null;
      for (var i = 0; i < rects.length; i++) {
        if (rects[i].inflate(widget.gap / 2).contains(local)) {
          _target = i;
          break;
        }
      }
      final to = _target;
      final candidate =
          widget.onGroup != null &&
              to != null &&
              widget.tiles[to].key != _editing &&
              rects[to].deflate(rects[to].shortestSide * .16).contains(local)
          ? to
          : null;
      if (candidate != _candidate) {
        _hover?.cancel();
        _group = false;
        _candidate = candidate;
        if (candidate != null) {
          _hover = Timer(
            const Duration(milliseconds: 420),
            () => setState(() => _group = true),
          );
        }
      }
    });
  }

  void _drop() {
    final from = widget.tiles.indexWhere((t) => t.key == _editing);
    final to = _target;
    if (_outside && from >= 0) {
      _done();
      widget.onChanged!(widget.tiles.toList()..removeAt(from));
      return;
    }
    final group = _group;
    setState(_clearDrag);
    if (from < 0 || to == null || from == to || to >= widget.tiles.length) {
      return;
    }
    if (group && widget.onGroup != null) {
      _done();
      widget.onGroup!(widget.tiles[from], widget.tiles[to]);
      return;
    }
    final updated = widget.tiles.toList();
    updated.insert(to, updated.removeAt(from));
    widget.onChanged?.call(updated);
  }

  @override
  Widget build(BuildContext context) {
    final tiles = widget.tiles;
    final editable = widget.onChanged != null;
    assert(
      !editable ||
          (tiles.every((t) => t.key != null) &&
              tiles.map((t) => t.key).toSet().length == tiles.length),
      'Editable tiles require unique keys',
    );
    final editing = _editing != null;
    final active = editing
        ? tiles.indexWhere((t) => t.key == _editing)
        : _selected;
    final gap = widget.gap;
    final padding = widget.padding;
    final duration = MediaQuery.maybeDisableAnimationsOf(context) == true
        ? Duration.zero
        : const Duration(milliseconds: 240);
    return TileActivity(
      enabled: widget.live,
      child: PopScope(
        canPop: !editing,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && editing) _done();
        },
        child: LayoutBuilder(
          builder: (context, constraints) {
            final unit = math.max(
              1.0,
              (constraints.maxWidth -
                      padding.horizontal -
                      gap * (widget.columns - 1)) /
                  widget.columns,
            );
            final stride = unit + gap;
            List<Rect> layout(List<int> order) {
              final slots = _pack([
                for (final i in order) tiles[i].size,
              ], widget.columns);
              final rects = List.filled(tiles.length, Rect.zero);
              for (final (index, slot) in slots.indexed) {
                rects[order[index]] = Rect.fromLTWH(
                  padding.left + slot.column * stride,
                  padding.top + slot.row * stride,
                  slot.columnSpan * stride - gap,
                  slot.rowSpan * stride - gap,
                );
              }
              return rects;
            }

            final order = List.generate(tiles.length, (i) => i);
            final original = layout(order);
            final target = _target;
            final dragging = editing && _delta.distance > 3;
            final preview =
                !_group &&
                dragging &&
                active != null &&
                target != null &&
                target < tiles.length &&
                target != active;
            if (preview) order.insert(target, order.removeAt(active));
            final rects = preview ? layout(order) : original;
            if (active != null && order.remove(active)) order.add(active);
            final height =
                rects.fold(padding.top, (h, r) => math.max(h, r.bottom)) +
                padding.bottom;
            // A small tile can share a row with the top of a medium tile.
            // Move the split below any tile that straddles it.
            final opened = tiles.indexWhere((t) => t.key == widget.expandedKey);
            var split = height;
            if (opened >= 0 && widget.expansion != null) {
              split = rects[opened].bottom + gap / 2;
              for (final r
                  in rects.toList()..sort((a, b) => a.top.compareTo(b.top))) {
                if (r.top < split && r.bottom > split) {
                  split = r.bottom + gap / 2;
                }
              }
              split = math.min(split, height);
            }
            Widget item(int i) {
              final tile = tiles[i];
              final chosen = editing && i == active;
              final moving = chosen && dragging;
              final r = moving ? original[i].shift(_delta) : rects[i];
              final next = switch (tile.size) {
                MetroTileSize.small => MetroTileSize.wide,
                MetroTileSize.medium => MetroTileSize.small,
                MetroTileSize.wide => MetroTileSize.medium,
              };
              return AnimatedPositioned(
                onEnd: widget.onReflowEnd,
                key: ValueKey<Object>(tile.key ?? i),
                duration: moving ? Duration.zero : duration,
                curve: Curves.easeOutCubic,
                left: r.left - 12,
                top: !moving && r.top >= split ? null : r.top - 12,
                bottom: !moving && r.top >= split
                    ? height - r.bottom - 12
                    : null,
                width: r.width + 24,
                height: r.height + 24,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      left: 12,
                      right: 12,
                      top: 12,
                      bottom: 12,
                      child: Listener(
                        onPointerCancel: (_) => setState(_clearDrag),
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onLongPressStart: editable
                              ? (d) => _begin(i, d.globalPosition)
                              : null,
                          onLongPressMoveUpdate: editable
                              ? (d) => _move(d.globalPosition, original)
                              : null,
                          onLongPressEnd: editable ? (_) => _drop() : null,
                          onLongPressCancel: editable
                              ? () => setState(_clearDrag)
                              : null,
                          onTap: editing
                              ? () {
                                  if (chosen) {
                                    _done();
                                  } else {
                                    setState(() => _editing = tile.key);
                                  }
                                }
                              : null,
                          onPanStart: chosen
                              ? (d) => _begin(i, d.globalPosition)
                              : null,
                          onPanUpdate: chosen
                              ? (d) => _move(d.globalPosition, original)
                              : null,
                          onPanEnd: chosen ? (_) => _drop() : null,
                          onPanCancel: chosen
                              ? () => setState(_clearDrag)
                              : null,
                          child: IgnorePointer(
                            ignoring: editing,
                            child: AnimatedScale(
                              scale: _group && _target == i
                                  ? 1.08
                                  : chosen
                                  ? 1.035
                                  : editing
                                  ? 0.94
                                  : 1,
                              duration: duration,
                              curve: Curves.easeOutCubic,
                              child: AnimatedOpacity(
                                opacity: _group && moving
                                    ? 0.55
                                    : editing &&
                                          !chosen &&
                                          !(_group && _target == i)
                                    ? 0.48
                                    : 1,
                                duration: duration,
                                child: FittedBox(
                                  fit: BoxFit.fill,
                                  child: SizedBox(
                                    width: r.width,
                                    height: r.height,
                                    child: _flight(
                                      i,
                                      r.left,
                                      math.max(1.0, constraints.maxWidth),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (chosen && !moving) ...[
                      _handle(
                        widget.removeLabel,
                        true,
                        const CustomPaint(
                          size: Size.square(24),
                          painter: _EditGlyph(pin: true),
                        ),
                        () {
                          _done();
                          widget.onChanged!(tiles.toList()..removeAt(i));
                        },
                      ),
                      _handle(
                        'resize to ${next.name}',
                        false,
                        Transform.rotate(
                          angle: switch (next) {
                            MetroTileSize.small => math.pi / 4,
                            MetroTileSize.medium => 0,
                            MetroTileSize.wide => -3 * math.pi / 4,
                          },
                          child: const CustomPaint(
                            size: Size.square(24),
                            painter: _EditGlyph(pin: false),
                          ),
                        ),
                        () {
                          widget.onChanged!(
                            tiles.toList()..[i] = tile.withSize(next),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              );
            }

            return TapRegion(
              onTapOutside: editing ? (_) => _done() : null,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: editing ? _done : null,
                child: SizedBox(
                  width: constraints.maxWidth,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (final i in order) item(i),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(height: split),
                          AnimatedSize(
                            onEnd: widget.onExpansionEnd,
                            duration: duration,
                            curve: Curves.easeOutCubic,
                            alignment: Alignment.topCenter,
                            child: opened >= 0 && widget.expansion != null
                                ? widget.expansion!
                                : const SizedBox(width: double.infinity),
                          ),
                          SizedBox(height: height - split),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _handle(String label, bool top, Widget icon, VoidCallback action) =>
      Positioned(
        right: 0,
        top: top ? 0 : null,
        bottom: top ? null : 0,
        child: Semantics(
          label: label,
          button: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: action,
            child: SizedBox.square(
              dimension: widget.columns == 6 ? 32 : 40,
              child: Center(
                child: Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xff000000),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xffffffff),
                      width: 2,
                    ),
                  ),
                  child: icon,
                ),
              ),
            ),
          ),
        ),
      );
}

class _Slot {
  const _Slot(this.column, this.row, this.columnSpan, this.rowSpan);

  final int column;
  final int row;
  final int columnSpan;
  final int rowSpan;
}

List<_Slot> _pack(List<MetroTileSize> sizes, int columns) {
  final occupied = <List<bool>>[];
  bool free(int column, int row, int columnSpan, int rowSpan) {
    if (column + columnSpan > columns) return false;
    for (var y = row; y < row + rowSpan; y++) {
      while (occupied.length <= y) {
        occupied.add(List<bool>.filled(columns, false));
      }
      for (var x = column; x < column + columnSpan; x++) {
        if (occupied[y][x]) return false;
      }
    }
    return true;
  }

  void take(int column, int row, int columnSpan, int rowSpan) {
    for (var y = row; y < row + rowSpan; y++) {
      for (var x = column; x < column + columnSpan; x++) {
        occupied[y][x] = true;
      }
    }
  }

  final slots = <_Slot>[];
  for (final size in sizes) {
    final columnSpan = switch (size) {
      MetroTileSize.small => 1,
      MetroTileSize.medium => 2,
      MetroTileSize.wide => 4,
    };
    final rowSpan = size == MetroTileSize.small ? 1 : 2;
    var placed = false;
    for (var row = 0; !placed; row++) {
      for (var column = 0; column <= columns - columnSpan; column++) {
        if (!free(column, row, columnSpan, rowSpan)) continue;
        take(column, row, columnSpan, rowSpan);
        slots.add(_Slot(column, row, columnSpan, rowSpan));
        placed = true;
        break;
      }
    }
  }
  return slots;
}

class _EditGlyph extends CustomPainter {
  const _EditGlyph({required this.pin});
  final bool pin;
  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = const Color(0xffffffff)
      ..strokeWidth = 2.3
      ..style = PaintingStyle.stroke;
    canvas.translate(size.width / 2, size.height / 2);
    if (pin) {
      canvas.rotate(math.pi / 4);
      canvas.drawPath(
        Path()
          ..moveTo(-5, -8)
          ..lineTo(5, -8)
          ..lineTo(3, -6)
          ..lineTo(3, -2)
          ..lineTo(6, 1)
          ..lineTo(-6, 1)
          ..lineTo(-3, -2)
          ..lineTo(-3, -6)
          ..close(),
        ink..style = PaintingStyle.fill,
      );
      canvas.drawLine(const Offset(0, 0), const Offset(0, 9), ink);
      canvas.rotate(-math.pi / 4);
      canvas.drawLine(
        const Offset(-8, -8),
        const Offset(8, 8),
        ink
          ..color = const Color(0xff000000)
          ..strokeWidth = 4,
      );
      canvas.drawLine(
        const Offset(-8, -8),
        const Offset(8, 8),
        ink
          ..color = const Color(0xffffffff)
          ..strokeWidth = 2,
      );
    } else {
      canvas.drawLine(const Offset(-8, 0), const Offset(9, 0), ink);
      canvas.drawPath(
        Path()
          ..moveTo(-1, -7)
          ..lineTo(-8, 0)
          ..lineTo(-1, 7),
        ink,
      );
    }
  }

  @override
  bool shouldRepaint(_EditGlyph oldDelegate) => oldDelegate.pin != pin;
}
