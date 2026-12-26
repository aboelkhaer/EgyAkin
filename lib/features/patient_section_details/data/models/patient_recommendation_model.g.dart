// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'patient_recommendation_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PatientRecommendationModel _$PatientRecommendationModelFromJson(
  Map<String, dynamic> json,
) => _PatientRecommendationModel(
  id: json['id'] as String,
  doseName: json['doseName'] as String?,
  dose: json['dose'] as String?,
  route: json['route'] as String?,
  frequency: json['frequency'] as String?,
  duration: json['duration'] as String?,
  type: json['type'] as String?,
  content: json['content'] as String?,
);

Map<String, dynamic> _$PatientRecommendationModelToJson(
  _PatientRecommendationModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'doseName': instance.doseName,
  'dose': instance.dose,
  'route': instance.route,
  'frequency': instance.frequency,
  'duration': instance.duration,
  'type': instance.type,
  'content': instance.content,
};
