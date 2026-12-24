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
  });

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
    );
  }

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
    );
  }

  bool get hasIssues => missingCount > 0 || warnings.isNotEmpty;

  MissingQuestion? get firstMissing {
    for (final s in sections) {
      if (s.missing.isNotEmpty) return s.missing.first;
    }
    return null;
  }

  factory CompletenessReport.fromResponse(dynamic body) {
    final data = body is Map ? body['data'] : null;
    if (data is! Map) return const CompletenessReport(percent: 0);
    final sections = data['sections'];
    final warnings = [
      ...(data['warnings'] is List ? data['warnings'] as List : const []),
      ...(data['out_of_range'] is List
          ? data['out_of_range'] as List
          : const []),
    ];
    final percent = num.tryParse('${data['percent']}')?.round() ?? 0;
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
      insights: data['insights'] is List
          ? (data['insights'] as List)
                .map(ReviewWarning.fromJson)
                .whereType<ReviewWarning>()
                .toList()
          : const [],
    );
  }
}
