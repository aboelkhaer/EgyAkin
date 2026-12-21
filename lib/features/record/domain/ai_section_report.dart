// What the server asks the doctor to look at after a section was filled by
// voice or from a photo (v4 `checks` and `reading_incomplete` of
// ai-form/process-section; AI review, 21 Dec 2026). A value the AI read is
// compared on the server with the question's limits, the patient's saved
// readings and the admission date; what does not fit comes back as
// {question_id, index (of a reading, else null), code}.
//
// The answers travel from the record / upload screen to the form as one map
// keyed by question id; the report rides in the same map under two reserved
// keys, which no question id or label can equal.

import '../../v4_ai_entry/domain/ai_draft.dart' show AiFlag;

/// One doubt about one value.
class AiSectionCheck {
  const AiSectionCheck({required this.code, this.questionId, this.index});

  final String code;
  final String? questionId;

  /// The reading's place in a repeatable question's answer; null for a
  /// single answer.
  final int? index;

  static AiSectionCheck? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final code = raw['code']?.toString().trim() ?? '';
    if (code.isEmpty) return null;
    final index = raw['index'];
    return AiSectionCheck(
      code: code,
      questionId: raw['question_id']?.toString(),
      index: index is int ? index : int.tryParse('${index ?? ''}'),
    );
  }

  /// The line shown for this doubt (an English key for `context.tr`); null
  /// for a code this app does not know.
  String? get message => code == AiFlag.undated
      // The section form needs a date on every reading, so the server put
      // the time of the request there.
      ? "No date was written for this reading. Today's date was used: set the right one."
      : AiFlag.message(code);
}

class AiSectionReport {
  const AiSectionReport({this.checks = const [], this.incomplete = false});

  static const checksKey = '__ai_checks';
  static const incompleteKey = '__ai_reading_incomplete';

  final List<AiSectionCheck> checks;

  /// A photo or PDF was not read to its end.
  final bool incomplete;

  /// The checks this app can explain.
  List<AiSectionCheck> get shown => [
    for (final c in checks)
      if (c.message != null) c,
  ];

  bool get isEmpty => shown.isEmpty && !incomplete;

  /// [answers] with the report under the reserved keys (left as it is when
  /// the server sent none).
  static Map<String, dynamic> attach(
    Map<String, dynamic> answers, {
    List<dynamic>? checks,
    bool? incomplete,
  }) {
    if (checks != null && checks.isNotEmpty) answers[checksKey] = checks;
    if (incomplete == true) answers[incompleteKey] = true;
    return answers;
  }

  /// The report carried in [answers].
  static AiSectionReport of(Map<dynamic, dynamic> answers) {
    final raw = answers[checksKey];
    return AiSectionReport(
      checks: raw is List
          ? raw
                .map(AiSectionCheck.fromJson)
                .whereType<AiSectionCheck>()
                .toList()
          : const [],
      incomplete: answers[incompleteKey] == true,
    );
  }

  /// The value a check is about, as the answers hold it: the reading's value
  /// for a repeatable question, else the answer.
  static String? valueOf(Map<dynamic, dynamic> answers, AiSectionCheck check) {
    final answer = answers[check.questionId];
    if (answer is List && check.index != null) {
      if (check.index! < 0 || check.index! >= answer.length) return null;
      final reading = answer[check.index!];
      final value = reading is Map ? reading['value'] : reading;
      return value?.toString();
    }
    if (answer is String || answer is num) return '$answer';
    return null;
  }
}
