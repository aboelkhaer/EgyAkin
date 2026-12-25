// Shapes of `GET v4/patients/{id}/summary` and `/files` (P2-L11, G25 and
// G26). Both are provisional: every field is read leniently and anything
// missing is simply not shown.

num? _num(dynamic v) => v is num ? v : num.tryParse('${v ?? ''}');

String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

DateTime? _date(dynamic v) => DateTime.tryParse('${v ?? ''}');

List<T> _list<T>(dynamic raw, T? Function(dynamic) read) =>
    raw is List ? raw.map(read).whereType<T>().toList() : <T>[];

/// One kidney-function value. [computable] false shows "Not calculable".
class CalculatedValue {
  const CalculatedValue({
    required this.key,
    this.value,
    this.unit,
    this.date,
    this.computable = true,
    this.missing = const [],
    this.detail,
  });

  /// `egfr_ckd_epi_current`, `bmi`, `aki_stage` …
  final String key;

  /// A number, or a text such as an albuminuria category.
  final Object? value;
  final String? unit;
  final DateTime? date;
  final bool computable;

  /// The inputs it still needs (optional, e.g. "Weight").
  final List<String> missing;

  /// Extra line, e.g. "x2.1 of baseline" (optional).
  final String? detail;

  bool get hasValue => computable && value != null;

  String get valueText {
    final v = value;
    if (v is num) {
      final fixed = v == v.roundToDouble()
          ? v.toInt().toString()
          : v.toStringAsFixed(1);
      return fixed;
    }
    return '${v ?? ''}';
  }

  static CalculatedValue? fromJson(String key, dynamic raw) {
    if (raw is! Map) return null;
    final rawValue = raw['value'];
    final value = rawValue is num ? rawValue : _num(rawValue) ?? _str(rawValue);
    return CalculatedValue(
      key: key,
      value: value,
      unit: _str(raw['unit']),
      date: _date(raw['date']),
      computable: raw['status'] != 'not_computable' && value != null,
      missing: _list(raw['missing'], _str),
      detail: _str(raw['detail']),
    );
  }
}

class TrendPoint {
  const TrendPoint({required this.date, required this.value, this.outOfRange});

  final DateTime date;
  final num value;

  /// Sent by the server when it knows the range; else worked out from
  /// the trend's [LabTrend.low] / [LabTrend.high].
  final bool? outOfRange;

  static TrendPoint? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final date = _date(raw['date']);
    final value = _num(raw['value']);
    if (date == null || value == null) return null;
    return TrendPoint(
      date: date,
      value: value,
      outOfRange: raw['out_of_range'] is bool ? raw['out_of_range'] : null,
    );
  }
}

class LabTrend {
  const LabTrend({
    required this.label,
    this.questionId,
    this.unit,
    this.points = const [],
    this.low,
    this.high,
  });

  final String label;
  final String? questionId;
  final String? unit;

  /// Oldest first.
  final List<TrendPoint> points;
  final num? low;
  final num? high;

  TrendPoint? get latest => points.isEmpty ? null : points.last;

  TrendPoint? get previous =>
      points.length < 2 ? null : points[points.length - 2];

  /// Up (1), down (-1) or flat/unknown (0) against the reading before.
  int get direction {
    final l = latest, p = previous;
    if (l == null || p == null || l.value == p.value) return 0;
    return l.value > p.value ? 1 : -1;
  }

  bool get latestOutOfRange {
    final l = latest;
    if (l == null) return false;
    if (l.outOfRange != null) return l.outOfRange!;
    return (low != null && l.value < low!) || (high != null && l.value > high!);
  }

  static LabTrend? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final label = _str(raw['label']);
    if (label == null) return null;
    final points = _list(raw['points'], TrendPoint.fromJson)
      ..sort((a, b) => a.date.compareTo(b.date));
    return LabTrend(
      label: label,
      questionId: _str(raw['question_id']),
      unit: _str(raw['unit']),
      points: points,
      low: _num(raw['low']),
      high: _num(raw['high']),
    );
  }
}

class SummaryToDo {
  const SummaryToDo({
    required this.label,
    this.key,
    this.sectionId,
    this.episodeId,
  });

  /// `missing_core`, `follow_up`, `contradiction`, `insight` …
  final String? key;
  final String label;
  final String? sectionId;
  final String? episodeId;

  static SummaryToDo? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final label = _str(raw['label']);
    if (label == null) return null;
    return SummaryToDo(
      label: label,
      key: _str(raw['key']),
      sectionId: _str(raw['section_id']),
      episodeId: _str(raw['episode_id']),
    );
  }
}

class DiscussionPreview {
  const DiscussionPreview({
    required this.count,
    this.author,
    this.text,
    this.createdAt,
  });

  final int count;
  final String? author;
  final String? text;
  final DateTime? createdAt;

  static DiscussionPreview? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final latest = raw['latest'];
    return DiscussionPreview(
      count: _num(raw['count'])?.toInt() ?? 0,
      author: latest is Map ? _str(latest['author']) : null,
      text: latest is Map ? _str(latest['text']) : null,
      createdAt: latest is Map ? _date(latest['created_at']) : null,
    );
  }
}

class PatientSummary {
  const PatientSummary({
    this.kidneyFunction = const [],
    this.trends = const [],
    this.todo = const [],
    this.discussion,
  });

  /// In the order the card shows them.
  static const kidneyKeys = [
    'egfr_ckd_epi_current',
    'egfr_ckd_epi_basal',
    'egfr_ckd_epi_discharge',
    'egfr_sobh_current',
    'egfr_sobh_basal',
    'egfr_sobh_discharge',
    'crcl',
    'bmi',
    'map',
    'aki_stage',
    'albuminuria',
  ];

  /// The values the review screen's "Calculated for you" card shows.
  static const reviewKeys = [
    'aki_stage',
    'egfr_ckd_epi_current',
    'egfr_sobh_current',
    'bmi',
  ];

  final List<CalculatedValue> kidneyFunction;
  final List<LabTrend> trends;
  final List<SummaryToDo> todo;
  final DiscussionPreview? discussion;

  /// The Kidney function card is hidden until one value can be worked out
  /// (spec 2.5: it needs Phase 3/4 data).
  bool get hasKidneyFunction => kidneyFunction.any((v) => v.hasValue);

  bool get hasTrends => trends.any((t) => t.latest != null);

  bool get hasDiscussion => (discussion?.count ?? 0) > 0;

  CalculatedValue? valueOf(String key) {
    for (final v in kidneyFunction) {
      if (v.key == key) return v;
    }
    return null;
  }

  factory PatientSummary.fromResponse(dynamic body) {
    final data = body is Map ? body['data'] : null;
    if (data is! Map) {
      throw const FormatException('patient summary without data');
    }
    final kidney = data['kidney_function'];
    final values = <CalculatedValue>[];
    if (kidney is Map) {
      final keys = [
        ...kidneyKeys.where(kidney.containsKey),
        ...kidney.keys.map((k) => '$k').where((k) => !kidneyKeys.contains(k)),
      ];
      for (final k in keys) {
        final v = CalculatedValue.fromJson(k, kidney[k]);
        if (v != null) values.add(v);
      }
    }
    return PatientSummary(
      kidneyFunction: values,
      trends: _list(data['trends'], LabTrend.fromJson).take(4).toList(),
      todo: _list(data['todo'], SummaryToDo.fromJson),
      discussion: DiscussionPreview.fromJson(data['discussion']),
    );
  }
}

enum PatientFileKind { upload, report, other }

/// One row of Reports & files (`/files`).
class PatientFileItem {
  const PatientFileItem({
    required this.id,
    required this.name,
    required this.url,
    this.kind = PatientFileKind.other,
    this.mime,
    this.size,
    this.createdAt,
    this.createdBy,
    this.questionId,
    this.reference,
  });

  final String id;
  final String name;

  /// Empty for who may add a file but not open it (an assistant).
  final String url;

  /// The "files" question it answers, and how that answer names it; null
  /// for a report.
  final String? questionId;
  final String? reference;
  final PatientFileKind kind;
  final String? mime;
  final int? size;
  final DateTime? createdAt;
  final String? createdBy;

  bool get isPdf =>
      mime == 'application/pdf' || name.toLowerCase().endsWith('.pdf');

  bool get isImage =>
      mime?.startsWith('image/') ??
      RegExp(r'\.(jpe?g|png|webp)$').hasMatch(name.toLowerCase());

  /// The doctor's name for a stored file, without the code the server puts
  /// in front of it.
  static String nameOf(String reference) =>
      reference.split('/').last.replaceFirst(RegExp('^[0-9a-f]{16}_(?=.)'), '');

  static PatientFileItem? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final name = _str(raw['name']);
    final url = _str(raw['url']);
    if (id == null || name == null) return null;
    final by = raw['created_by'];
    return PatientFileItem(
      id: id,
      name: name,
      url: url ?? '',
      questionId: _str(raw['question_id']),
      reference: _str(raw['reference']),
      kind: switch (raw['kind']) {
        'upload' => PatientFileKind.upload,
        'report' => PatientFileKind.report,
        _ => PatientFileKind.other,
      },
      mime: _str(raw['mime']),
      size: _num(raw['size'])?.toInt(),
      createdAt: _date(raw['created_at']),
      createdBy: by is Map ? _str(by['name']) : _str(by),
    );
  }

  /// The files that can be opened.
  static List<PatientFileItem> listFromResponse(dynamic body) => [
    for (final f in _list(body is Map ? body['data'] : null, fromJson))
      if (f.url.isNotEmpty) f,
  ];
}
