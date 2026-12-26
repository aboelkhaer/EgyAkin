// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'get_saved_posts_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_GetSavedPostsModelResponse _$GetSavedPostsModelResponseFromJson(
  Map<String, dynamic> json,
) => _GetSavedPostsModelResponse(
  data: json['data'] == null
      ? null
      : GetPostsCommunityDataModelResponse.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$GetSavedPostsModelResponseToJson(
  _GetSavedPostsModelResponse instance,
) => <String, dynamic>{'data': instance.data};
