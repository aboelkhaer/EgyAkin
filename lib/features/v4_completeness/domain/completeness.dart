// Shapes of `GET v4/patients/{id}/completeness` (P1-L5) and
// `GET v4/patients/{id}/review` (P1-L6), as assumed until they land.

class MissingQuestion {
  const MissingQuestion({required this.questionId, required this.question});

  final String questionId;
  final String question;

  static MissingQuestion? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = raw['question_id']?.toString();
    if (id == null || id.isEmpty) return null;
    return MissingQuestion(
      questionId: id,
      question: (raw['question'] ?? '').toString(),
    );
  }
}

class SectionMissing {
  const SectionMissing({
    required this.sectionId,
    required this.name,
    required this.missing,
  });

  final String sectionId;
  final String name;
  final List<MissingQuestion> missing;

  static SectionMissing? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = raw['section_id']?.toString();
    if (id == null || id.isEmpty) return null;
    final missing = raw['missing'];
    return SectionMissing(
      sectionId: id,
      name: (raw['name'] ?? '').toString(),
      missing: missing is List
          ? missing
                .map(MissingQuestion.fromJson)
                .whereType<MissingQuestion>()
                .toList()
          : const [],
    );
  }
}

/// Why an alert is hidden: who dismissed it, when and the reason.
class AlertDismissal {
  const AlertDismissal({this.reason, this.note, this.by, this.at});

  /// `not_relevant`, `already_done`, `rule_looks_wrong` or `other`.
  final String? reason;
  final String? note;
  final String? by;
  final DateTime? at;

  static AlertDismissal? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    return AlertDismissal(
      reason: ReviewWarning._s(raw['reason']),
      note: ReviewWarning._s(raw['note']),
      by: ReviewWarning._s(raw['by']),
      at: DateTime.tryParse('${raw['at']}')?.toLocal(),
    );
  }
}

/// One thing a discharge after AKI has to say, and whether the file has it.
class DischargePoint {
  const DischargePoint({
    required this.label,
    this.value,
    this.hint,
    this.done = false,
    this.questionId,
    this.sectionId,
  });

  final String label;
  final String? value;
  final String? hint;
  final bool done;
  final String? questionId;
  final String? sectionId;

  static DischargePoint? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final label = ReviewWarning._s(raw['label']);
    if (label == null) return null;
    return DischargePoint(
      label: label,
      value: ReviewWarning._s(raw['value']),
      hint: ReviewWarning._s(raw['hint']),
      done: raw['done'] == true,
      questionId: ReviewWarning._s(raw['question_id']),
      sectionId: ReviewWarning._s(raw['section_id']),
    );
  }
}

/// A rule finding (kind inconsistent) or an out-of-range value. Never
/// blocks submit.
class ReviewWarning {
  const ReviewWarning({
    required this.message,
    this.questionIds = const [],
    this.sectionId,
    this.ruleKey,
    this.severity,
    this.ruleId,
    this.version,
    this.kind,
    this.referenceText,
    this.referenceUrl,
    this.title,
    this.notes = const [],
    this.also = const [],
    this.medicineIds = const [],
    this.dismissal,
  });

  /// A few words with the patient's own value ("Potassium 6.6 · 23 Dec");
  /// [message] is the whole text.
  final String? title;

  /// Lines the card adds (a haemolysed sample, a very high value).
  final List<String> notes;

  /// Other rules about the same finding, told on this one card.
  final List<String> also;

  /// The medicines of the list it is about; 0 is the one being added.
  final List<int> medicineIds;

  /// Set on an alert a doctor dismissed.
  final AlertDismissal? dismissal;

  /// What a row shows.
  String get headline => title ?? message;

  /// Something more to read than [headline].
  bool get hasMore =>
      (title != null && title != message) || notes.isNotEmpty || also.isNotEmpty;

  /// Insights (P4-L6): the rule's id and version, its kind and reference.
  final String? ruleId;
  final String? version;
  final String? kind;
  final String? referenceText;
  final String? referenceUrl;

  /// What dismiss sends: the rule key, else its id.
  String? get rule => ruleKey ?? ruleId;

  bool get hasReference => referenceText != null || referenceUrl != null;

  /// `info`, `review`, `warning` or `critical` (rules); null for
  /// out-of-range values.
  final String? severity;

  bool get isInfo => severity == 'info';

  bool get isCritical => severity == 'critical';

  /// A finding about the entered data (a unit, a typing slip), not about the
  /// patient.
  bool get isDataQuality => kind == 'data_quality';

  /// Critical items first; the rest keep the server's order.
  static List<ReviewWarning> criticalFirst(Iterable<ReviewWarning> items) => [
    ...items.where((i) => i.isCritical),
    ...items.where((i) => !i.isCritical),
  ];

  /// The same alert, dismissed on this screen a moment ago.
  ReviewWarning dismissedWith(AlertDismissal why) => ReviewWarning(
    message: message,
    questionIds: questionIds,
    sectionId: sectionId,
    ruleKey: ruleKey,
    severity: severity,
    ruleId: ruleId,
    version: version,
    kind: kind,
    referenceText: referenceText,
    referenceUrl: referenceUrl,
    title: title,
    notes: notes,
    also: also,
    medicineIds: medicineIds,
    dismissal: why,
  );

  final String message;
  final List<String> questionIds;
  final String? sectionId;
  final String? ruleKey;

  static ReviewWarning? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final message = raw['message']?.toString();
    if (message == null || message.isEmpty) return null;
    final ids = raw['question_ids'];
    final single = raw['question_id']?.toString();
    return ReviewWarning(
      message: message,
      questionIds: ids is List
          ? ids.map((e) => e.toString()).toList()
          : [if (single != null) single],
      sectionId: raw['section_id']?.toString(),
      ruleKey: _s(raw['rule_key']) ?? _s(raw['rule']),
      severity: raw['severity']?.toString(),
      ruleId: _s(raw['rule_id']),
      version: _s(raw['rule_version']) ?? _s(raw['version']),
      kind: _s(raw['kind']),
      referenceText: _s(raw['reference_text']),
      referenceUrl: _s(raw['reference_url']),
      title: _s(raw['title']),
      notes: _strings(raw['notes']),
      also: raw['also'] is List
          ? [
              for (final a in raw['also'] as List)
                if (a is Map) ?_s(a['message']),
            ]
          : const [],
      medicineIds: raw['medicine_ids'] is List
          ? [
              for (final id in raw['medicine_ids'] as List)
                ?int.tryParse('$id'),
            ]
          : const [],
      dismissal: AlertDismissal.fromJson(raw['dismissed']),
    );
  }

  static List<String> _strings(dynamic raw) =>
      raw is List ? [for (final v in raw) ?_s(v)] : const [];

  static String? _s(dynamic v) {
    final s = v?.toString().trim();
    return s == null || s.isEmpty ? null : s;
  }
}

class CompletenessReport {
  const CompletenessReport({
    required this.percent,
    this.minimumComplete,
    this.followUpDate,
    this.followUpDue = false,
    int? missingCount,
    this.sections = const [],
    this.warnings = const [],
    this.insights = const [],
    this.dismissed = const [],
    this.afterDischarge = const [],
    this.dischargePoints = const [],
  }) : _missingCount = missingCount;

  final int percent;
  final bool? minimumComplete;
  final DateTime? followUpDate;

  /// From 7 days before [followUpDate] until the follow-up is entered.
  final bool followUpDue;

  final int? _missingCount;

  /// Only sections with something missing.
  final List<SectionMissing> sections;

  /// Review only: rule findings and out-of-range values.
  final List<ReviewWarning> warnings;

  /// Review only: open insights (Phase 4 rules). The doctor decides; they
  /// never count as issues.
  final List<ReviewWarning> insights;

  /// Review only: alerts a doctor dismissed that would show without it.
  final List<ReviewWarning> dismissed;

  /// Required answers that wait for the discharge: never counted as missing.
  final List<SectionMissing> afterDischarge;

  /// Review only: what a discharge after AKI has to say; empty for others.
  final List<DischargePoint> dischargePoints;

  int get afterDischargeCount =>
      afterDischarge.fold(0, (sum, s) => sum + s.missing.length);

  /// "7 points to look at": everything but the missing answers.
  int get pointsCount => warnings.length + insights.length;

  /// The server's count when sent, else counted from [sections].
  int get missingCount =>
      _missingCount ?? sections.fold(0, (sum, s) => sum + s.missing.length);

  /// After the submit: only what can still be answered, [open] being the
  /// questions the form still takes.
  CompletenessReport onlyOpen(Set<String> open) {
    final left = [
      for (final s in sections)
        SectionMissing(
          sectionId: s.sectionId,
          name: s.name,
          missing: [
            for (final q in s.missing)
              if (open.contains(q.questionId)) q,
          ],
        ),
    ].where((s) => s.missing.isNotEmpty).toList();
    return CompletenessReport(
      percent: percent,
      minimumComplete: minimumComplete,
      followUpDate: followUpDate,
      followUpDue: followUpDue,
      sections: left,
      warnings: warnings,
      insights: insights,
      dismissed: dismissed,
      afterDischarge: afterDischarge,
      dischargePoints: dischargePoints,
    );
  }

  /// A required answer is missing. A point to look at is not one.
  bool get hasMissing => missingCount > 0;

  MissingQuestion? get firstMissing {
    for (final s in sections) {
      if (s.missing.isNotEmpty) return s.missing.first;
    }
    return null;
  }

  factory CompletenessReport.fromResponse(dynamic body) {
    final data = body is Map ? body['data'] : null;
    // Never an empty report: that would read as nothing missing.
    if (data is! Map) throw const FormatException('completeness: no data');
    final sections = data['sections'];
    final warnings = [
      ...(data['warnings'] is List ? data['warnings'] as List : const []),
      ...(data['out_of_range'] is List
          ? data['out_of_range'] as List
          : const []),
    ];
    final percent = num.tryParse('${data['percent']}')?.round() ?? 0;
    List<T> list<T extends Object>(String key, T? Function(dynamic) parse) =>
        data[key] is List
        ? (data[key] as List).map(parse).whereType<T>().toList()
        : const [];
    return CompletenessReport(
      percent: percent.clamp(0, 100),
      minimumComplete: data['minimum_complete'] is bool
          ? data['minimum_complete'] as bool
          : null,
      followUpDate: DateTime.tryParse('${data['follow_up_date']}'),
      followUpDue: data['follow_up_due'] == true,
      missingCount: int.tryParse('${data['missing_count']}'),
      sections: sections is List
          ? sections
                .map(SectionMissing.fromJson)
                .whereType<SectionMissing>()
                .where((s) => s.missing.isNotEmpty)
                .toList()
          : const [],
      warnings: warnings
          .map(ReviewWarning.fromJson)
          .whereType<ReviewWarning>()
          .toList(),
      insights: list('insights', ReviewWarning.fromJson),
      dismissed: list('dismissed', ReviewWarning.fromJson),
      afterDischarge: list(
        'after_discharge',
        SectionMissing.fromJson,
      ).where((s) => s.missing.isNotEmpty).toList(),
      dischargePoints: list('discharge_points', DischargePoint.fromJson),
    );
  }
}
