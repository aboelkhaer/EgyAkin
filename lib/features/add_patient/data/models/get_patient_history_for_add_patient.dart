// ignore_for_file: invalid_annotation_target

import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';
part 'get_patient_history_for_add_patient.freezed.dart';
part 'get_patient_history_for_add_patient.g.dart';

Object? questionAnswerFromJson(Object? json) {
  if (json == null) return null;

  if (json is String) {
    final trimmed = json.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('[') || trimmed.startsWith('{')) {
      try {
        return questionAnswerFromJson(jsonDecode(trimmed));
      } catch (_) {
        return json;
      }
    }
    return json;
  }

  if (json is List) {
    return json.map(_normalizeQuestionAnswerElement).toList();
  }

  if (json is Map) {
    final map = _normalizeQuestionAnswerElement(json) as Map<String, dynamic>;
    if (map.containsKey('timestamp') &&
        (map.containsKey('value') ||
            map.containsKey('val') ||
            map.containsKey('reading'))) {
      return [map];
    }
    // Select / multiple: { answers, other_field } — keep the full map.
    if (_isChoiceQuestionAnswerMap(map)) {
      return map;
    }
    for (final key in ['readings', 'items', 'data', 'answers']) {
      final nested = map[key];
      if (nested is List) {
        return nested.map(_normalizeQuestionAnswerElement).toList();
      }
    }
    final keys = map.keys.toList();
    if (keys.isNotEmpty && keys.every((k) => int.tryParse(k) != null)) {
      keys.sort((a, b) => int.parse(a).compareTo(int.parse(b)));
      return keys.map((k) => _normalizeQuestionAnswerElement(map[k])).toList();
    }
    if (map.values.every((v) => v is Map)) {
      return map.values.map(_normalizeQuestionAnswerElement).toList();
    }
  }

  return json;
}

bool _isChoiceQuestionAnswerMap(Map<String, dynamic> map) {
  if (!map.containsKey('answers')) return false;
  if (map.containsKey('other_field') || map.containsKey('otherField')) {
    return true;
  }
  // Select answers are a single string; multiple answers are a list.
  return map['answers'] is! List;
}

Object? _normalizeQuestionAnswerElement(Object? item) {
  if (item is Map) {
    return Map<String, dynamic>.from(
      item.map((k, v) => MapEntry(k.toString(), v)),
    );
  }
  if (item is String) {
    final trimmed = item.trim();
    if (trimmed.startsWith('{')) {
      try {
        return _normalizeQuestionAnswerElement(jsonDecode(trimmed));
      } catch (_) {}
    }
  }
  return item;
}

Object? questionAnswerToJson(Object? answer) => answer;

@freezed
abstract class GetPatientHistoryForAddPatientModelResponse
    with _$GetPatientHistoryForAddPatientModelResponse {
  const factory GetPatientHistoryForAddPatientModelResponse({
    bool? value,
    @JsonKey(name: 'ai_hint') String? aiHint,
    @JsonKey(name: 'ai_voice_time') int? aiVoiceTime,
    List<QuestionModel>? data,
  }) = _GetPatientHistoryForAddPatientModelResponse;
  factory GetPatientHistoryForAddPatientModelResponse.fromJson(
          Map<String, dynamic> json) =>
      _$GetPatientHistoryForAddPatientModelResponseFromJson(json);
}

Map<String, List<String>>? _valuesByParentFromJson(Object? json) {
  if (json is! Map) return null;
  final out = <String, List<String>>{};
  json.forEach((key, value) {
    if (value is List) {
      out[key.toString()] = value.map((e) => e.toString()).toList();
    }
  });
  return out;
}

Map<String, String>? _optionCodesFromJson(Object? json) {
  if (json is! Map) return null;
  return json.map((k, v) => MapEntry(k.toString(), v.toString()));
}

Map<String, Map<String, String>>? _optionLabelsFromJson(Object? json) {
  if (json is! Map) return null;
  final out = <String, Map<String, String>>{};
  json.forEach((key, value) {
    if (value is Map) {
      out[key.toString()] = value.map(
        (k, v) => MapEntry(k.toString(), v.toString()),
      );
    }
  });
  return out;
}

Map<String, dynamic>? _mapFromJson(Object? json) {
  if (json is Map<String, dynamic>) return json;
  if (json is Map) return Map<String, dynamic>.from(json);
  return null;
}

Map<String, dynamic>? _validationByParentFromJson(Object? json) {
  if (json is! Map) return null;
  final out = <String, dynamic>{};
  json.forEach((key, value) {
    if (value is Map) {
      out[key.toString()] = Map<String, dynamic>.from(value);
    }
  });
  return out;
}

@freezed
abstract class QuestionModel with _$QuestionModel {
  const factory QuestionModel({
    int? id,
    String? question,
    List<dynamic>? values,
    String? type,
    @JsonKey(name: 'keyboard_type') String? keyboardType,
    bool? mandatory,
    @JsonKey(name: 'updated_at') String? updatedAt,
    @JsonKey(fromJson: questionAnswerFromJson, toJson: questionAnswerToJson)
    dynamic answer,
    @JsonKey(name: 'depends_on_question_id') int? dependsOnQuestionId,
    @JsonKey(name: 'values_by_parent', fromJson: _valuesByParentFromJson)
    Map<String, List<String>>? valuesByParent,
    @JsonKey(name: 'option_codes', fromJson: _optionCodesFromJson)
    Map<String, String>? optionCodes,
    @JsonKey(name: 'option_labels', fromJson: _optionLabelsFromJson)
    Map<String, Map<String, String>>? optionLabels,
    @JsonKey(fromJson: _mapFromJson) Map<String, dynamic>? validation,
    @JsonKey(name: 'validation_by_parent', fromJson: _validationByParentFromJson)
    Map<String, dynamic>? validationByParent,
  }) = _QuestionModel;

  factory QuestionModel.fromJson(Map<String, dynamic> json) =>
      _$QuestionModelFromJson(json);
}

// @freezed
// class StringQuestionModel extends QuestionModel with _$StringQuestionModel {
//   const factory StringQuestionModel({
//     String answer,
//   }) = _StringQuestionModel;

//   factory StringQuestionModel.fromJson(Map<String, dynamic> json) =>
//       _$StringQuestionModelFromJson(json);
// }
