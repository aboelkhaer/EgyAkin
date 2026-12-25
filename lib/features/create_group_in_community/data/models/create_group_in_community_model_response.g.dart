// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_group_in_community_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CreateGroupInCommunityModelResponseImpl
    _$$CreateGroupInCommunityModelResponseImplFromJson(
            Map<String, dynamic> json) =>
        _$CreateGroupInCommunityModelResponseImpl(
          message: json['message'] as String?,
          data: json['data'] == null
              ? null
              : GroupModel.fromJson(json['data'] as Map<String, dynamic>),
        );

Map<String, dynamic> _$$CreateGroupInCommunityModelResponseImplToJson(
        _$CreateGroupInCommunityModelResponseImpl instance) =>
    <String, dynamic>{
      'message': instance.message,
      'data': instance.data,
    };
