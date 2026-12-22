/// A doctor named in a post, comment or message (v4 answers only). The text
/// itself holds the plain name, so it reads well without this.
class Mention {
  const Mention({
    required this.userId,
    required this.text,
    required this.start,
  });

  final int userId;

  /// The name as written, with its `@`.
  final String text;

  /// Where [text] starts, counted as Dart counts (UTF-16).
  final int start;

  int get end => start + text.length;

  static Mention? _fromJson(Object? json) {
    if (json is! Map) return null;
    final id = int.tryParse('${json['user_id']}');
    final start = int.tryParse('${json['start']}');
    final text = json['text'];
    if (id == null || start == null || start < 0) return null;
    if (text is! String || text.isEmpty) return null;
    return Mention(userId: id, text: text, start: start);
  }

  /// Null when the answer says nothing about mentions, as v3 and live chat
  /// events do.
  static List<Mention>? listFromJson(Object? json) =>
      json is List ? [for (final item in json) ?_fromJson(item)] : null;

  static Object? listToJson(List<Mention>? mentions) => mentions
      ?.map(
        (m) => {
          'user_id': m.userId,
          'text': m.text,
          'start': m.start,
          'length': m.text.length,
        },
      )
      .toList();

  /// The mentions as they stand in [shown], which may be the text without its
  /// link or after an edit: one that moved is found again, one that is gone is
  /// left out.
  static List<Mention> fit(List<Mention>? mentions, String shown) {
    if (mentions == null || mentions.isEmpty) return const [];
    final ordered = [...mentions]..sort((a, b) => a.start.compareTo(b.start));
    final fitted = <Mention>[];
    var from = 0;
    for (final m in ordered) {
      final at = m.start >= from && shown.startsWith(m.text, _in(m, shown))
          ? m.start
          : shown.indexOf(m.text, from);
      if (at < 0) continue;
      fitted.add(Mention(userId: m.userId, text: m.text, start: at));
      from = at + m.text.length;
    }
    return fitted;
  }

  static int _in(Mention m, String shown) =>
      m.start <= shown.length ? m.start : shown.length;

  @override
  bool operator ==(Object other) =>
      other is Mention &&
      other.userId == userId &&
      other.text == text &&
      other.start == start;

  @override
  int get hashCode => Object.hash(userId, text, start);

  @override
  String toString() => 'Mention($userId, "$text" at $start)';
}

/// What was written, for the screen and for the server.
class WrittenText {
  const WrittenText(this.shown, [String? sent]) : sent = sent ?? shown;

  /// Each picked name is sent as `@[id]`; the server saves the plain name.
  factory WrittenText.of(String text, List<Mention> picked) {
    if (picked.isEmpty) return WrittenText(text.trim());
    final out = StringBuffer();
    var from = 0;
    for (final m in Mention.fit(picked, text)) {
      out
        ..write(text.substring(from, m.start))
        ..write('@[${m.userId}]');
      from = m.end;
    }
    out.write(text.substring(from));
    return WrittenText(text.trim(), out.toString().trim());
  }

  final String shown;
  final String sent;

  bool get isEmpty => shown.isEmpty;
}
