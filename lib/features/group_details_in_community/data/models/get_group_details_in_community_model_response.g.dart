// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_group_details_in_community_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GetGroupDetailsInCommunityModelResponse
_$GetGroupDetailsInCommunityModelResponseFromJson(Map<String, dynamic> json) =>
    _GetGroupDetailsInCommunityModelResponse(
      data: json['data'] == null
          ? null
          : GetGroupDetailsInCommunityDataModelResponse.fromJson(
              json['data'] as Map<String, dynamic>,
            ),
    );

Map<String, dynamic> _$GetGroupDetailsInCommunityModelResponseToJson(
  _GetGroupDetailsInCommunityModelResponse instance,
) => <String, dynamic>{'data': instance.data};

_GetGroupDetailsInCommunityDataModelResponse
_$GetGroupDetailsInCommunityDataModelResponseFromJson(
  Map<String, dynamic> json,
) => _GetGroupDetailsInCommunityDataModelResponse(
  group: json['group'] == null
      ? null
      : GroupModel.fromJson(json['group'] as Map<String, dynamic>),
  posts: json['posts'] == null
      ? null
      : GetPostsCommunityDataModelResponse.fromJson(
          json['posts'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$GetGroupDetailsInCommunityDataModelResponseToJson(
  _GetGroupDetailsInCommunityDataModelResponse instance,
) => <String, dynamic>{'group': instance.group, 'posts': instance.posts};
