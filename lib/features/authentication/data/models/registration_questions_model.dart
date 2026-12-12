import 'package:egy_akin/features/add_patient/data/models/get_patient_history_for_add_patient.dart';

/// `GET /api/v3/registration/questions` response.
class RegistrationQuestionsResponse {
  final bool? value;
  final String? version;
  final List<RegistrationFieldModel> data;

  const RegistrationQuestionsResponse({
    this.value,
    this.version,
    this.data = const [],
  });

  factory RegistrationQuestionsResponse.fromJson(Map<String, dynamic> json) {
    final raw = json['data'];
    final fields = <RegistrationFieldModel>[];
    if (raw is List) {
      for (final row in raw) {
        if (row is Map<String, dynamic>) {
          fields.add(RegistrationFieldModel.fromJson(row));
        } else if (row is Map) {
          fields.add(
            RegistrationFieldModel.fromJson(Map<String, dynamic>.from(row)),
          );
        }
      }
    }
    return RegistrationQuestionsResponse(
      value: json['value'] is bool ? json['value'] as bool : null,
      version: json['version']?.toString(),
      data: fields,
    );
  }

  Map<String, dynamic> toJson() => {
        'value': value,
        'version': version,
        'data': data.map((e) => e.toJson()).toList(),
      };
}

/// One field from the registration / profile_fields form.
class RegistrationFieldModel {
  final int? id;
  final String? question;
  final List<dynamic>? values;
  final String? type;
  final String? keyboardType;
  final bool? mandatory;
  final bool? required;
  final String? key;
  final Map<String, String>? labels;
  final Map<String, Map<String, String>>? optionLabels;
  final List<String>? userTypes;
  final Map<String, dynamic>? validation;
  final bool? showInProfile;
  final bool? editableInProfile;
  final bool? editable;
  final dynamic value;
  final String? dependsOnKey;
  final int? dependsOnQuestionId;
  final Map<String, List<String>>? valuesByParent;
  final Map<String, String>? optionCodes;

  const RegistrationFieldModel({
    this.id,
    this.question,
    this.values,
    this.type,
    this.keyboardType,
    this.mandatory,
    this.required,
    this.key,
    this.labels,
    this.optionLabels,
    this.userTypes,
    this.validation,
    this.showInProfile,
    this.editableInProfile,
    this.editable,
    this.value,
    this.dependsOnKey,
    this.dependsOnQuestionId,
    this.valuesByParent,
    this.optionCodes,
  });

  bool get isRequired => required == true || mandatory == true;

  factory RegistrationFieldModel.fromJson(Map<String, dynamic> json) {
    Map<String, String>? labels;
    final rawLabels = json['labels'];
    if (rawLabels is Map) {
      labels = rawLabels.map((k, v) => MapEntry(k.toString(), v.toString()));
    }

    Map<String, Map<String, String>>? optionLabels;
    final rawOptionLabels = json['option_labels'];
    if (rawOptionLabels is Map) {
      optionLabels = {};
      rawOptionLabels.forEach((key, value) {
        if (value is Map) {
          optionLabels![key.toString()] = value.map(
            (k, v) => MapEntry(k.toString(), v.toString()),
          );
        }
      });
    }

    List<String>? userTypes;
    final rawTypes = json['user_types'];
    if (rawTypes is List) {
      userTypes = rawTypes.map((e) => e.toString()).toList();
    }

    Map<String, dynamic>? validation;
    final rawValidation = json['validation'];
    if (rawValidation is Map) {
      validation = Map<String, dynamic>.from(rawValidation);
    }

    Map<String, List<String>>? valuesByParent;
    final rawByParent = json['values_by_parent'];
    if (rawByParent is Map) {
      valuesByParent = {};
      rawByParent.forEach((key, value) {
        if (value is List) {
          valuesByParent![key.toString()] =
              value.map((e) => e.toString()).toList();
        }
      });
    }

    Map<String, String>? optionCodes;
    final rawCodes = json['option_codes'];
    if (rawCodes is Map) {
      optionCodes =
          rawCodes.map((k, v) => MapEntry(k.toString(), v.toString()));
    }

    return RegistrationFieldModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? ''),
      question: json['question']?.toString(),
      values: json['values'] is List ? List<dynamic>.from(json['values']) : null,
      type: json['type']?.toString(),
      keyboardType: json['keyboard_type']?.toString(),
      mandatory: json['mandatory'] is bool ? json['mandatory'] as bool : null,
      required: json['required'] is bool ? json['required'] as bool : null,
      key: json['key']?.toString(),
      labels: labels,
      optionLabels: optionLabels,
      userTypes: userTypes,
      validation: validation,
      showInProfile: json['show_in_profile'] is bool
          ? json['show_in_profile'] as bool
          : null,
      editableInProfile: json['editable_in_profile'] is bool
          ? json['editable_in_profile'] as bool
          : null,
      editable: json['editable'] is bool ? json['editable'] as bool : null,
      value: json['value'],
      dependsOnKey: json['depends_on_key']?.toString(),
      dependsOnQuestionId: json['depends_on_question_id'] is int
          ? json['depends_on_question_id'] as int
          : int.tryParse(json['depends_on_question_id']?.toString() ?? ''),
      valuesByParent: valuesByParent,
      optionCodes: optionCodes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'question': question,
        'values': values,
        'type': type,
        'keyboard_type': keyboardType,
        'mandatory': mandatory,
        'required': required,
        'key': key,
        'labels': labels,
        'option_labels': optionLabels,
        'user_types': userTypes,
        'validation': validation,
        'show_in_profile': showInProfile,
        'editable_in_profile': editableInProfile,
        'editable': editable,
        'value': value,
        'depends_on_key': dependsOnKey,
        'depends_on_question_id': dependsOnQuestionId,
        'values_by_parent': valuesByParent,
        'option_codes': optionCodes,
      };

  /// Convert to patient [QuestionModel] for shared select widgets.
  QuestionModel toQuestionModel() => QuestionModel(
        id: id,
        question: question,
        values: values,
        type: type,
        keyboardType: keyboardType,
        mandatory: mandatory,
        dependsOnQuestionId: dependsOnQuestionId,
        valuesByParent: valuesByParent,
        optionCodes: optionCodes,
        optionLabels: optionLabels,
        validation: validation,
        answer: value,
      );

  String labelFor(String languageCode) =>
      labels?[languageCode] ?? labels?['en'] ?? question ?? key ?? '';
}
