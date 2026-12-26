// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_post_likes_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GetPostLikesModelResponse _$GetPostLikesModelResponseFromJson(
  Map<String, dynamic> json,
) => _GetPostLikesModelResponse(
  data: json['data'] == null
      ? null
      : MembersDataModelResponse.fromJson(json['data'] as Map<String, dynamic>),
);

Map<String, dynamic> _$GetPostLikesModelResponseToJson(
  _GetPostLikesModelResponse instance,
) => <String, dynamic>{'data': instance.data};
