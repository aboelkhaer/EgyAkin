// Labs & trends (spec 4.10) over the v4 API.
//
// `GET v4/patients/{id}/labs/{code}?range=1y|all` (P4-L4, chart extras
// P4-L5 assumed): `data: {question_id, code, label, unit, unit_choices?,
// ref_min, ref_max, points: [{value, date, observed_at, out_of_range:
// low|high|null}], undated: [{value, out_of_range, moment}], empty, chart_url, bands?: [{label, min, max}],
// shaded?: [{from, to, label}], slope?: {value, unit}}`. The app draws
// the chart itself from `points`; `chart_url` is not used.
//
// Assumed (P4-L5): `GET v4/patients/{id}/labs` → `data: [{code, label,
// unit, count, latest: {value, date, out_of_range}}]` and
// `GET v4/patients/{id}/labs/out-of-range` → `data: [{code, label, value,
// unit, date, out_of_range, ref_min, ref_max}]`.

import '../../v4_form/domain/reading_moment.dart';

num? _num(dynamic v) => v is num ? v : num.tryParse('${v ?? ''}');

String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

DateTime? _date(dynamic v) => DateTime.tryParse('${v ?? ''}');

List<T> _list<T>(dynamic raw, T? Function(dynamic) read) =>
    raw is List ? raw.map(read).whereType<T>().toList() : <T>[];

dynamic _data(dynamic body) => body is Map ? body['data'] : null;

/// Which side of the normal range a value is on.
enum OutOfRange {
  low,
  high;

  static OutOfRange? parse(dynamic raw) => switch ('${raw ?? ''}') {
    'low' => OutOfRange.low,
    'high' => OutOfRange.high,
    _ => null,
  };
}

enum LabRange {
  week('1y', 7),
  month('1y', 30),
  year('1y', null),
  all('all', null);

  const LabRange(this.query, this.days);

  /// The range the server is asked for.
  final String query;

  /// Keeps the points of the last so many days; null keeps what came.
  final int? days;
}

/// A reading whose day nobody wrote: it has no place on the chart.
class LabValue {
  const LabValue({
    required this.value,
    this.outOfRange,
    this.isDischarge = false,
  });

  final num value;
  final OutOfRange? outOfRange;

  /// `moment: discharge`: the value written as the discharge one.
  final bool isDischarge;

  static LabValue? fromJson(dynamic raw) {
    final value = raw is Map ? _num(raw['value']) : null;
    if (value == null) return null;
    return LabValue(
      value: value,
      outOfRange: OutOfRange.parse(raw['out_of_range']),
      isDischarge: raw['moment'] == 'discharge',
    );
  }
}

class LabPoint extends LabValue {
  const LabPoint({
    required super.value,
    required this.date,
    this.observedAt,
    super.outOfRange,
    super.isDischarge,
  });

  final DateTime date;
  final DateTime? observedAt;

  /// The day, with the time when one was written. The server sends the clock
  /// of the hospital, so nothing is moved to this device's time.
  ReadingMoment get moment {
    final at = observedAt;
    return ReadingMoment(
      date,
      time: at == null || at.isUtc || isDischarge
          ? null
          : ReadingMoment.at(at).time,
    );
  }

  /// Its place on the time line.
  DateTime get at => moment.time == null ? date : observedAt!;

  static LabPoint? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final value = _num(raw['value']);
    final date = _date(raw['date']) ?? _date(raw['observed_at']);
    if (value == null || date == null) return null;
    return LabPoint(
      value: value,
      date: date,
      observedAt: _date(raw['observed_at']),
      outOfRange: OutOfRange.parse(raw['out_of_range']),
      isDischarge: raw['moment'] == 'discharge',
    );
  }
}

/// A horizontal band, e.g. a KDIGO G stage on eGFR. Null ends are open.
class LabBand {
  const LabBand({required this.label, this.min, this.max});

  final String label;
  final num? min;
  final num? max;

  static LabBand? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final label = _str(raw['label']);
    if (label == null) return null;
    final min = _num(raw['min']), max = _num(raw['max']);
    if (min == null && max == null) return null;
    return LabBand(label: label, min: min, max: max);
  }
}

/// A shaded period, e.g. an AKI episode on creatinine. [to] null = still
/// going.
class LabShade {
  const LabShade({required this.from, this.to, this.label});

  final DateTime from;
  final DateTime? to;
  final String? label;

  static LabShade? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final from = _date(raw['from']);
    if (from == null) return null;
    return LabShade(
      from: from,
      to: _date(raw['to']),
      label: _str(raw['label']),
    );
  }
}

class LabSlope {
  const LabSlope({required this.value, this.unit});

  final num value;
  final String? unit;

  static LabSlope? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final value = _num(raw['value']);
    return value == null
        ? null
        : LabSlope(value: value, unit: _str(raw['unit']));
  }
}

class LabSeries {
  const LabSeries({
    required this.code,
    required this.label,
    this.questionId,
    this.unit,
    this.unitChoices = const [],
    this.refMin,
    this.refMax,
    this.warnMin,
    this.warnMax,
    this.points = const [],
    this.undated = const [],
    this.bands = const [],
    this.shaded = const [],
    this.slope,
  });

  final String code;
  final String label;
  final String? questionId;
  final String? unit;
  final List<String> unitChoices;
  final num? refMin;
  final num? refMax;

  /// Past these a value is unusual, not only outside the normal range.
  final num? warnMin;
  final num? warnMax;

  /// Oldest first.
  final List<LabPoint> points;

  /// The readings whose day is not known, in the order they were saved.
  final List<LabValue> undated;
  final List<LabBand> bands;
  final List<LabShade> shaded;
  final LabSlope? slope;

  bool get isEmpty => points.isEmpty && undated.isEmpty;

  bool get hasRange => refMin != null || refMax != null;

  /// The side a point is out on: the server's flag, else the range.
  OutOfRange? outOf(LabValue p) {
    if (p.outOfRange != null) return p.outOfRange;
    if (refMin != null && p.value < refMin!) return OutOfRange.low;
    if (refMax != null && p.value > refMax!) return OutOfRange.high;
    return null;
  }

  /// Far enough outside the normal range to be marked stronger.
  bool isUnusual(LabValue p) =>
      (warnMin != null && p.value < warnMin!) ||
      (warnMax != null && p.value > warnMax!);

  /// The same lab with the readings of [day] and after, without the ones
  /// whose day is not known.
  LabSeries since(DateTime day) => LabSeries(
    code: code,
    label: label,
    questionId: questionId,
    unit: unit,
    unitChoices: unitChoices,
    refMin: refMin,
    refMax: refMax,
    warnMin: warnMin,
    warnMax: warnMax,
    points: [
      for (final p in points)
        if (!p.date.isBefore(day)) p,
    ],
    bands: bands,
    shaded: [
      for (final s in shaded)
        if (s.to == null || !s.to!.isBefore(day)) s,
    ],
    slope: slope,
  );

  factory LabSeries.fromResponse(dynamic body, {required String code}) {
    final d = _data(body);
    if (d is! Map) throw const FormatException('lab series without data');
    final points = _list(d['points'], LabPoint.fromJson)
      ..sort((a, b) => a.at.compareTo(b.at));
    return LabSeries(
      code: _str(d['code']) ?? code,
      label: _str(d['label']) ?? code,
      questionId: _str(d['question_id']),
      unit: _str(d['unit']),
      unitChoices: _list(d['unit_choices'], _str),
      refMin: _num(d['ref_min']),
      refMax: _num(d['ref_max']),
      warnMin: _num(d['warn_min']),
      warnMax: _num(d['warn_max']),
      // `empty: true` wins over stray points.
      points: d['empty'] == true ? const [] : points,
      undated: _list(d['undated'], LabValue.fromJson),
      bands: _list(d['bands'], LabBand.fromJson),
      shaded: _list(d['shaded'], LabShade.fromJson),
      slope: LabSlope.fromJson(d['slope']),
    );
  }
}

/// One lab chip: a lab or number with dated readings.
class LabIndexItem {
  const LabIndexItem({
    required this.code,
    required this.label,
    this.unit,
    this.count = 0,
    this.latestValue,
    this.latestDate,
    this.latestOutOfRange,
    this.isVital = false,
    this.role,
  });

  /// `creatinine` or `egfr`, whatever its [code]; null when it is neither or
  /// the server does not say.
  final String? role;

  /// `group: vital` (pulse, blood pressure…), not a lab.
  final bool isVital;
  final String code;
  final String label;
  final String? unit;
  final int count;
  final num? latestValue;
  final DateTime? latestDate;
  final OutOfRange? latestOutOfRange;

  static LabIndexItem? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final code = _str(raw['code']);
    if (code == null) return null;
    final latest = raw['latest'];
    return LabIndexItem(
      code: code,
      isVital: raw['group'] == 'vital',
      role: _str(raw['role']),
      label: _str(raw['label']) ?? code,
      unit: _str(raw['unit']),
      count: _num(raw['count'])?.toInt() ?? 0,
      latestValue: latest is Map ? _num(latest['value']) : null,
      latestDate: latest is Map ? _date(latest['date']) : null,
      latestOutOfRange: latest is Map
          ? OutOfRange.parse(latest['out_of_range'])
          : null,
    );
  }

  /// Creatinine and eGFR: what a kidney file is opened for. The server
  /// sends a question's export code once it has one, else its id.
  static const _kidney = [
    'creatinine_readings',
    '71',
    'creatinine',
    'creatinine_readings_218',
    'egfr',
  ];

  int get _rank {
    final kidney = switch (role) {
      'creatinine' => 0,
      'egfr' => _kidney.indexOf('egfr'),
      _ => _kidney.indexOf(code),
    };
    if (kidney >= 0) return kidney;
    return _kidney.length + (isVital ? 1 : 0);
  }

  /// Labs with readings first: creatinine and eGFR, the other labs, then
  /// the vital signs; the rest keeps the server's order.
  static List<LabIndexItem> listFromResponse(dynamic body) {
    final items = _list(_data(body), fromJson);
    final indexed = items.indexed.toList()
      ..sort((a, b) {
        final byHas = (b.$2.count > 0 ? 1 : 0) - (a.$2.count > 0 ? 1 : 0);
        if (byHas != 0) return byHas;
        final byRank = a.$2._rank - b.$2._rank;
        return byRank != 0 ? byRank : a.$1 - b.$1;
      });
    return [for (final (_, item) in indexed) item];
  }
}

/// A lab whose latest value is outside its normal range.
class OutOfRangeLab {
  const OutOfRangeLab({
    required this.code,
    required this.label,
    required this.value,
    required this.side,
    this.unit,
    this.date,
    this.refMin,
    this.refMax,
  });

  final String code;
  final String label;
  final num value;
  final OutOfRange side;
  final String? unit;
  final DateTime? date;
  final num? refMin;
  final num? refMax;

  static OutOfRangeLab? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final code = _str(raw['code']);
    final value = _num(raw['value']);
    final side = OutOfRange.parse(raw['out_of_range']);
    if (code == null || value == null || side == null) return null;
    return OutOfRangeLab(
      code: code,
      label: _str(raw['label']) ?? code,
      value: value,
      side: side,
      unit: _str(raw['unit']),
      date: _date(raw['date']),
      refMin: _num(raw['ref_min']),
      refMax: _num(raw['ref_max']),
    );
  }

  static List<OutOfRangeLab> listFromResponse(dynamic body) =>
      _list(_data(body), fromJson);
}

/// "3.5–5.1", "≥ 60", "≤ 1.2" or null.
String? rangeText(num? min, num? max) {
  String f(num v) => v == v.truncate() ? '${v.toInt()}' : '$v';
  if (min != null && max != null) return '${f(min)}–${f(max)}';
  if (min != null) return '≥ ${f(min)}';
  if (max != null) return '≤ ${f(max)}';
  return null;
}
