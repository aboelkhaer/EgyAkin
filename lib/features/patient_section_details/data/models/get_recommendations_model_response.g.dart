// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_recommendations_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GetRecommendationsModelResponse _$GetRecommendationsModelResponseFromJson(
  Map<String, dynamic> json,
) => _GetRecommendationsModelResponse(
  data: (json['data'] as List<dynamic>?)
      ?.map(
        (e) => GetRecommendationsDataModelResponse.fromJson(
          e as Map<String, dynamic>,
        ),
      )
      .toList(),
);

Map<String, dynamic> _$GetRecommendationsModelResponseToJson(
  _GetRecommendationsModelResponse instance,
) => <String, dynamic>{'data': instance.data};

_GetRecommendationsDataModelResponse
_$GetRecommendationsDataModelResponseFromJson(Map<String, dynamic> json) =>
    _GetRecommendationsDataModelResponse(
      id: (json['id'] as num?)?.toInt(),
      patientId: (json['patient_id'] as num?)?.toInt(),
      doseName: json['dose_name'] as String?,
      createdAt: json['created_at'] as String?,
      updatedAt: json['updated_at'] as String?,
      dose: json['dose'] as String?,
      route: json['route'] as String?,
      frequency: json['frequency'] as String?,
      duration: json['duration'] as String?,
      type: json['type'] as String?,
      content: json['content'] as String?,
    );

Map<String, dynamic> _$GetRecommendationsDataModelResponseToJson(
  _GetRecommendationsDataModelResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'patient_id': instance.patientId,
  'dose_name': instance.doseName,
  'created_at': instance.createdAt,
  'updated_at': instance.updatedAt,
  'dose': instance.dose,
  'route': instance.route,
  'frequency': instance.frequency,
  'duration': instance.duration,
  'type': instance.type,
  'content': instance.content,
};
