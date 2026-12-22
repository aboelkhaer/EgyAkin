import '../../v4_completeness/domain/completeness.dart';

/// One rule alert or value to check, with the episodes it was found in.
class AttentionFinding {
  const AttentionFinding({
    required this.finding,
    required this.episodeIds,
    this.isInsight = false,
  });

  final ReviewWarning finding;

  /// Null stands for a file without an episode.
  final List<String?> episodeIds;

  /// From the review's `insights`: it can be dismissed and has a reference.
  final bool isInsight;

  String? get rule => finding.rule;

  /// The question to open; null when the rule reads no answer of the form.
  String? get questionId => finding.questionIds.firstOrNull;

  int get _rank => switch (finding.severity) {
    'critical' => 0,
    'warning' => 1,
    'info' => 3,
    _ => 2,
  };
}

/// One unanswered core question. [note] is the clinical rule that asks for
/// the same answer, so it is not listed a second time as an alert.
class AttentionMissing {
  const AttentionMissing({
    required this.questionId,
    required this.question,
    required this.sectionId,
    this.episodeId,
    this.note,
  });

  final String questionId;
  final String question;
  final String sectionId;
  final String? episodeId;
  final ReviewWarning? note;

  AttentionMissing withNote(ReviewWarning? note) => AttentionMissing(
    questionId: questionId,
    question: question,
    sectionId: sectionId,
    episodeId: episodeId,
    note: note,
  );
}

/// What needs the doctor's attention on one file, put together from
/// `GET v4/patients/{id}/review`. Nothing is worked out here beyond sorting
/// and leaving out repeats: every text is the server's.
class PatientAttention {
  const PatientAttention({
    this.alerts = const [],
    this.checks = const [],
    this.missing = const [],
    this.missingCount = 0,
  });

  /// Clinical rules, the most severe first.
  final List<AttentionFinding> alerts;

  /// Values outside their limits, answers that contradict each other and
  /// data-quality rules.
  final List<AttentionFinding> checks;

  final List<AttentionMissing> missing;

  /// The server's count, the same as the Completeness card's.
  final int missingCount;

  int get criticalCount => alerts.where((a) => a.finding.isCritical).length;

  bool get isEmpty => alerts.isEmpty && checks.isEmpty && missingCount == 0;

  /// [reports] by episode, the main episode first: what is missing is read
  /// from it alone, as the Completeness card does.
  factory PatientAttention.fromReports(
    List<({String? episodeId, CompletenessReport report})> reports,
  ) {
    if (reports.isEmpty) return const PatientAttention();
    final main = reports.first;
    final missing = [
      for (final s in main.report.sections)
        for (final q in s.missing)
          AttentionMissing(
            questionId: q.questionId,
            question: q.question,
            sectionId: s.sectionId,
            episodeId: main.episodeId,
          ),
    ];
    final alerts = <String, AttentionFinding>{};
    final checks = <String, AttentionFinding>{};

    void add(
      Map<String, AttentionFinding> to,
      ReviewWarning w,
      String? episodeId, {
      required bool isInsight,
    }) {
      final key = w.rule ?? '${w.questionIds.join(',')}|${w.message}';
      final known = to[key];
      to[key] = AttentionFinding(
        finding: known?.finding ?? w,
        episodeIds: {...?known?.episodeIds, episodeId}.toList(),
        isInsight: isInsight,
      );
    }

    for (final (:episodeId, :report) in reports) {
      for (final i in report.insights) {
        if (i.isDataQuality && !i.isCritical) {
          add(checks, i, episodeId, isInsight: true);
        } else if (!_foldIntoMissing(missing, i)) {
          add(alerts, i, episodeId, isInsight: true);
        }
      }
      for (final w in report.warnings) {
        add(w.isCritical ? alerts : checks, w, episodeId, isInsight: false);
      }
    }

    // A plain limit line says less than the data-quality rule on the same
    // answer.
    final explained = {
      for (final f in checks.values)
        if (f.isInsight) ...f.finding.questionIds,
    };
    checks.removeWhere(
      (_, f) => f.rule == null && explained.contains(f.questionId),
    );

    return PatientAttention(
      alerts: _bySeverity(alerts.values),
      checks: _bySeverity(checks.values),
      missing: [
        ...missing.where((m) => m.note != null),
        ...missing.where((m) => m.note == null),
      ],
      missingCount: main.report.missingCount,
    );
  }

  /// A mild "data to complete" rule about questions already listed as
  /// missing goes under the first of them. A warning or a critical one stays
  /// an alert.
  static bool _foldIntoMissing(
    List<AttentionMissing> missing,
    ReviewWarning i,
  ) {
    if (i.kind != 'missing_data' ||
        i.isCritical ||
        i.severity == 'warning' ||
        i.questionIds.isEmpty) {
      return false;
    }
    final ids = {for (final m in missing) m.questionId};
    if (!i.questionIds.every(ids.contains)) return false;
    final at = missing.indexWhere((m) => m.questionId == i.questionIds.first);
    final note = missing[at].note;
    // One line per question; another rule on it stays an alert.
    if (note != null) return note.rule == i.rule;
    missing[at] = missing[at].withNote(i);
    return true;
  }

  /// Critical, warning, review, info; the server's order inside each.
  static List<AttentionFinding> _bySeverity(Iterable<AttentionFinding> all) => [
    for (var rank = 0; rank <= 3; rank++) ...all.where((f) => f._rank == rank),
  ];

  /// Without [rule], once the doctor dismissed it anywhere in the file.
  PatientAttention without(String rule) => PatientAttention(
    alerts: [
      for (final a in alerts)
        if (a.rule != rule) a,
    ],
    checks: [
      for (final c in checks)
        if (!c.isInsight || c.rule != rule) c,
    ],
    missing: [
      for (final m in missing) m.note?.rule == rule ? m.withNote(null) : m,
    ],
    missingCount: missingCount,
  );
}
