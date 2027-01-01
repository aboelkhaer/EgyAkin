// The built form of one episode: `GET v4/patients/{id}/form?episode=`
// (P2-L8 contract, test/fixtures/api/v4/contract/patient-form.json).
// Ids are kept as strings; every key is read tolerantly.

import '../../v4_completeness/domain/all_normal.dart';
import 'computed_details.dart';
import 'number_range.dart';
import 'reading_moment.dart';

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

/// Identity questions (Name, National ID, Phone, Email) of a server that
/// does not mark them. The server masks them for non-owners; the app never
/// sends them for a non-owner.
abstract final class IdentityQuestions {
  static const ids = {'1', '4', '5', '6'};
}

/// What a question is, whatever its id or its words (the server's `role`).
abstract final class QuestionRole {
  static const nationalId = 'national_id';
  static const age = 'age';
  static const gender = 'gender';
  static const governorate = 'governorate';
  static const creatinine = 'creatinine';

  /// For a server that does not say.
  static const byId = {
    '4': nationalId,
    '7': age,
    '8': gender,
    '11': governorate,
    '71': creatinine,
  };
}

/// The server's marks on a question: they hold when its id changes. Each is
/// null for a server that does not send it.
class QuestionMarks {
  const QuestionMarks({
    this.role,
    this.hasRole = false,
    this.isIdentity,
    this.isVitalSign,
    this.locked = false,
  });

  final String? role;

  /// The server says what the question is, also when that is nothing special.
  final bool hasRole;
  final bool? isIdentity;
  final bool? isVitalSign;

  /// This one question can't be changed, in a section that is still open.
  final bool locked;

  static const none = QuestionMarks();

  static QuestionMarks fromJson(Map<dynamic, dynamic> raw) {
    bool? flag(Object? v) => v is bool ? v : null;
    return QuestionMarks(
      role: _str(raw['role']),
      hasRole: raw.containsKey('role'),
      isIdentity: flag(raw['is_identity']),
      isVitalSign: flag(raw['is_vital_sign']),
      locked: raw['locked'] == true,
    );
  }
}

/// Question kinds (`questions.scope`).
abstract final class QuestionScope {
  static const fixed = 'fixed';
  static const carried = 'carried';
  static const newEach = 'new';
  static const studyVisit = 'study_visit';
}

/// `unit_status`: whether the unit a stored number was typed in is known.
abstract final class UnitStatus {
  static const known = 'known';

  /// An old value saved with no unit: never shown in the main unit.
  static const unknown = 'unknown';
}

/// The unit of one reading of a repeatable answer (`reading_units`).
class ReadingUnit {
  const ReadingUnit({this.unit, this.status, this.undated = false});

  final String? unit;
  final String? status;

  /// The server knows that nobody wrote the day of this reading, whatever its
  /// timestamp says.
  final bool undated;

  bool get isUnknown => status == UnitStatus.unknown;

  static ReadingUnit fromJson(dynamic raw) => raw is Map
      ? ReadingUnit(
          unit: _str(raw['unit']),
          status: _str(raw['unit_status']),
          undated: raw['undated'] == true,
        )
      : const ReadingUnit();
}

/// A code the server added to the kidney diagnoses from another answer.
class AutoCode {
  const AutoCode({required this.code, this.questionId, this.option});

  final String code;
  final String? questionId;
  final String? option;

  static AutoCode? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final code = _str(raw['code']);
    if (code == null) return null;
    return AutoCode(
      code: code,
      questionId: _str(raw['question_id']),
      option: _str(raw['option']),
    );
  }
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
    this.unit,
    this.unitStatus,
    this.otherCodes,
    this.autoCodes = const [],
    this.readingUnits,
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

  /// The unit [value] is in: the main one, or one kept as typed ("%").
  final String? unit;

  /// See [UnitStatus]; null when the question has no unit (or an older
  /// server does not say).
  final String? unitStatus;

  /// Dictionary codes behind [other], when it is picked from a list.
  final List<String>? otherCodes;

  /// The codes of [value] that came from another answer.
  final List<AutoCode> autoCodes;

  /// One entry per reading of [value], in its order; null when not told.
  final List<ReadingUnit>? readingUnits;

  bool get isUnitUnknown => unitStatus == UnitStatus.unknown;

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
      unit: _str(raw['unit']),
      unitStatus: _str(raw['unit_status']),
      otherCodes: raw['other_codes'] is List
          ? _list(raw['other_codes'], _str)
          : null,
      autoCodes: _list(raw['auto_codes'], AutoCode.fromJson),
      readingUnits: raw['reading_units'] is List
          ? [
              for (final u in raw['reading_units'] as List)
                ReadingUnit.fromJson(u),
            ]
          : null,
    );
  }

  /// What the doctor put in, for keeping an unsaved answer: [fromJson] reads
  /// it back. What only the server says about it is left out.
  Map<String, dynamic> toJson() => {
    'value': value,
    'other': ?other,
    'state': state,
    'source': ?source,
    if (!confirmed) 'confirmed': false,
    'carried_from_episode_id': ?carriedFromEpisodeId,
    'unit': ?unit,
    'unit_status': ?unitStatus,
    'other_codes': ?otherCodes,
    if (autoCodes.isNotEmpty)
      'auto_codes': [
        for (final c in autoCodes)
          {
            'code': c.code,
            'question_id': ?c.questionId,
            'option': ?c.option,
          },
      ],
    if (readingUnits case final units?)
      'reading_units': [
        for (final u in units)
          {
            'unit': u.unit,
            'unit_status': u.status,
            'undated': u.undated,
          },
      ],
  };

  /// What a save sends for [answer] (null clears it). A choice question
  /// always says what its "Other" text is now, null included: the server
  /// keeps the stored text when the key is left out.
  ///
  /// A single number goes with the unit it is in. An unknown unit is left
  /// out, so the server keeps it unknown instead of taking the main one.
  static Map<String, dynamic> saveBody(
    FormQuestion? question,
    FormAnswer? answer,
  ) {
    if (answer == null) return {'value': null};
    final isChoice =
        question != null &&
        !question.isLookup &&
        (question.type == FormQuestionType.select ||
            question.type == FormQuestionType.multiple);
    if (answer.isPickedState) {
      return {'state': answer.state, if (isChoice) 'other': null};
    }
    final codes = question?.otherDictionaryKey == null
        ? const <String>[]
        : answer.otherCodes ?? const <String>[];
    final unit = question == null || !question.picksUnit || answer.isUnitUnknown
        ? null
        : answer.unit ?? question.unit;
    return {
      'value': answer.value,
      if (codes.isNotEmpty)
        'other_codes': codes
      else if (isChoice || answer.other != null)
        'other': answer.other,
      if (unit != null && answer.hasValue) 'unit': unit,
    };
  }

  FormAnswer copyWith({
    Object? value = _keep,
    Object? other = _keep,
    String? state,
    Object? source = _keep,
    bool? confirmed,
    List<AutoCode>? autoCodes,
  }) => FormAnswer(
    value: identical(value, _keep) ? this.value : value,
    other: identical(other, _keep) ? this.other : other as String?,
    state: state ?? this.state,
    source: identical(source, _keep) ? this.source : source as String?,
    confirmed: confirmed ?? this.confirmed,
    carriedFromEpisodeId: carriedFromEpisodeId,
    updatedAt: updatedAt,
    unit: unit,
    unitStatus: unitStatus,
    otherCodes: otherCodes,
    autoCodes: autoCodes ?? this.autoCodes,
    readingUnits: readingUnits,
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

  /// To the main unit; null = a value in this unit is kept as typed.
  final num? factor;
  final bool isMain;

  /// The main unit first, then the accepted ones.
  static List<String> choices(String? main, List<UnitOption> units) {
    final out = <String>[?main];
    for (final u in units) {
      if (!out.contains(u.unit)) {
        u.isMain ? out.insert(0, u.unit) : out.add(u.unit);
      }
    }
    return out;
  }

  static UnitOption? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final unit = _str(raw['unit']);
    if (unit == null) return null;
    return UnitOption(
      unit: unit,
      factor: raw.containsKey('factor') ? _num(raw['factor']) : 1,
      isMain: raw['is_main'] == true,
    );
  }
}

/// The words an option is shown with; its value is what is saved.
class OptionLabel {
  const OptionLabel({this.en, this.ar});

  final String? en;
  final String? ar;

  String? of(String languageCode) => languageCode == 'ar' ? ar ?? en : en;

  static Map<String, OptionLabel> mapFrom(dynamic raw) => {
    if (raw is Map)
      for (final e in raw.entries)
        if (e.value is Map)
          '${e.key}': OptionLabel(
            en: _str((e.value as Map)['en']),
            ar: _str((e.value as Map)['ar']),
          ),
  };
}

/// A text typed before under "Others".
class TypedSuggestion {
  const TypedSuggestion({required this.label, this.uses = 0});

  final String label;
  final int uses;

  static TypedSuggestion? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final label = _str(raw['label']);
    if (label == null) return null;
    return TypedSuggestion(label: label, uses: _num(raw['uses'])?.toInt() ?? 0);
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
    this.optionLabels = const {},
    this.readingType,
    this.dependsOnQuestionId,
    this.valuesByParent = const {},
    this.suggestedValue,
    this.otherDictionaryKey,
    this.suggestions = const [],
    this.acceptsUnit = false,
    this.searchTerms = const [],
    this.labRank,
    this.futureDates = false,
    this.marks = QuestionMarks.none,
  });

  final QuestionMarks marks;

  /// One of [QuestionRole], or null.
  String? get role => marks.hasRole ? marks.role : QuestionRole.byId[id];

  /// Masked for anyone but the owner.
  bool get isIdentity => marks.isIdentity ?? IdentityQuestions.ids.contains(id);

  /// Pulse, blood pressure …: no lab.
  bool get isVitalSign => marks.isVitalSign ?? _vitalSignIds.contains(id);

  /// For a server that does not mark them.
  static const _vitalSignIds = {
    '48', // Heart rate
    '49', // Respiratory rate
    '50', // SBP
    '51', // DBP
    '52', // GCS
    '53', // Oxygen saturation
    '54', // Temperature
    '159', // Total UOP per day
  };

  /// This question can't be changed, whatever its section says.
  bool get locked => marks.locked;

  final String id;
  final String? code;
  final String question;

  /// Other names it is searched by: full, short and Arabic.
  final List<String> searchTerms;

  /// Its place among the usual kidney labs, 0 first; null = after them.
  final int? labRank;

  /// A date that may be after today (a planned visit).
  final bool futureDates;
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

  /// Option value → its shown words.
  final Map<String, OptionLabel> optionLabels;

  /// How a dated reading is typed: select | multiple over [values];
  /// null = a number or plain text.
  final String? readingType;

  /// The options follow this question's answer (Governorate by Country).
  final String? dependsOnQuestionId;

  /// Parent answer → options. A parent answer without a list takes a text.
  final Map<String, List<String>> valuesByParent;

  /// Offered while there is no answer; not an answer until it is saved.
  final String? suggestedValue;

  /// The dictionary the "Others" text is picked from.
  final String? otherDictionaryKey;
  final List<TypedSuggestion> suggestions;

  /// Whether the server takes the `unit` of a single number (an older one
  /// ignores it, which would store the number in the wrong unit).
  final bool acceptsUnit;

  /// A question answered from a dictionary, also when the bank calls it a
  /// select or multiple (nationality, kidney diagnoses).
  bool get isLookup =>
      type == FormQuestionType.lookup ||
      (dictionaryKey != null &&
          values.isEmpty &&
          (type == FormQuestionType.select ||
              type == FormQuestionType.multiple));

  bool get isMultipleLookup =>
      isLookup &&
      (type == FormQuestionType.multiple ||
          inputFormat == 'multiple' ||
          answer?.value is List);

  /// A single number that is saved with its unit.
  bool get picksUnit =>
      acceptsUnit && isNumber && inputFormat != 'weeks_days' && unit != null;

  /// The main unit first, then the accepted ones.
  List<String> get unitChoices => UnitOption.choices(unit, units);

  /// The words for [value] in this language, or null (show it translated).
  String? optionLabel(String value, String languageCode) =>
      optionLabels[value]?.of(languageCode);

  bool get isComputed => type == FormQuestionType.computed;

  bool get isKnownType => FormQuestionType.known.contains(type);

  /// A plain number question (string or double typed as a number).
  bool get isNumber =>
      type == FormQuestionType.double_ ||
      (type == FormQuestionType.string && keyboardType == 'number');

  FormQuestion withAnswer(FormAnswer? answer) =>
      _with(answer: answer, allowedStates: allowedStates);

  /// The same question for its value only (no "unknown", "declined" …).
  FormQuestion withoutStates() =>
      _with(answer: answer, allowedStates: const []);

  /// The same question typed in its main unit only.
  FormQuestion withoutUnits() =>
      _with(answer: answer, allowedStates: allowedStates, takesUnit: false);

  FormQuestion _with({
    required FormAnswer? answer,
    required List<String> allowedStates,
    bool? takesUnit,
  }) => FormQuestion(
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
    optionLabels: optionLabels,
    readingType: readingType,
    dependsOnQuestionId: dependsOnQuestionId,
    valuesByParent: valuesByParent,
    suggestedValue: suggestedValue,
    otherDictionaryKey: otherDictionaryKey,
    suggestions: suggestions,
    acceptsUnit: takesUnit ?? acceptsUnit,
    searchTerms: searchTerms,
    labRank: labRank,
    futureDates: futureDates,
    marks: marks,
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
        wholeOnly: raw['whole_number'] == true,
      ),
      // What counts as missing (core or mandatory) also gets the star.
      mandatory: raw['mandatory'] == true || raw['required'] == true,
      isCore: raw['is_core'] == true,
      normalValue: _str(raw['normal_value']),
      scope: _str(raw['scope']) ?? QuestionScope.newEach,
      allowedStates: _list(raw['allowed_states'], _str),
      conditions: _list(raw['conditions'], FormCondition.fromJson),
      answer: FormAnswer.fromJson(raw['answer']),
      computed: ComputedValue.fromJson(raw['computed']),
      optionLabels: OptionLabel.mapFrom(raw['option_labels']),
      readingType: _str(raw['reading_type']),
      dependsOnQuestionId: _str(raw['depends_on_question_id']),
      valuesByParent: {
        if (raw['values_by_parent'] is Map)
          for (final e in (raw['values_by_parent'] as Map).entries)
            '${e.key}': _list(e.value, _str),
      },
      suggestedValue: _str(raw['suggested_value']),
      otherDictionaryKey: _str(raw['other_dictionary_key']),
      suggestions: _list(raw['suggestions'], TypedSuggestion.fromJson),
      // The key came to the form together with `unit` in the save.
      acceptsUnit: raw.containsKey('option_labels'),
      searchTerms: _list(raw['search_terms'], _str),
      labRank: _num(raw['lab_rank'])?.toInt(),
      futureDates: raw['future_dates'] == true,
      marks: QuestionMarks.fromJson(raw),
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
    this.afterDischarge = false,
    this.instances = const [],
    this.questions = const [],
    this.oldAnswers = const [],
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

  /// Filled in once the patient left: counted apart from what is missing.
  final bool afterDischarge;
  final List<SectionInstance> instances;
  final List<FormQuestion> questions;

  /// Questions the form no longer asks, with their answers, to read only:
  /// never in [allQuestions], so never counted, edited or saved. In a
  /// repeating section the answers are on the records.
  final List<FormQuestion> oldAnswers;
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
    afterDischarge: afterDischarge,
    instances: instances,
    questions: [
      for (final q in questions)
        answers.containsKey(q.id) ? q.withAnswer(answers[q.id]) : q,
    ],
    oldAnswers: oldAnswers,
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
      afterDischarge: raw['after_discharge'] == true,
      instances: _list(raw['instances'], SectionInstance.fromJson),
      questions: _list(raw['questions'], FormQuestion.fromJson),
      oldAnswers: _list(raw['old_answers'], FormQuestion.fromJson),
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

  /// Questions that still take an answer: those of the sections the final
  /// submit left open.
  Set<String> get openQuestionIds {
    final ids = <String>{};
    void walk(FormSection s) {
      if (s.locked) return;
      ids.addAll([
        for (final q in s.questions)
          if (!q.locked) q.id,
      ]);
      s.children.forEach(walk);
    }

    sections.forEach(walk);
    return ids;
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
        // A day nobody chose makes no reading the latest.
        DateTime? day(Map r) => ReadingMoment.isChosen(r['timestamp'])
            ? _date(r['timestamp'])
            : null;
        final t = day(e);
        final lt = latest == null ? null : day(latest);
        if (lt == null || (t != null && t.isAfter(lt))) {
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

/// The same, where only an answer of another section that is not saved yet
/// shows the question.
const answerSaveFirstMessage =
    'Not saved yet: save “{section}” first, then save this section again.';

/// Under a question that someone else answered after this form was opened.
/// Nothing was written over theirs; the doctor chooses.
const answerChangedMessage = 'This answer changed since you opened it.';

/// The server no longer accepts this sign-in (401 on a save). The unsaved
/// answers of a patient file wait for the same doctor to sign in again.
const signInEndedOnSaveMessage =
    'Not saved: your sign-in has ended. Sign in again and open this file: your answers are kept.';

/// A diagnosis code the server added because of a saved answer. The app
/// must add it to the codes it holds: the next save of that list would
/// otherwise take it off again.
class AddedDiagnosis {
  const AddedDiagnosis({
    required this.code,
    required this.label,
    this.labelAr,
    this.questionId,
    this.option,
  });

  final String code;
  final String label;
  final String? labelAr;
  final String? questionId;
  final String? option;

  AutoCode get autoCode =>
      AutoCode(code: code, questionId: questionId, option: option);

  static AddedDiagnosis? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final code = _str(raw['code']);
    if (code == null) return null;
    return AddedDiagnosis(
      code: code,
      label: _str(raw['label']) ?? code,
      labelAr: _str(raw['label_ar']),
      questionId: _str(raw['question_id']),
      option: _str(raw['option']),
    );
  }
}

/// `PUT v4/patients/{id}/answers` (P2-L10).
class AnswersSaveResult {
  const AnswersSaveResult({
    this.saved,
    this.warnings = const [],
    this.percent,
    this.missingCount,
    this.joinedAs,
    this.addedDiagnoses = const [],
    this.conflicts = const {},
  });

  final List<AddedDiagnosis> addedDiagnoses;

  /// Questions left as they are, because another answer was saved since the
  /// one this doctor was looking at.
  final Set<String> conflicts;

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
      addedDiagnoses: _list(data['added_diagnoses'], AddedDiagnosis.fromJson),
      conflicts: {
        if (data['conflicts'] case final List list)
          for (final c in list)
            if (c is Map) '${c['question_id']}',
      },
    );
  }
}
