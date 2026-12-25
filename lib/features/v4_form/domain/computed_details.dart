// Extra lines under a calculated value, from the `details` of a computed
// block (P4-L4): KFRE 2- and 5-year risk, the AKI baseline and peak, the
// weight Cockcroft–Gault used. Read by key, so a formula that sends the
// same keys gets the same lines; unknown keys are not shown.

import 'package:intl/intl.dart' as intl;

num? _num(dynamic v) => v is num ? v : num.tryParse('${v ?? ''}');

String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

/// One line: [label] is an English translation key, [value] is shown as
/// it is (numbers, units and dates, left to right) unless [translate].
class ComputedDetail {
  const ComputedDetail(this.label, this.value, {this.translate = false});

  final String label;
  final String value;

  /// [value] is a translation key too (Yes, Lowest in episode).
  final bool translate;

  @override
  bool operator ==(Object other) =>
      other is ComputedDetail &&
      other.label == label &&
      other.value == value &&
      other.translate == translate;

  @override
  int get hashCode => Object.hash(label, value, translate);

  @override
  String toString() => '$label: $value';
}

/// 20.0 → "20"; 2.345 → "2.35"; 37.6 stays.
String formatComputedNumber(num v, {int digits = 2}) {
  if (v == v.truncate()) return '${v.toInt()}';
  var s = v.toStringAsFixed(digits);
  while (s.contains('.') && (s.endsWith('0') || s.endsWith('.'))) {
    s = s.substring(0, s.length - 1);
  }
  return s;
}

/// The published name of a formula ("CKD-EPI 2021") from the server's key,
/// or null when it has none to show: a doctor never reads the key itself.
String? calculationMethod(String? formula) {
  if (formula == null) return null;
  final known = _methods[formula];
  if (known != null) return known;
  // Already words: an older server sends the name itself.
  return RegExp(r'^[a-z0-9]+(_[a-z0-9]+)*$').hasMatch(formula) ? null : formula;
}

const _methods = {
  'aki_stage_kdigo_cr': 'KDIGO',
  'albuminuria_a': 'KDIGO',
  'bmi_for_age_z': 'WHO',
  'bp_percentile': 'AAP 2017',
  'ckd_g_stage': 'KDIGO',
  'crcl_cg': 'Cockcroft–Gault',
  'egfr_cr_2021': 'CKD-EPI 2021',
  'egfr_crcys_2021': 'CKD-EPI 2021',
  'egfr_cys_2012': 'CKD-EPI 2012',
  'egfr_pediatric': 'CKiD U25',
  'height_for_age_z': 'WHO',
  'kfre_4v': 'KFRE',
  'ktv_daugirdas2': 'Daugirdas',
  'mayo_class': 'Mayo',
  'tls_cairo_bishop': 'Cairo–Bishop',
};

/// A stored number as text for display only: at most 2 decimals. Text that
/// is not a plain number stays as it is. The stored value is never changed.
String displayNumber(Object? raw) {
  final t = '${raw ?? ''}';
  final n = num.tryParse(t.trim());
  return n == null || !n.isFinite ? t : formatComputedNumber(n);
}

String _date(dynamic raw) {
  final d = DateTime.tryParse('${raw ?? ''}');
  return d == null ? '' : intl.DateFormat('d MMM yyyy', 'en_US').format(d);
}

/// Translation key for an AKI baseline method, or the server's own text.
String akiBaselineMethodLabel(String method) {
  final m = method.toLowerCase();
  if (m.contains('basal') || m.contains('question')) {
    return 'Basal creatinine';
  }
  if (m == 'lowest_before_peak') return 'Lowest in the year before';
  if (m == 'pre_admission') return 'Stable reading before admission';
  if (m.contains('lowest') || m.contains('min')) return 'Lowest in episode';
  return method.replaceAll('_', ' ');
}

/// The lines for [details] (empty when there is nothing known).
List<ComputedDetail> computedDetails(Map<String, dynamic>? details) {
  final d = details ?? const <String, dynamic>{};
  final out = <ComputedDetail>[];

  // kfre_4v: {risk_2y, risk_5y} in percent.
  final r2 = _num(d['risk_2y']);
  final r5 = _num(d['risk_5y']);
  if (r2 != null) {
    out.add(
      ComputedDetail('2-year risk', '${formatComputedNumber(r2, digits: 1)}%'),
    );
  }
  if (r5 != null) {
    out.add(
      ComputedDetail('5-year risk', '${formatComputedNumber(r5, digits: 1)}%'),
    );
  }

  // kfre_4v also sends the eGFR it used.
  final egfr = _num(d['egfr']);
  if (egfr != null) {
    out.add(ComputedDetail('eGFR used', formatComputedNumber(egfr, digits: 1)));
  }

  // aki_stage_kdigo_cr: {baseline, baseline_method, peak, peak_date,
  // ratio, current, current_date, krt}.
  final baseline = _num(d['baseline']);
  if (baseline != null) {
    out.add(
      ComputedDetail('Baseline creatinine', formatComputedNumber(baseline)),
    );
  }
  final method = _str(d['baseline_method']);
  if (method != null) {
    out.add(
      ComputedDetail(
        'Baseline from',
        akiBaselineMethodLabel(method),
        translate: true,
      ),
    );
  }
  final peak = _num(d['peak']);
  if (peak != null) {
    out.add(
      ComputedDetail(
        'Peak creatinine',
        [
          formatComputedNumber(peak),
          _date(d['peak_date']),
        ].where((s) => s.isNotEmpty).join(' · '),
      ),
    );
  }
  final current = _num(d['current']);
  if (current != null) {
    out.add(
      ComputedDetail(
        'Current creatinine',
        [
          formatComputedNumber(current),
          _date(d['current_date']),
        ].where((s) => s.isNotEmpty).join(' · '),
      ),
    );
  }
  final ratio = _num(d['ratio']);
  if (ratio != null) {
    out.add(
      ComputedDetail(
        'Ratio to baseline',
        '×${formatComputedNumber(ratio, digits: 1)}',
      ),
    );
  }
  if (d['krt'] == true) {
    out.add(const ComputedDetail('Dialysis (KRT)', 'Yes', translate: true));
  }

  // crcl_cg: {weight, weight_date}.
  final weight = _num(d['weight']);
  if (weight != null) {
    out.add(
      ComputedDetail(
        'Weight used',
        [
          '${formatComputedNumber(weight, digits: 1)} kg',
          _date(d['weight_date']),
        ].where((s) => s.isNotEmpty).join(' · '),
      ),
    );
  }
  return out;
}
