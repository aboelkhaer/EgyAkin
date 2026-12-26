// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_doctor_invitation_for_groups_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GetDoctorInvitationForGroupsModelResponse
_$GetDoctorInvitationForGroupsModelResponseFromJson(
  Map<String, dynamic> json,
) => _GetDoctorInvitationForGroupsModelResponse(
  data: json['data'] == null
      ? null
      : GetAllGroupsInCommunityDataModelResponse.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$GetDoctorInvitationForGroupsModelResponseToJson(
  _GetDoctorInvitationForGroupsModelResponse instance,
) => <String, dynamic>{'data': instance.data};
