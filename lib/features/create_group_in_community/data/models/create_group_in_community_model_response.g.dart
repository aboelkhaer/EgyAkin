// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_group_in_community_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateGroupInCommunityModelResponse
_$CreateGroupInCommunityModelResponseFromJson(Map<String, dynamic> json) =>
    _CreateGroupInCommunityModelResponse(
      message: json['message'] as String?,
      data: json['data'] == null
          ? null
          : GroupModel.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$CreateGroupInCommunityModelResponseToJson(
  _CreateGroupInCommunityModelResponse instance,
) => <String, dynamic>{'message': instance.message, 'data': instance.data};
