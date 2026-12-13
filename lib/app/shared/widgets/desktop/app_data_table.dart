import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:flutter/material.dart';

/// A column of [AppDataTable]: either a fixed [width] or a share ([flex]) of
/// the space left over, never narrower than [minWidth].
class AppTableColumn {
  const AppTableColumn(
    this.label, {
    this.width,
    this.flex = 1,
    this.minWidth = 80,
    this.alignEnd = false,
  });

  final String label;
  final double? width;
  final int flex;
  final double minWidth;

  /// Right-align (left in RTL), for actions and numbers.
  final bool alignEnd;

  double get _min => width ?? minWidth;
}

/// Table with fixed columns, a muted header row, row hover and whole-row taps.
/// When the window is narrower than the columns need, it scrolls sideways
/// inside its box.
class AppDataTable extends StatelessWidget {
  const AppDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.onRowTap,
    this.semanticLabel,
  });

  final List<AppTableColumn> columns;

  /// One widget per column for each row.
  final List<List<Widget>> rows;
  final ValueChanged<int>? onRowTap;
  final String? semanticLabel;

  static const double _gap = 8;
  static const EdgeInsets _rowPadding = EdgeInsets.symmetric(
    horizontal: 18,
    vertical: 10,
  );

  double get _minWidth =>
      columns.fold<double>(0, (sum, c) => sum + c._min) +
      _gap * (columns.length - 1) +
      _rowPadding.horizontal;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.isFinite
            ? (constraints.maxWidth < _minWidth
                  ? _minWidth
                  : constraints.maxWidth)
            : _minWidth;
        final widths = _columnWidths(width);
        final table = SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                color: t.surfaceMuted.withValues(alpha: 0.6),
                padding: _rowPadding,
                child: _row(widths, [
                  for (final c in columns)
                    Text(
                      c.label,
                      style: AppText.secondary.copyWith(color: t.muted),
                    ),
                ]),
              ),
              for (var i = 0; i < rows.length; i++)
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onRowTap == null ? null : () => onRowTap!(i),
                    hoverColor: t.rowHover,
                    child: Container(
                      padding: _rowPadding,
                      decoration: BoxDecoration(
                        border: Border(top: BorderSide(color: t.divider)),
                      ),
                      child: DefaultTextStyle.merge(
                        style: AppText.secondary.copyWith(color: t.inkSoft),
                        child: _row(widths, rows[i]),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
        return Semantics(
          label: semanticLabel,
          container: true,
          child: width > constraints.maxWidth
              ? SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: table,
                )
              : table,
        );
      },
    );
  }

  List<double> _columnWidths(double total) {
    final inner = total - _rowPadding.horizontal - _gap * (columns.length - 1);
    final fixed = columns
        .where((c) => c.width != null)
        .fold<double>(0, (s, c) => s + c.width!);
    // Share the free width by flex; a column whose share is under its
    // minimum keeps the minimum and the rest is shared again, so the
    // columns always add up to the row.
    var free = inner - fixed;
    final widths = <int, double>{};
    var open = [
      for (var i = 0; i < columns.length; i++)
        if (columns[i].width == null) i,
    ];
    while (open.isNotEmpty) {
      final flexTotal = open.fold<int>(0, (s, i) => s + columns[i].flex);
      final short = open.where(
        (i) => free * columns[i].flex / flexTotal < columns[i].minWidth,
      );
      if (short.isEmpty) {
        for (final i in open) {
          widths[i] = free * columns[i].flex / flexTotal;
        }
        break;
      }
      for (final i in short.toList()) {
        widths[i] = columns[i].minWidth;
        free -= columns[i].minWidth;
      }
      open = open.where((i) => !widths.containsKey(i)).toList();
    }
    return [
      for (var i = 0; i < columns.length; i++)
        columns[i].width ?? widths[i] ?? columns[i].minWidth,
    ];
  }

  Widget _row(List<double> widths, List<Widget> cells) {
    return Row(
      children: [
        for (var i = 0; i < columns.length; i++) ...[
          if (i > 0) const SizedBox(width: _gap),
          SizedBox(
            width: widths[i],
            child: Align(
              alignment: columns[i].alignEnd
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: i < cells.length ? cells[i] : const SizedBox.shrink(),
            ),
          ),
        ],
      ],
    );
  }
}
