// The built form of one episode: `GET v4/patients/{id}/form?episode=`
// (P2-L8 contract, test/fixtures/api/v4/contract/patient-form.json).
// Ids are kept as strings; every key is read tolerantly.

import '../../v4_completeness/domain/all_normal.dart';
import 'computed_details.dart';
import 'number_range.dart';

num? _num(dynamic v) => v is num ? v : num.tryParse('${v ?? ''}');

String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

DateTime? _date(dynamic v) => DateTime.tryParse('${v ?? ''}');

List<T> _list<T>(dynamic raw, T? Function(dynamic) read) =>
    raw is List ? raw.map(read).whereType<T>().toList() : <T>[];

/// Question types this app version can answer. Anything else is shown as a
/// read-only "Update the app to answer this" row.
abstract final class FormQuestionType {
  static const select = 'select';
  static const multiple = 'multiple';
  static const string = 'string';
  static const double_ = 'double';
  static const date = 'date';
  static const repeatable = 'repeatable';
  static const lookup = 'lookup';
  static const files = 'files';
  static const computed = 'computed';

  static const known = {
    select,
    multiple,
    string,
    double_,
    date,
    repeatable,
    lookup,
    files,
  };
}

/// Answer states (`answers.state`). Any stored state counts as answered.
abstract final class AnswerState {
  static const answered = 'answered';
  static const unknown = 'unknown';
  static const notAssessed = 'not_assessed';
  static const notApplicable = 'not_applicable';
  static const declined = 'declined';

  /// The four the doctor may pick ("Other answer" pill).
  static const picks = [unknown, notAssessed, notApplicable, declined];

  static String label(String state) => switch (state) {
    unknown => 'Unknown',
    notAssessed => 'Not assessed',
    notApplicable => 'Not applicable',
    declined => 'Declined to answer',
    _ => state,
  };
}

/// Identity questions (Name, National ID, Phone, Email). The server masks
/// them for non-owners; the app never sends them for a non-owner.
abstract final class IdentityQuestions {
  static const ids = {'1', '4', '5', '6'};
}

/// Question kinds (`questions.scope`).
abstract final class QuestionScope {
  static const fixed = 'fixed';
  static const carried = 'carried';
  static const newEach = 'new';
  static const studyVisit = 'study_visit';
}

class FormAnswer {
  const FormAnswer({
    this.value,
    this.other,
    this.state = AnswerState.answered,
    this.source,
    this.confirmed = true,
    this.carriedFromEpisodeId,
    this.updatedAt,
  });

  /// String, list of strings (multiple), or list of `{timestamp, value}`
  /// readings (repeatable).
  final Object? value;
  final String? other;
  final String state;

  /// manual | ai_draft | … ("AI" tag while `ai_draft`).
  final String? source;

  /// False for a carried pre-fill not yet confirmed (counts as missing).
  final bool confirmed;
  final String? carriedFromEpisodeId;
  final DateTime? updatedAt;

  bool get isPickedState => state != AnswerState.answered;
  bool get isAiDraft => source == 'ai_draft';
  bool get isCarriedUnconfirmed => !confirmed && carriedFromEpisodeId != null;

  bool get hasValue => !FormValues.isEmpty(value);

  static FormAnswer? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    return FormAnswer(
      value: raw['value'],
      other: _str(raw['other']),
      state: _str(raw['state']) ?? AnswerState.answered,
      source: _str(raw['source']),
      confirmed: raw['confirmed'] != false,
      carriedFromEpisodeId: _str(raw['carried_from_episode_id']),
      updatedAt: _date(raw['updated_at']),
    );
  }

  /// What a save sends for [answer] (null clears it). A choice question
  /// always says what its "Other" text is now, null included: the server
  /// keeps the stored text when the key is left out.
  static Map<String, dynamic> saveBody(
    FormQuestion? question,
    FormAnswer? answer,
  ) {
    if (answer == null) return {'value': null};
    final isChoice =
        question?.type == FormQuestionType.select ||
        question?.type == FormQuestionType.multiple;
    if (answer.isPickedState) {
      return {'state': answer.state, if (isChoice) 'other': null};
    }
    return {
      'value': answer.value,
      if (isChoice || answer.other != null) 'other': answer.other,
    };
  }

  FormAnswer copyWith({
    Object? value = _keep,
    Object? other = _keep,
    String? state,
    Object? source = _keep,
    bool? confirmed,
  }) => FormAnswer(
    value: identical(value, _keep) ? this.value : value,
    other: identical(other, _keep) ? this.other : other as String?,
    state: state ?? this.state,
    source: identical(source, _keep) ? this.source : source as String?,
    confirmed: confirmed ?? this.confirmed,
    carriedFromEpisodeId: carriedFromEpisodeId,
    updatedAt: updatedAt,
  );
}

const _keep = Object();

/// One "show if" row. Rows with the same [group] are AND; groups are OR.
class FormCondition {
  const FormCondition({
    required this.group,
    required this.operator,
    this.dependsOnQuestionId,
    this.value,
  });

  final int group;

  /// equals | in | not_in | gt | lt | answered | not_answered |
  /// has_classification
  final String operator;
  final String? dependsOnQuestionId;
  final Object? value;

  static FormCondition? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final op = _str(raw['operator']);
    if (op == null) return null;
    return FormCondition(
      group: _num(raw['group'])?.toInt() ?? 0,
      operator: op,
      dependsOnQuestionId: _str(raw['depends_on_question_id']),
      value: raw['value'],
    );
  }
}

class UnitOption {
  const UnitOption({required this.unit, this.factor = 1, this.isMain = false});

  final String unit;
  final num factor;
  final bool isMain;

  static UnitOption? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final unit = _str(raw['unit']);
    if (unit == null) return null;
    return UnitOption(
      unit: unit,
      factor: _num(raw['factor']) ?? 1,
      isMain: raw['is_main'] == true,
    );
  }
}

class FormQuestion {
  const FormQuestion({
    required this.id,
    required this.question,
    required this.type,
    this.code,
    this.keyboardType,
    this.inputFormat,
    this.values = const [],
    this.dictionaryKey,
    this.unit,
    this.units = const [],
    this.range = const NumberRange(),
    this.mandatory = false,
    this.isCore = false,
    this.normalValue,
    this.scope = QuestionScope.newEach,
    this.allowedStates = const [],
    this.conditions = const [],
    this.answer,
    this.computed,
  });

  final String id;
  final String? code;
  final String question;
  final String type;
  final String? keyboardType;
  final String? inputFormat;
  final List<String> values;
  final String? dictionaryKey;
  final String? unit;
  final List<UnitOption> units;
  final NumberRange range;
  final bool mandatory;
  final bool isCore;
  final String? normalValue;
  final String scope;
  final List<String> allowedStates;
  final List<FormCondition> conditions;
  final FormAnswer? answer;

  /// Set for `type: computed` (never editable).
  final ComputedValue? computed;

  bool get isComputed => type == FormQuestionType.computed;

  bool get isKnownType => FormQuestionType.known.contains(type);

  /// A plain number question (string or double typed as a number).
  bool get isNumber =>
      type == FormQuestionType.double_ ||
      (type == FormQuestionType.string && keyboardType == 'number');

  FormQuestion withAnswer(FormAnswer? answer) => FormQuestion(
    id: id,
    question: question,
    type: type,
    code: code,
    keyboardType: keyboardType,
    inputFormat: inputFormat,
    values: values,
    dictionaryKey: dictionaryKey,
    unit: unit,
    units: units,
    range: range,
    mandatory: mandatory,
    isCore: isCore,
    normalValue: normalValue,
    scope: scope,
    allowedStates: allowedStates,
    conditions: conditions,
    answer: answer,
    computed: computed,
  );

  /// The same question for its value only (no "unknown", "declined" …).
  FormQuestion withoutStates() => FormQuestion(
    id: id,
    question: question,
    type: type,
    code: code,
    keyboardType: keyboardType,
    inputFormat: inputFormat,
    values: values,
    dictionaryKey: dictionaryKey,
    unit: unit,
    units: units,
    range: range,
    mandatory: mandatory,
    isCore: isCore,
    normalValue: normalValue,
    scope: scope,
    conditions: conditions,
    answer: answer,
    computed: computed,
  );

  NormalValueQuestion get normalValueQuestion =>
      NormalValueQuestion(questionId: id, normalValue: normalValue);

  static FormQuestion? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final text = _str(raw['question']);
    if (id == null || text == null) return null;
    return FormQuestion(
      id: id,
      code: _str(raw['code']),
      question: text,
      type: _str(raw['type']) ?? '',
      keyboardType: _str(raw['keyboard_type']),
      inputFormat: _str(raw['input_format']),
      values: _list(raw['values'], _str),
      dictionaryKey: _str(raw['dictionary_key']),
      unit: _str(raw['unit']),
      units: _list(raw['units'], UnitOption.fromJson),
      range: NumberRange(
        unit: _str(raw['unit']),
        refMin: _num(raw['ref_min']),
        refMax: _num(raw['ref_max']),
        warnMin: _num(raw['warn_min']),
        warnMax: _num(raw['warn_max']),
        hardMin: _num(raw['hard_min']),
        hardMax: _num(raw['hard_max']),
      ),
      mandatory: raw['mandatory'] == true,
      isCore: raw['is_core'] == true,
      normalValue: _str(raw['normal_value']),
      scope: _str(raw['scope']) ?? QuestionScope.newEach,
      allowedStates: _list(raw['allowed_states'], _str),
      conditions: _list(raw['conditions'], FormCondition.fromJson),
      answer: FormAnswer.fromJson(raw['answer']),
      computed: ComputedValue.fromJson(raw['computed']),
    );
  }
}

/// What a computed question needs before it can be calculated.
class MissingInput {
  const MissingInput({
    required this.label,
    this.questionId,
    this.sectionId,
    this.code,
  });

  /// Null when the input is not a question of the bank (no "Go to field").
  final String? questionId;
  final String label;

  /// Null when the input is not in this form.
  final String? sectionId;
  final String? code;

  bool get canGoTo => questionId != null;

  static MissingInput? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['question_id']);
    final code = _str(raw['code']);
    final label = _str(raw['label']) ?? _str(raw['question']) ?? code ?? id;
    if (label == null) return null;
    return MissingInput(
      questionId: id,
      label: label,
      sectionId: _str(raw['section_id']),
      code: code,
    );
  }
}

/// One input used by a calculation (info sheet).
class ComputedInput {
  const ComputedInput({required this.label, this.value, this.date});

  final String label;
  final String? value;
  final DateTime? date;

  static ComputedInput? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final label = _str(raw['label']);
    if (label == null) return null;
    return ComputedInput(
      label: label,
      value: _str(raw['value']),
      date: _date(raw['date']),
    );
  }
}

/// A calculated value (`questions[].computed`, P3-L3, assumed shape):
/// `{status: ok|not_calculable, value, unit, formula, version, input_date,
/// inputs:[{label,value,date}], reference, missing_inputs:[{question_id,
/// label, section_id}]}`. P4-L4 adds `message` (the server's own line for
/// the reason, in the doctor's language), the reason `pending_review` and
/// `details` (KFRE risks, AKI baseline and peak, CrCl weight).
class ComputedValue {
  const ComputedValue({
    this.calculable = false,
    this.value,
    this.unit,
    this.formula,
    this.version,
    this.inputDate,
    this.inputs = const [],
    this.reference,
    this.missingInputs = const [],
    this.reason,
    this.isBool = false,
    this.message,
    this.details = const {},
  });

  final bool calculable;

  /// The server's line for [reason] ("Waiting for medical review.").
  final String? message;

  /// Secondary outputs; shown through [detailLines].
  final Map<String, dynamic> details;

  /// The formula is waiting for the medical reviewer (P4-L4).
  bool get pendingReview => reason == 'pending_review';

  List<ComputedDetail> get detailLines => computedDetails(details);

  /// Why it can't be calculated: missing_inputs, invalid_inputs,
  /// not_available (P3-L3), or null.
  final String? reason;

  /// A yes/no result (e.g. ckd_chronicity): [value] is "Yes" or "No".
  final bool isBool;
  final String? value;
  final String? unit;
  final String? formula;
  final String? version;
  final DateTime? inputDate;
  final List<ComputedInput> inputs;
  final String? reference;
  final List<MissingInput> missingInputs;

  static ComputedValue? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final rawValue = raw['value'];
    final isBool = rawValue is bool;
    final value = isBool
        ? (rawValue ? 'Yes' : 'No')
        // 20.0 → "20"; 37.6 stays.
        : rawValue is num && rawValue == rawValue.truncate()
        ? '${rawValue.toInt()}'
        : _str(rawValue);
    return ComputedValue(
      calculable: raw['status'] == 'ok' && value != null,
      value: value,
      isBool: isBool,
      reason: _str(raw['reason']),
      message: _str(raw['message']),
      details: raw['details'] is Map
          ? Map<String, dynamic>.from(raw['details'] as Map)
          : const {},
      unit: _str(raw['unit']),
      formula: _str(raw['formula']),
      version: _str(raw['version']),
      inputDate: _date(raw['input_date']),
      inputs: _list(raw['inputs'], ComputedInput.fromJson),
      reference: _str(raw['reference']),
      missingInputs: _list(raw['missing_inputs'], MissingInput.fromJson),
    );
  }
}

class SectionInstance {
  const SectionInstance({required this.id, this.occurredAt, this.sort = 0});

  final String id;
  final DateTime? occurredAt;
  final int sort;

  static SectionInstance? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    if (id == null) return null;
    return SectionInstance(
      id: id,
      occurredAt: _date(raw['occurred_at']),
      sort: _num(raw['sort'])?.toInt() ?? 0,
    );
  }
}

class FormSection {
  const FormSection({
    required this.id,
    required this.name,
    this.key,
    this.nameAr,
    this.sort = 0,
    this.scopeDefault,
    this.repeating = false,
    this.instanceLabel,
    this.allowAllNormal = false,
    this.locked = false,
    this.hasUnconfirmed = false,
    this.instances = const [],
    this.questions = const [],
    this.children = const [],
    this.conditions = const [],
  });

  final String id;
  final String? key;
  final String name;
  final String? nameAr;
  final int sort;

  /// patient (or fixed): asked once per patient; episode: per episode.
  final String? scopeDefault;
  final bool repeating;
  final String? instanceLabel;
  final bool allowAllNormal;
  final bool locked;
  final bool hasUnconfirmed;
  final List<SectionInstance> instances;
  final List<FormQuestion> questions;
  final List<FormSection> children;

  /// Section-level "show if" (`target_type = section`). Assumed to come as
  /// `conditions` on the section, same shape as a question's.
  final List<FormCondition> conditions;

  bool get isPatientLevel =>
      scopeDefault == 'patient' || scopeDefault == QuestionScope.fixed;

  String nameFor(String languageCode) =>
      languageCode == 'ar' && nameAr != null ? nameAr! : name;

  /// This section's questions and every child section's, in order.
  Iterable<FormQuestion> get allQuestions sync* {
    yield* questions;
    for (final c in children) {
      yield* c.allQuestions;
    }
  }

  /// The same section with these answers in place of the loaded ones.
  FormSection withAnswers(Map<String, FormAnswer?> answers) => FormSection(
    id: id,
    name: name,
    key: key,
    nameAr: nameAr,
    sort: sort,
    scopeDefault: scopeDefault,
    repeating: repeating,
    instanceLabel: instanceLabel,
    allowAllNormal: allowAllNormal,
    locked: locked,
    hasUnconfirmed: hasUnconfirmed,
    instances: instances,
    questions: [
      for (final q in questions)
        answers.containsKey(q.id) ? q.withAnswer(answers[q.id]) : q,
    ],
    children: [for (final c in children) c.withAnswers(answers)],
    conditions: conditions,
  );

  static FormSection? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final name = _str(raw['name']);
    if (id == null || name == null) return null;
    return FormSection(
      id: id,
      key: _str(raw['key']),
      name: name,
      nameAr: _str(raw['name_ar']),
      sort: _num(raw['sort'])?.toInt() ?? 0,
      scopeDefault: _str(raw['scope_default']),
      repeating: raw['repeating'] == true,
      instanceLabel: _str(raw['instance_label']),
      allowAllNormal: raw['allow_all_normal'] == true,
      locked: raw['locked'] == true,
      hasUnconfirmed: raw['has_unconfirmed'] == true,
      instances: _list(raw['instances'], SectionInstance.fromJson),
      questions: _list(raw['questions'], FormQuestion.fromJson),
      children: _list(raw['children'], fromJson),
      conditions: _list(raw['conditions'], FormCondition.fromJson),
    );
  }
}

class FormCompleteness {
  const FormCompleteness({
    this.percent,
    this.missingCount,
    this.minimumComplete,
  });

  final int? percent;
  final int? missingCount;
  final bool? minimumComplete;

  static FormCompleteness? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    return FormCompleteness(
      percent: _num(raw['percent'])?.floor().clamp(0, 100),
      missingCount: _num(raw['missing_count'])?.toInt(),
      minimumComplete: raw['minimum_complete'] is bool
          ? raw['minimum_complete']
          : null,
    );
  }
}

class PatientForm {
  const PatientForm({
    required this.patientId,
    this.episodeId,
    this.completeness,
    this.sections = const [],
  });

  final String patientId;
  final String? episodeId;
  final FormCompleteness? completeness;
  final List<FormSection> sections;

  /// Every section, children included, depth first.
  Iterable<FormSection> get allSections sync* {
    Iterable<FormSection> walk(List<FormSection> list) sync* {
      for (final s in list) {
        yield s;
        yield* walk(s.children);
      }
    }

    yield* walk(sections);
  }

  Iterable<FormQuestion> get allQuestions sync* {
    for (final s in sections) {
      yield* s.allQuestions;
    }
  }

  /// The form with these answers in place of the loaded ones (saved, but the
  /// form could not be read again).
  PatientForm withAnswers(Map<String, FormAnswer?> answers) => PatientForm(
    patientId: patientId,
    episodeId: episodeId,
    completeness: completeness,
    sections: [for (final s in sections) s.withAnswers(answers)],
  );

  static PatientForm fromResponse(dynamic body) {
    final raw = body is Map ? body['data'] : null;
    if (raw is! Map) {
      throw const FormatException('form: no data');
    }
    final sections = _list(raw['sections'], FormSection.fromJson)
      ..sort((a, b) => a.sort.compareTo(b.sort));
    return PatientForm(
      patientId: _str(raw['patient_id']) ?? '',
      episodeId: _str(raw['episode_id']),
      completeness: FormCompleteness.fromJson(raw['completeness']),
      sections: sections,
    );
  }
}

/// Helpers for answer values of any type.
abstract final class FormValues {
  static bool isEmpty(Object? v) {
    if (v == null) return true;
    if (v is String) return v.trim().isEmpty;
    if (v is List) return v.isEmpty;
    if (v is Map) return v.isEmpty;
    return false;
  }

  /// Every option/text the value holds (a multiple answer has several).
  static List<String> texts(Object? v) {
    if (v == null) return const [];
    if (v is List) {
      return [
        for (final e in v)
          if (e is Map)
            ?_str(e['value'])
          else
            ?_str(e),
      ];
    }
    final s = _str(v);
    return s == null ? const [] : [s];
  }

  /// The number a value stands for: the latest reading of a repeatable
  /// answer, else the value itself.
  static num? number(Object? v) {
    if (v is List) {
      Map? latest;
      for (final e in v) {
        if (e is! Map) continue;
        final t = _date(e['timestamp']);
        final lt = latest == null ? null : _date(latest['timestamp']);
        if (latest == null || (t != null && (lt == null || t.isAfter(lt)))) {
          latest = e;
        }
      }
      if (latest != null) return _num('${latest['value']}'.replaceAll(',', '.'));
      return null;
    }
    if (v is num) return v;
    return _num(_str(v)?.replaceAll(',', '.'));
  }
}

/// A soft range warning from a save (the value was kept).
class AnswerWarning {
  const AnswerWarning({required this.questionId, required this.message});

  final String questionId;
  final String message;

  static AnswerWarning? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['question_id']);
    final message = _str(raw['message']);
    if (id == null || message == null) return null;
    return AnswerWarning(questionId: id, message: message);
  }
}

/// One answer the server wrote (or cleared). `episode_id` is left out: it is
/// the episode that owns the answer, not always the one that was sent.
typedef SavedAnswer = ({String questionId, String? instanceId});

/// Under a question whose answer the server left out of a save (it does not
/// show the question for this patient). Translated where it is shown.
const answerNotSavedMessage =
    'Not saved: this question does not apply to this case now.';

/// `PUT v4/patients/{id}/answers` (P2-L10).
class AnswersSaveResult {
  const AnswersSaveResult({
    this.saved,
    this.warnings = const [],
    this.percent,
    this.missingCount,
    this.joinedAs,
  });

  /// What was written; null when the response does not say.
  final Set<SavedAnswer>? saved;

  /// Whether the server wrote this batch item (it silently leaves out what
  /// its form does not show).
  bool wrote(Map<String, dynamic> item) =>
      saved?.contains((
        questionId: '${item['question_id']}',
        instanceId: _str(item['instance_id']),
      )) ??
      true;

  final List<AnswerWarning> warnings;
  final int? percent;
  final int? missingCount;

  /// "contributor" when this save made the doctor a contributor.
  final String? joinedAs;

  factory AnswersSaveResult.fromResponse(dynamic body) {
    final data = body is Map ? body['data'] : null;
    if (data is! Map) return const AnswersSaveResult();
    final completeness = data['completeness'];
    final saved = data['saved'];
    return AnswersSaveResult(
      saved: saved is List
          ? {
              for (final s in saved)
                if (s is Map)
                  (
                    questionId: '${s['question_id']}',
                    instanceId: _str(s['instance_id']),
                  ),
            }
          : null,
      warnings: _list(data['warnings'], AnswerWarning.fromJson),
      percent: completeness is Map
          ? _num(completeness['percent'])?.toInt()
          : null,
      missingCount: completeness is Map
          ? _num(completeness['missing_count'])?.toInt()
          : null,
      joinedAs: _str(data['joined_as']),
    );
  }
}
