import 'dart:convert';

import '../../v4_patient_api/patient_api_models.dart' show PageMeta;

int? _int(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');

String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

Map<String, dynamic>? _map(dynamic v) =>
    v is Map ? v.map((key, value) => MapEntry('$key', value)) : null;

List<T> _list<T>(dynamic raw, T? Function(dynamic) read) =>
    raw is List ? raw.map(read).whereType<T>().toList() : <T>[];

/// An instant from the server, in the phone's own time.
DateTime? _instant(dynamic v) => DateTime.tryParse('${v ?? ''}')?.toLocal();

/// A calendar day; never moved to another time zone.
DateTime? _day(dynamic v) => DateTime.tryParse('${v ?? ''}');

/// A word the server sends in both languages.
class CaseWord {
  const CaseWord({required this.en, this.ar});

  final String en;
  final String? ar;

  String text({required bool arabic}) => arabic ? ar ?? en : en;

  static CaseWord? fromJson(dynamic raw, {String en = 'en', String ar = 'ar'}) {
    if (raw is! Map) return null;
    final word = _str(raw[en]) ?? _str(raw[ar]);
    return word == null ? null : CaseWord(en: word, ar: _str(raw[ar]));
  }
}

/// A coded question of the case with its answers.
class CaseLine {
  const CaseLine({
    required this.key,
    required this.label,
    required this.values,
  });

  final String key;
  final String label;
  final List<CaseWord> values;

  static CaseLine? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final key = _str(raw['key']);
    final values = _list(raw['values'], CaseWord.fromJson);
    if (key == null || values.isEmpty) return null;
    return CaseLine(key: key, label: _str(raw['label']) ?? '', values: values);
  }
}

enum LabRange { high, low }

class CaseLabPoint {
  const CaseLabPoint({
    required this.value,
    this.day,
    this.atDischarge = false,
    this.range,
  });

  final num value;

  /// Counted from the first reading on the card (day 1).
  final int? day;
  final bool atDischarge;
  final LabRange? range;

  static CaseLabPoint? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final value = num.tryParse('${raw['value']}');
    if (value == null) return null;
    return CaseLabPoint(
      value: value,
      day: _int(raw['day']),
      atDischarge: raw['moment'] == 'discharge',
      range: switch (raw['out_of_range']) {
        'high' => LabRange.high,
        'low' => LabRange.low,
        _ => null,
      },
    );
  }
}

class CaseLab {
  const CaseLab({
    required this.key,
    required this.label,
    required this.points,
    this.unit,
  });

  final String key;
  final String label;
  final String? unit;
  final List<CaseLabPoint> points;

  static CaseLab? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final key = _str(raw['key']);
    final points = _list(raw['points'], CaseLabPoint.fromJson);
    if (key == null || points.isEmpty) return null;
    return CaseLab(
      key: key,
      label: _str(raw['label']) ?? '',
      unit: _str(raw['unit']),
      points: points,
    );
  }
}

class CaseMedicine {
  const CaseMedicine({required this.key, required this.name});

  final String key;
  final CaseWord name;

  static CaseMedicine? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final key = _str(raw['key']);
    final name = CaseWord.fromJson(raw, en: 'name', ar: 'name_ar');
    return key == null || name == null
        ? null
        : CaseMedicine(key: key, name: name);
  }
}

/// A case without its patient's identity, as the server built it.
class CaseCard {
  CaseCard._(this._raw)
    : ageBand = _str(_raw['age_band']),
      sex = _str(_raw['sex']),
      classification = CaseWord.fromJson(
        _raw['classification'],
        en: 'name_en',
        ar: 'name_ar',
      ),
      complaints = _list(_raw['complaints'], CaseLine.fromJson),
      history = _list(_raw['history'], CaseLine.fromJson),
      labs = _list(_raw['labs'], CaseLab.fromJson),
      medicines = _list(_raw['medications'], CaseMedicine.fromJson),
      outcome = _list(_raw['outcome'], CaseLine.fromJson);

  final Map<String, dynamic> _raw;

  final String? ageBand;

  /// `male` or `female`.
  final String? sex;
  final CaseWord? classification;
  final List<CaseLine> complaints;
  final List<CaseLine> history;
  final List<CaseLab> labs;
  final List<CaseMedicine> medicines;
  final List<CaseLine> outcome;

  static CaseCard? fromJson(dynamic raw) {
    final map = _map(raw);
    return map == null ? null : CaseCard._(map);
  }

  bool get isEmpty =>
      ageBand == null &&
      sex == null &&
      classification == null &&
      complaints.isEmpty &&
      history.isEmpty &&
      labs.isEmpty &&
      medicines.isEmpty &&
      outcome.isEmpty;

  /// Readers see exactly the same on both.
  bool sameAs(CaseCard other) => jsonEncode(_raw) == jsonEncode(other._raw);
}

/// The answer of `case-card/preview`.
class CaseCardPreview {
  const CaseCardPreview({
    required this.card,
    this.rareKeys = const {},
    this.rareNames = const {},
    this.maxText = 3000,
  });

  final CaseCard card;

  /// Left out because too few patients share them; can't be added back.
  final Set<String> rareKeys;

  /// The question or lab behind a rare key; a medicine has no name here.
  final Map<String, String> rareNames;
  final int maxText;

  static CaseCardPreview? fromResponse(dynamic body) {
    final data = body is Map ? body['data'] : null;
    if (data is! Map) return null;
    final card = CaseCard.fromJson(data['case_card']);
    if (card == null) return null;
    return CaseCardPreview(
      card: card,
      rareKeys: _list(
        data['removed'],
        (r) => r is Map && r['reason'] == 'rare' ? _str(r['key']) : null,
      ).toSet(),
      rareNames: {
        if (data['removed_names'] case final Map names)
          for (final e in names.entries) '${e.key}': '${e.value}',
      },
      maxText: _int(data['max_text']) ?? 3000,
    );
  }
}

/// What goes on the card; the server builds it from these, twice: for the
/// preview and again when the case is posted.
class CaseCardChoice {
  const CaseCardChoice({
    this.episodeId,
    this.includeOutcome = false,
    this.exclude = const {},
  });

  final String? episodeId;
  final bool includeOutcome;

  /// Part names (`age_band`, `labs`) or line keys (`q24`).
  final Set<String> exclude;

  Map<String, Object?> toBody() => {
    if (episodeId != null) 'episode_id': int.tryParse(episodeId!) ?? episodeId,
    'include_outcome': includeOutcome,
    'exclude': exclude.toList(),
  };
}

enum WeekStatus { draft, scheduled, live, revealed, declined, withdrawn }

WeekStatus? _status(dynamic raw) =>
    WeekStatus.values.where((s) => s.name == raw).firstOrNull;

class WeekAnswer {
  const WeekAnswer({
    this.optionId,
    this.option,
    this.explanation,
    this.wasRight,
  });

  final int? optionId;
  final String? option;
  final String? explanation;

  /// Null when this doctor did not vote.
  final bool? wasRight;

  static WeekAnswer? fromJson(dynamic raw) => raw is Map
      ? WeekAnswer(
          optionId: _int(raw['option_id']),
          option: _str(raw['option']),
          explanation: _str(raw['explanation']),
          wasRight: raw['i_was_right'] is bool ? raw['i_was_right'] : null,
        )
      : null;
}

/// The `case_of_week` block of a post.
class CaseOfWeek {
  const CaseOfWeek({
    required this.id,
    required this.status,
    this.question,
    this.pollId,
    this.weekStart,
    this.revealAt,
    this.votingOpen = false,
    this.myOptionId,
    this.answer,
    this.needsMyConsent = false,
  });

  final int id;
  final WeekStatus status;
  final String? question;
  final int? pollId;
  final DateTime? weekStart;
  final DateTime? revealAt;
  final bool votingOpen;
  final int? myOptionId;
  final WeekAnswer? answer;
  final bool needsMyConsent;

  /// Everyone sees these; a draft or a scheduled one only its own doctor.
  bool get isPublic =>
      status == WeekStatus.live || status == WeekStatus.revealed;

  static CaseOfWeek? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _int(raw['id']);
    final status = _status(raw['status']);
    if (id == null || status == null) return null;
    return CaseOfWeek(
      id: id,
      status: status,
      question: _str(raw['question']),
      pollId: _int(raw['poll_id']),
      weekStart: _day(raw['week_start']),
      revealAt: _instant(raw['reveal_at']),
      votingOpen: raw['voting_open'] == true,
      myOptionId: _int(raw['my_option_id']),
      answer: WeekAnswer.fromJson(raw['answer']),
      needsMyConsent: raw['needs_my_consent'] == true,
    );
  }
}

/// The four case keys v4 adds to a post. Null on a post without a case, on
/// v3 and while the features are switched off.
class CasePost {
  CasePost._(this._raw)
    : isCase = _raw['is_case'] == true,
      card = CaseCard.fromJson(_raw['case_card']),
      locked = _raw['case_card_locked'] == true,
      week = CaseOfWeek.fromJson(_raw['case_of_week']);

  static const _keys = [
    'is_case',
    'case_card',
    'case_card_locked',
    'case_of_week',
  ];

  final Map<String, dynamic> _raw;
  final bool isCase;
  final CaseCard? card;

  /// This reader's syndicate card is not verified yet.
  final bool locked;
  final CaseOfWeek? week;

  /// Gathers the keys, which sit beside the post's own.
  static Object? readFrom(Map<dynamic, dynamic> post, String key) =>
      post[key] ?? {for (final k in _keys) k: post[k]};

  static CasePost? fromJson(dynamic raw) {
    final map = _map(raw);
    if (map == null) return null;
    final post = CasePost._({for (final k in _keys) k: map[k]});
    return post.isCase || post.week != null ? post : null;
  }

  static Map<String, dynamic>? toJson(CasePost? post) => post?._raw;

  @override
  bool operator ==(Object other) =>
      other is CasePost && jsonEncode(other._raw) == jsonEncode(_raw);

  @override
  int get hashCode => jsonEncode(_raw).hashCode;
}

/// One answer readers can vote for.
class WeekOption {
  const WeekOption({
    required this.id,
    required this.text,
    this.votes = 0,
    this.isMine = false,
  });

  final int id;
  final String text;
  final int votes;
  final bool isMine;

  static WeekOption? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _int(raw['id']);
    if (id == null) return null;
    return WeekOption(
      id: id,
      text: _str(raw['text']) ?? '',
      votes: _int(raw['votes_count']) ?? 0,
      isMine: raw['is_voted'] == true,
    );
  }
}

/// This week's case, or one of the past ones.
class WeekCase {
  const WeekCase({
    required this.postId,
    required this.content,
    required this.post,
    required this.week,
    this.authorName,
    this.options = const [],
  });

  final int postId;
  final String content;
  final String? authorName;
  final CasePost post;
  final CaseOfWeek week;
  final List<WeekOption> options;

  static WeekCase? fromJson(dynamic raw) {
    final map = _map(raw);
    if (map == null) return null;
    final postId = _int(map['post_id']);
    final post = CasePost.fromJson(map);
    final week = post?.week;
    if (postId == null || post == null || week == null) return null;
    final author = map['author'];
    return WeekCase(
      postId: postId,
      content: _str(map['content']) ?? '',
      authorName: author is Map ? _str(author['full_name']) : null,
      post: post,
      week: week,
      options: _list(map['options'], WeekOption.fromJson),
    );
  }
}

class WeekCasePage {
  const WeekCasePage({this.items = const [], this.meta = const PageMeta()});

  final List<WeekCase> items;
  final PageMeta meta;

  static WeekCasePage fromResponse(dynamic body) => body is Map
      ? WeekCasePage(
          items: _list(body['data'], WeekCase.fromJson),
          meta: PageMeta.fromJson(body['meta']),
        )
      : const WeekCasePage();
}

/// A case of mine that a reviewer chose for a week.
class WeekRequest {
  const WeekRequest({
    required this.id,
    required this.postId,
    required this.content,
    required this.status,
    this.card,
    this.weekStart,
    this.revealAt,
    this.question,
    this.options = const [],
    this.answer,
    this.explanation,
    this.agreed = false,
    this.canAgree = false,
    this.canRefuse = false,
  });

  final int id;
  final int postId;
  final String content;
  final CaseCard? card;
  final WeekStatus status;
  final DateTime? weekStart;
  final DateTime? revealAt;
  final String? question;
  final List<String> options;
  final String? answer;
  final String? explanation;

  /// False when the case was chosen without asking its doctor.
  final bool agreed;
  final bool canAgree;

  /// Also after agreeing: the case can be taken back at any time.
  final bool canRefuse;

  static WeekRequest? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _int(raw['id']);
    final postId = _int(raw['post_id']);
    final status = _status(raw['status']);
    if (id == null || postId == null || status == null) return null;
    return WeekRequest(
      id: id,
      postId: postId,
      content: _str(raw['post_content']) ?? '',
      card: CaseCard.fromJson(raw['case_card']),
      status: status,
      weekStart: _day(raw['week_start']),
      revealAt: _instant(raw['reveal_at']),
      question: _str(raw['question']),
      options: _list(raw['options'], _str),
      answer: _str(raw['answer']),
      explanation: _str(raw['explanation']),
      agreed: raw['consented_at'] != null,
      canAgree: raw['can_agree'] == true,
      canRefuse: raw['can_refuse'] == true,
    );
  }

  static List<WeekRequest> listFromResponse(dynamic body) =>
      _list(body is Map ? body['data'] : null, WeekRequest.fromJson);
}
