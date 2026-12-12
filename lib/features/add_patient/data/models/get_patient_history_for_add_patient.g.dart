// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_patient_history_for_add_patient.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$GetPatientHistoryForAddPatientModelResponseImpl
    _$$GetPatientHistoryForAddPatientModelResponseImplFromJson(
            Map<String, dynamic> json) =>
        _$GetPatientHistoryForAddPatientModelResponseImpl(
          value: json['value'] as bool?,
          aiHint: json['ai_hint'] as String?,
          aiVoiceTime: (json['ai_voice_time'] as num?)?.toInt(),
          data: (json['data'] as List<dynamic>?)
              ?.map((e) => QuestionModel.fromJson(e as Map<String, dynamic>))
              .toList(),
        );

Map<String, dynamic> _$$GetPatientHistoryForAddPatientModelResponseImplToJson(
        _$GetPatientHistoryForAddPatientModelResponseImpl instance) =>
    <String, dynamic>{
      'value': instance.value,
      'ai_hint': instance.aiHint,
      'ai_voice_time': instance.aiVoiceTime,
      'data': instance.data,
    };

_$QuestionModelImpl _$$QuestionModelImplFromJson(Map<String, dynamic> json) =>
    _$QuestionModelImpl(
      id: (json['id'] as num?)?.toInt(),
      question: json['question'] as String?,
      values: json['values'] as List<dynamic>?,
      type: json['type'] as String?,
      keyboardType: json['keyboard_type'] as String?,
      mandatory: json['mandatory'] as bool?,
      updatedAt: json['updated_at'] as String?,
      answer: questionAnswerFromJson(json['answer']),
      dependsOnQuestionId: (json['depends_on_question_id'] as num?)?.toInt(),
      valuesByParent: _valuesByParentFromJson(json['values_by_parent']),
      optionCodes: _optionCodesFromJson(json['option_codes']),
      optionLabels: _optionLabelsFromJson(json['option_labels']),
      validation: _mapFromJson(json['validation']),
      validationByParent:
          _validationByParentFromJson(json['validation_by_parent']),
    );

Map<String, dynamic> _$$QuestionModelImplToJson(_$QuestionModelImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'question': instance.question,
      'values': instance.values,
      'type': instance.type,
      'keyboard_type': instance.keyboardType,
      'mandatory': instance.mandatory,
      'updated_at': instance.updatedAt,
      'answer': questionAnswerToJson(instance.answer),
      'depends_on_question_id': instance.dependsOnQuestionId,
      'values_by_parent': instance.valuesByParent,
      'option_codes': instance.optionCodes,
      'option_labels': instance.optionLabels,
      'validation': instance.validation,
      'validation_by_parent': instance.validationByParent,
    };
