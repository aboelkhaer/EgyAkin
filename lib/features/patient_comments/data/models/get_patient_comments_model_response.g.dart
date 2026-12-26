// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_patient_comments_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GetPatientCommentsModelResponse _$GetPatientCommentsModelResponseFromJson(
  Map<String, dynamic> json,
) => _GetPatientCommentsModelResponse(
  value: json['value'] as bool?,
  data: (json['data'] as List<dynamic>?)
      ?.map((e) => CommentModel.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$GetPatientCommentsModelResponseToJson(
  _GetPatientCommentsModelResponse instance,
) => <String, dynamic>{'value': instance.value, 'data': instance.data};
