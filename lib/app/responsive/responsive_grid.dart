import 'package:flutter/widgets.dart';

/// Number of columns that fit [availableWidth] with cells at least
/// [minCellWidth] wide.
int gridColumnsFor(
  double availableWidth, {
  required double minCellWidth,
  int maxColumns = 4,
}) {
  final columns = (availableWidth / minCellWidth).floor();
  return columns.clamp(1, maxColumns);
}

/// Row count for [itemCount] items laid out in [columns].
int gridRowCount(int itemCount, int columns) =>
    columns <= 1 ? itemCount : (itemCount + columns - 1) ~/ columns;

/// One row of a lazily built grid. Use with `ListView.builder` and
/// [gridRowCount] so variable-height cards (and pagination by index) keep
/// working.
///
/// [equalHeight] stretches cells to the tallest one; it measures intrinsic
/// heights, so only use it for cells without `LayoutBuilder` or scrollables.
class GridRow extends StatelessWidget {
  const GridRow({
    super.key,
    required this.rowIndex,
    required this.columns,
    required this.itemCount,
    required this.itemBuilder,
    this.spacing = 12,
    this.equalHeight = false,
  });

  final int rowIndex;
  final int columns;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double spacing;
  final bool equalHeight;

  @override
  Widget build(BuildContext context) {
    final start = rowIndex * columns;
    final cells = <Widget>[];
    for (var column = 0; column < columns; column++) {
      if (column > 0) cells.add(SizedBox(width: spacing));
      final index = start + column;
      cells.add(
        Expanded(
          child: index < itemCount
              ? itemBuilder(context, index)
              : const SizedBox.shrink(),
        ),
      );
    }
    final row = Row(
      crossAxisAlignment: equalHeight
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.start,
      children: cells,
    );
    return equalHeight ? IntrinsicHeight(child: row) : row;
  }
}
