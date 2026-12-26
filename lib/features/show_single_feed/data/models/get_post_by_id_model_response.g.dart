// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_post_by_id_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GetPostByIdModelResponse _$GetPostByIdModelResponseFromJson(
  Map<String, dynamic> json,
) => _GetPostByIdModelResponse(
  value: json['value'] as bool?,
  data: json['data'] == null
      ? null
      : PostCommunityModel.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$GetPostByIdModelResponseToJson(
  _GetPostByIdModelResponse instance,
) => <String, dynamic>{'value': instance.value, 'data': instance.data};
