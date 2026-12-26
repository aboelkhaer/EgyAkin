// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_patient_recommendation_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreatePatientRecommendationModelResponse
_$CreatePatientRecommendationModelResponseFromJson(Map<String, dynamic> json) =>
    _CreatePatientRecommendationModelResponse(
      message: json['message'] as String?,
      data: (json['data'] as List<dynamic>?)
          ?.map(
            (e) => GetRecommendationsDataModelResponse.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    );

Map<String, dynamic> _$CreatePatientRecommendationModelResponseToJson(
  _CreatePatientRecommendationModelResponse instance,
) => <String, dynamic>{'message': instance.message, 'data': instance.data};
