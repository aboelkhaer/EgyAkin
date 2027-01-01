import 'condition_evaluator.dart';
import 'form_models.dart';

/// Where a question stands (spec 2.6/2.7, question-kinds scenario 16).
enum QuestionStatus {
  /// A value, or a state the doctor picked (unknown, declined …).
  answered,

  /// A carried pre-fill not confirmed yet: counts as missing.
  toConfirm,

  /// Required and empty.
  missing,

  /// Optional and empty.
  empty,

  /// Hidden by a condition: never missing.
  notApplicable,
}

QuestionStatus questionStatus(
  FormQuestion q,
  FormAnswer? answer, {
  required bool visible,
}) {
  if (!visible) return QuestionStatus.notApplicable;
  if (answer != null && answer.isPickedState) return QuestionStatus.answered;
  if (answer != null && answer.hasValue) {
    return answer.isCarriedUnconfirmed
        ? QuestionStatus.toConfirm
        : QuestionStatus.answered;
  }
  return q.mandatory ? QuestionStatus.missing : QuestionStatus.empty;
}

/// How far one section is: the same rule in the Data tab, the review and a
/// study's form. A section with nothing entered is never "Complete".
enum SectionProgress {
  notApplicable,

  /// No answer yet, whether or not one is required.
  notStarted,

  /// Some answers, and a required one is still missing or none is required.
  partial,

  /// Every required answer is in, or every question is answered.
  complete,
}

/// Counts for one section row ("Complete / N missing / N to confirm / Not
/// applicable") and for the Data tab chips.
class SectionSummary {
  const SectionSummary({
    required this.visible,
    this.missing = 0,
    this.toConfirm = 0,
    this.aiFilled = 0,
    this.answered = 0,
    this.total = 0,
    this.required = 0,
    this.hasRecords = false,
  });

  final bool visible;
  final int missing;
  final int toConfirm;
  final int aiFilled;
  final int answered;
  final int total;

  /// Questions with a star, answered or not.
  final int required;

  /// Dated records (labs, sessions): their answers are not in the counts.
  final bool hasRecords;

  SectionProgress get progress {
    if (!visible) return SectionProgress.notApplicable;
    if (answered == 0 && toConfirm == 0 && !hasRecords) {
      return SectionProgress.notStarted;
    }
    if (missing > 0 || toConfirm > 0) return SectionProgress.partial;
    return required > 0 || answered == total
        ? SectionProgress.complete
        : SectionProgress.partial;
  }
}

/// Reads statuses for a whole form with the current drafts.
class FormReader {
  FormReader(
    this.form, {
    this.drafts = const {},
    this.activeClassifications = const {},
  }) : evaluator = ConditionEvaluator.forForm(
         form.allQuestions,
         drafts: drafts,
         activeClassifications: activeClassifications,
         sections: form.sections,
       );

  final PatientForm form;
  final Map<String, FormAnswer?> drafts;
  final Set<String> activeClassifications;
  final ConditionEvaluator evaluator;

  FormAnswer? answerOf(FormQuestion q) =>
      drafts.containsKey(q.id) ? drafts[q.id] : q.answer;

  bool sectionVisible(FormSection s) => evaluator.isSectionVisible(s);

  QuestionStatus statusOf(FormQuestion q, {bool sectionVisible = true}) =>
      questionStatus(
        q,
        answerOf(q),
        visible: sectionVisible && evaluator.isQuestionVisible(q.id),
      );

  /// The question whose answer still hides this one: the first in the chain
  /// that is on screen itself. Null when the question is shown, or when no
  /// answer can bring it up (a registry the patient does not have).
  FormQuestion? hiddenBy(String questionId) {
    final questions = {for (final q in form.allQuestions) q.id: q};
    final seen = {questionId};
    var hidden = questionId;
    while (!evaluator.isQuestionVisible(hidden)) {
      final next = [
        for (final c in evaluator.conditionsOf(hidden))
          ?questions[c.dependsOnQuestionId],
      ].where((q) => seen.add(q.id)).firstOrNull;
      if (next == null) return null;
      if (evaluator.isQuestionVisible(next.id)) return next;
      hidden = next.id;
    }
    return null;
  }

  bool isAiFilled(FormQuestion q) => answerOf(q)?.isAiDraft ?? false;

  SectionSummary summaryOf(FormSection s, {bool parentVisible = true}) {
    final visible = parentVisible && sectionVisible(s);
    var missing = 0, toConfirm = 0, ai = 0, answered = 0, total = 0;
    var required = 0;
    var records = false;
    void walk(FormSection section, bool shown) {
      final on = shown && sectionVisible(section);
      if (on && section.instances.isNotEmpty) records = true;
      // A repeating section's questions belong to its records (P3-F1).
      for (final q in section.repeating ? const <FormQuestion>[] : section.questions) {
        // Unknown types (and calculated values) are never typed in here.
        if (!q.isKnownType) continue;
        final st = statusOf(q, sectionVisible: on);
        if (st == QuestionStatus.notApplicable) continue;
        total++;
        if (q.mandatory) required++;
        switch (st) {
          case QuestionStatus.missing:
            // Nothing to ask for where the rest of the section is open.
            if (!q.locked || section.locked) missing++;
          case QuestionStatus.toConfirm:
            toConfirm++;
          case QuestionStatus.answered:
            answered++;
          default:
            break;
        }
        if (isAiFilled(q)) ai++;
      }
      for (final c in section.children) {
        walk(c, on);
      }
    }

    walk(s, parentVisible);
    return SectionSummary(
      visible: visible,
      missing: missing,
      toConfirm: toConfirm,
      aiFilled: ai,
      answered: answered,
      total: total,
      required: required,
      hasRecords: records,
    );
  }
}
