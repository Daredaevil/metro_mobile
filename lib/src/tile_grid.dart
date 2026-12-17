import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'tile.dart';

/// Packs [MetroTile]s the way a Lumia start screen does.
///
/// The grid is four small columns. A medium tile takes two by two. A wide
/// tile takes the full width and the height of a medium tile. The gap is 12.
class MetroTileGrid extends StatelessWidget {
  /// Grid of [tiles], inset by [padding].
  const MetroTileGrid({
    super.key,
    required this.tiles,
    this.gap = 12,
    this.padding = const EdgeInsets.fromLTRB(12, 12, 12, 12),
  });

  /// Tiles in reading order.
  final List<MetroTile> tiles;

  /// Space between tiles.
  final double gap;

  /// Space around the grid.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final inner = math.max(0.0, constraints.maxWidth - padding.horizontal);
        final unit = math.max(1.0, (inner - gap * 3) / 4);
        final slots = _pack(tiles.map((MetroTile tile) => tile.size).toList());
        var rows = 0;
        for (final slot in slots) {
          rows = math.max(rows, slot.row + slot.rowSpan);
        }
        final height =
            padding.vertical + rows * unit + math.max(0, rows - 1) * gap;
        return SizedBox(
          width: constraints.maxWidth,
          height: height,
          child: Stack(
            children: [
              for (var i = 0; i < tiles.length; i++)
                Positioned(
                  left: padding.left + slots[i].column * (unit + gap),
                  top: padding.top + slots[i].row * (unit + gap),
                  width:
                      slots[i].columnSpan * unit +
                      (slots[i].columnSpan - 1) * gap,
                  height:
                      slots[i].rowSpan * unit + (slots[i].rowSpan - 1) * gap,
                  child: tiles[i],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Slot {
  const _Slot(this.column, this.row, this.columnSpan, this.rowSpan);

  final int column;
  final int row;
  final int columnSpan;
  final int rowSpan;
}

List<_Slot> _pack(List<MetroTileSize> sizes) {
  final occupied = <List<bool>>[];
  bool free(int column, int row, int columnSpan, int rowSpan) {
    if (column + columnSpan > 4) return false;
    for (var y = row; y < row + rowSpan; y++) {
      while (occupied.length <= y) {
        occupied.add(List<bool>.filled(4, false));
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
      for (var column = 0; column <= 4 - columnSpan; column++) {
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
