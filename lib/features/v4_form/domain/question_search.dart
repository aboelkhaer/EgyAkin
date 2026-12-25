import 'dart:math' as math;

import 'form_models.dart';

/// How well a question answers what was typed, best first.
enum SearchMatch { whole, wordStart, inside, close }

/// Finds a question by its name, its code and the other words the server
/// sends for it: full, short and Arabic names.
class QuestionSearch {
  QuestionSearch(String query) : _query = plain(query) {
    _words = _query.split(' ').where((w) => w.isNotEmpty).toList();
  }

  final String _query;
  late final List<String> _words;

  bool get isEmpty => _words.isEmpty;

  /// One spelling for text that is only compared: small letters, no Arabic
  /// marks, one form of alef, yeh and teh marbuta, no "ال", no punctuation.
  static String plain(String text) => text
      .toLowerCase()
      .replaceAll(RegExp('[\u064B-\u065F\u0670\u0640]'), '')
      .replaceAll(RegExp('[أإآٱ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي')
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ')
      .replaceAll(RegExp(r'(?<=^|\s)ال(?=\S{2})'), '')
      .trim();

  SearchMatch? match(FormQuestion q) =>
      matchNames([q.question, ?q.code, ...q.searchTerms]);

  SearchMatch? matchNames(Iterable<String> names) {
    if (isEmpty) return SearchMatch.whole;
    SearchMatch? best;
    void found(SearchMatch m) {
      if (best == null || m.index < best!.index) best = m;
    }

    final all = [for (final n in names) plain(n)];
    for (final name in all) {
      // "Potassium (K)" is whole for "potassium" and for "k".
      if (name == _query || (_words.length == 1 && _last(name) == _query)) {
        found(SearchMatch.whole);
      }
    }
    final words = [for (final name in all) ...name.split(' ')];
    if (_words.every((w) => words.any((x) => x.startsWith(w)))) {
      found(SearchMatch.wordStart);
    } else if (_words.every(
      (w) => w.length > 2 && all.any((n) => n.contains(w)),
    )) {
      found(SearchMatch.inside);
    } else if (_words.every((w) => words.any((x) => _isClose(w, x)))) {
      found(SearchMatch.close);
    }
    return best;
  }

  /// [items] that match, the best first; one that is only close comes when
  /// nothing better does.
  List<T> pick<T>(Iterable<T> items, SearchMatch? Function(T) match) {
    final hits = [
      for (final (i, item) in items.indexed)
        if (match(item) case final m?) (m, i, item),
    ];
    final direct = hits.where((h) => h.$1 != SearchMatch.close).toList();
    final shown = direct.isEmpty ? hits : direct;
    shown.sort((a, b) {
      final byMatch = a.$1.index - b.$1.index;
      return byMatch != 0 ? byMatch : a.$2 - b.$2;
    });
    return [for (final (_, _, item) in shown) item];
  }

  static String _last(String name) => name.split(' ').last;

  /// One letter off in a word of four or more, two in one of eight.
  static bool _isClose(String typed, String word) {
    if (typed.length < 4 || word.length < 4) return false;
    final allowed = typed.length >= 8 ? 2 : 1;
    // While the word is being typed, its beginning is enough.
    final start = word.length > typed.length + allowed
        ? word.substring(0, typed.length)
        : word;
    return _distance(typed, start) <= allowed;
  }

  static int _distance(String a, String b) {
    var row = [for (var j = 0; j <= b.length; j++) j];
    for (var i = 1; i <= a.length; i++) {
      final next = [i];
      for (var j = 1; j <= b.length; j++) {
        next.add(
          math.min(
            math.min(next[j - 1], row[j]) + 1,
            row[j - 1] + (a[i - 1] == b[j - 1] ? 0 : 1),
          ),
        );
      }
      row = next;
    }
    return row.last;
  }
}
