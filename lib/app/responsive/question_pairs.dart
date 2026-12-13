import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:flutter/widgets.dart';

/// Number of list rows for [count] questions: one per question, or one per
/// pair on desktop, plus the footer row when there is one.
int questionRowCount(bool desktop, int count, {bool hasFooter = false}) =>
    (desktop ? (count + 1) ~/ 2 : count) + (hasFooter ? 1 : 0);

/// Lays form questions two per row on desktop around the same [item]
/// widgets the phone list uses. With [hasFooter], index [count] is the
/// footer and gets a full row.
IndexedWidgetBuilder questionPairs(
  bool desktop,
  int count,
  IndexedWidgetBuilder item, {
  bool hasFooter = false,
}) {
  if (!desktop) return item;
  final rows = (count + 1) ~/ 2;
  return (context, row) {
    if (row >= rows) return item(context, count);
    final first = row * 2;
    final second = first + 1;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: item(context, first)),
        const SizedBox(width: AppSpace.lg),
        Expanded(
          child: second < count ? item(context, second) : const SizedBox(),
        ),
      ],
    );
  };
}
