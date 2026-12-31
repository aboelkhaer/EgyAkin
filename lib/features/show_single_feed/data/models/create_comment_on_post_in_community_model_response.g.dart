// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_comment_on_post_in_community_model_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CreateCommentOnPostInCommunityModelResponse
_$CreateCommentOnPostInCommunityModelResponseFromJson(
  Map<String, dynamic> json,
) => _CreateCommentOnPostInCommunityModelResponse(
  message: json['message'] as String?,
  data: json['data'] == null
      ? null
      : CreateCommentOnPostInCommunityDataModelResponse.fromJson(
          json['data'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$CreateCommentOnPostInCommunityModelResponseToJson(
  _CreateCommentOnPostInCommunityModelResponse instance,
) => <String, dynamic>{'message': instance.message, 'data': instance.data};

_CreateCommentOnPostInCommunityDataModelResponse
_$CreateCommentOnPostInCommunityDataModelResponseFromJson(
  Map<String, dynamic> json,
) => _CreateCommentOnPostInCommunityDataModelResponse(
  id: (json['id'] as num?)?.toInt(),
  comment: json['comment'] as String?,
  doctorId: (json['doctor_id'] as num?)?.toInt(),
  mentions: Mention.listFromJson(json['mentions']),
  voiceNote: VoiceNote.fromJson(json['voice_note']),
  images: CommentPicture.listFromJson(json['images']),
);

Map<String, dynamic> _$CreateCommentOnPostInCommunityDataModelResponseToJson(
  _CreateCommentOnPostInCommunityDataModelResponse instance,
) => <String, dynamic>{
  'id': instance.id,
  'comment': instance.comment,
  'doctor_id': instance.doctorId,
  'mentions': Mention.listToJson(instance.mentions),
  'voice_note': VoiceNote.toJson(instance.voiceNote),
  'images': CommentPicture.listToJson(instance.images),
};
