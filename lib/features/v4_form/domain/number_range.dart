/// v4 number question limits (flat keys on the question object, P1-L3).
/// Only `keyboard_type: number` questions carry them; every key may be null.
class NumberRange {
  const NumberRange({
    this.unit,
    this.refMin,
    this.refMax,
    this.warnMin,
    this.warnMax,
    this.hardMin,
    this.hardMax,
    this.wholeOnly = false,
  });

  final String? unit;
  final num? refMin;
  final num? refMax;
  final num? warnMin;
  final num? warnMax;
  final num? hardMin;
  final num? hardMax;

  /// Counted, not measured: 72 beats, never 72.5.
  final bool wholeOnly;

  static num? _num(dynamic v) {
    if (v == null) return null;
    if (v is num) return v;
    return num.tryParse(v.toString());
  }

  factory NumberRange.fromJson(Map<String, dynamic> json) {
    final unit = json['unit']?.toString().trim();
    return NumberRange(
      unit: unit == null || unit.isEmpty ? null : unit,
      refMin: _num(json['ref_min']),
      refMax: _num(json['ref_max']),
      warnMin: _num(json['warn_min']),
      warnMax: _num(json['warn_max']),
      hardMin: _num(json['hard_min']),
      hardMax: _num(json['hard_max']),
      wholeOnly: json['whole_number'] == true,
    );
  }

  bool get hasNormalRange => refMin != null || refMax != null;

  /// "Normal 0.7–1.3", "Normal ≥ 60", "Normal ≤ 5".
  String? get normalHint {
    if (refMin != null && refMax != null) {
      return '${_fmt(refMin!)}–${_fmt(refMax!)}';
    }
    if (refMin != null) return '≥ ${_fmt(refMin!)}';
    if (refMax != null) return '≤ ${_fmt(refMax!)}';
    return null;
  }

  /// A temperature typed in °F where °C is asked.
  bool looksFahrenheit(double value) =>
      unit == '°C' && value >= 80 && value <= 115;

  RangeCheck check(double value) {
    if (wholeOnly && value != value.roundToDouble()) return RangeCheck.hard;
    if ((hardMin != null && value < hardMin!) ||
        (hardMax != null && value > hardMax!)) {
      return RangeCheck.hard;
    }
    if ((warnMin != null && value < warnMin!) ||
        (warnMax != null && value > warnMax!)) {
      return RangeCheck.soft;
    }
    if ((refMin != null && value < refMin!) ||
        (refMax != null && value > refMax!)) {
      return RangeCheck.outsideNormal;
    }
    return RangeCheck.ok;
  }

  static String _fmt(num n) {
    if (n == n.roundToDouble()) return n.toInt().toString();
    return n.toString();
  }
}

enum RangeCheck {
  ok,

  /// Outside the normal range: hint only, no message.
  outsideNormal,

  /// Unlikely: saved, with a warning.
  soft,

  /// Impossible: the server refuses it (422).
  hard,
}
