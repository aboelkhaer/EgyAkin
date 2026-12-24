// `GET v4/patients/{id}/calculations?episode=` (P4-L4): every active
// calculation for the patient or episode, each with its computed block.
// Shape: `data: [{key, name, name_ar, question_id, section_id, status,
// reason, message, value, unit, formula, version, input_date, inputs,
// details, reference, missing_inputs}]`.

import 'form_models.dart';

String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

class PatientCalculation {
  const PatientCalculation({
    required this.key,
    required this.name,
    required this.value,
    this.nameAr,
    this.questionId,
    this.sectionId,
    this.applies = true,
  });

  /// `egfr_cr_2021`, `kfre_4v`, `aki_stage_kdigo_cr` …
  final String key;
  final String name;
  final String? nameAr;

  /// The computed question in the form, when there is one.
  final String? questionId;
  final String? sectionId;
  final ComputedValue value;

  /// False when it has no place in this file (a dialysis dose for a patient
  /// who is not on dialysis). An older server does not say.
  final bool applies;

  String nameFor(String? language) =>
      language == 'ar' && nameAr != null ? nameAr! : name;

  /// The same value as a read-only computed question, so the form's
  /// calculated field widget can show it.
  FormQuestion asQuestion(String? language) => FormQuestion(
    id: questionId ?? key,
    code: key,
    question: nameFor(language),
    type: FormQuestionType.computed,
    computed: value,
  );

  static PatientCalculation? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final key = _str(raw['key']);
    final value = ComputedValue.fromJson(raw);
    if (key == null || value == null) return null;
    return PatientCalculation(
      key: key,
      name: _str(raw['name']) ?? key,
      nameAr: _str(raw['name_ar']),
      questionId: _str(raw['question_id']),
      sectionId: _str(raw['section_id']),
      value: value,
      applies: raw['applies'] != false,
    );
  }

  /// Leaves out formulas still in medical review, and those that have no
  /// place in this file: nothing to show.
  static List<PatientCalculation> listFromResponse(dynamic body) {
    final data = body is Map ? body['data'] : body;
    if (data is! List) return const [];
    return [
      for (final raw in data)
        if (fromJson(raw) case final c?
            when c.applies && !c.value.pendingReview)
          c,
    ];
  }
}
