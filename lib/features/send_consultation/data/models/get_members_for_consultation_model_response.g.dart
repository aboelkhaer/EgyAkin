// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_members_for_consultation_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GetMembersForConsultationModelResponse
_$GetMembersForConsultationModelResponseFromJson(Map<String, dynamic> json) =>
    _GetMembersForConsultationModelResponse(
      value: json['value'] as bool?,
      data: (json['data'] as List<dynamic>?)
          ?.map(
            (e) => DoctorModelInConsultationModelResponse.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    );

Map<String, dynamic> _$GetMembersForConsultationModelResponseToJson(
  _GetMembersForConsultationModelResponse instance,
) => <String, dynamic>{'value': instance.value, 'data': instance.data};
