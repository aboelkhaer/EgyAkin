// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_outcome_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GetOutcomeModelResponse _$GetOutcomeModelResponseFromJson(
  Map<String, dynamic> json,
) => _GetOutcomeModelResponse(
  value: json['value'] as bool?,
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => QuestionModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  aiMode: json['ai_mode'] as String?,
  aiHint: json['ai_hint'] as String?,
  aiVoiceTime: (json['ai_voice_time'] as num?)?.toInt(),
  submitter: json['Submitter'] == null
      ? null
      : OutcomeSubmitterModel.fromJson(
          json['Submitter'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$GetOutcomeModelResponseToJson(
  _GetOutcomeModelResponse instance,
) => <String, dynamic>{
  'value': instance.value,
  'data': instance.data,
  'ai_mode': instance.aiMode,
  'ai_hint': instance.aiHint,
  'ai_voice_time': instance.aiVoiceTime,
  'Submitter': instance.submitter,
};

_OutcomeSubmitterModel _$OutcomeSubmitterModelFromJson(
  Map<String, dynamic> json,
) => _OutcomeSubmitterModel(
  id: json['id'] as String?,
  name: json['name'] as String?,
  image: json['image'] as String?,
);

Map<String, dynamic> _$OutcomeSubmitterModelToJson(
  _OutcomeSubmitterModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'image': instance.image,
};
