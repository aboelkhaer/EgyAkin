import 'dart:math';

import 'package:egy_akin/features/inbox/data/models/inbox_thread.dart';

/// How far a paged list of chats has been read, when rows can also come and
/// go on the phone between two pages.
class InboxPages {
  static const int perPage = 20;

  int _read = 1;

  /// Rows the read pages did not give us (repeats), so they are not taken for
  /// rows that moved up from the next page.
  int _short = 0;

  /// The last page that was read.
  int get read => _read;

  void readUpTo(int page, {required int rows}) {
    _read = page;
    _short = max(0, page * perPage - rows);
  }

  /// The page to ask for next. After rows left the list (archived, hidden) the
  /// next ones moved up a page, so that page is read again.
  int next({required int rows}) =>
      min(_read, (rows + _short) ~/ perPage) + 1;

  /// [older] rows that a fresh [firstPage] doesn't cover: they are further
  /// down, on pages that were already read. A row that is active enough to be
  /// on the first page and is not there left the list.
  static List<InboxThread> below(
    List<InboxThread> firstPage,
    List<InboxThread> older,
  ) {
    final unpinned = firstPage.where((t) => !t.isPinned).toList();
    final lastActivity = unpinned.isEmpty
        ? null
        : DateTime.tryParse(unpinned.last.lastActivityAt ?? '');
    final known = {for (final t in firstPage) t.id};
    return [
      for (final t in older)
        if (!known.contains(t.id) && !_isAfter(t.lastActivityAt, lastActivity))
          unpinned.isEmpty ? t : t.copyWith(isPinned: false),
    ];
  }

  /// [list] and the rows of [page] that are not in it yet.
  static List<InboxThread> append(
    List<InboxThread> list,
    List<InboxThread> page,
  ) {
    final known = {for (final t in list) t.id};
    return [
      ...list,
      for (final t in page)
        if (known.add(t.id)) t,
    ];
  }

  static bool _isAfter(String? activity, DateTime? limit) {
    final at = DateTime.tryParse(activity ?? '');
    return at != null && limit != null && at.isAfter(limit);
  }
}
