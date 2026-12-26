// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_all_doctor_posts_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GetAllDoctorPostsModelResponse _$GetAllDoctorPostsModelResponseFromJson(
  Map<String, dynamic> json,
) => _GetAllDoctorPostsModelResponse(
  data: json['data'] == null
      ? null
      : GetPostsCommunityDataModelResponse.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$GetAllDoctorPostsModelResponseToJson(
  _GetAllDoctorPostsModelResponse instance,
) => <String, dynamic>{'data': instance.data};
