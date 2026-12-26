// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_reply_on_comment_in_community_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateReplyOnCommentInCommunityModelResponse
_$CreateReplyOnCommentInCommunityModelResponseFromJson(
  Map<String, dynamic> json,
) => _CreateReplyOnCommentInCommunityModelResponse(
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : CreateCommentOnPostInCommunityDataModelResponse.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$CreateReplyOnCommentInCommunityModelResponseToJson(
  _CreateReplyOnCommentInCommunityModelResponse instance,
) => <String, dynamic>{'message': instance.message, 'data': instance.data};
