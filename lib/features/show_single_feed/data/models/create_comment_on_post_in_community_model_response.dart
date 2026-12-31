// ignore_for_file: invalid_annotation_target
import 'package:egy_akin/features/community/data/models/community_media.dart';
import 'package:egy_akin/features/v4_mentions/data/mention.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'create_comment_on_post_in_community_model_response.freezed.dart';
part 'create_comment_on_post_in_community_model_response.g.dart';

@freezed
abstract class CreateCommentOnPostInCommunityModelResponse
    with _$CreateCommentOnPostInCommunityModelResponse {
  const factory CreateCommentOnPostInCommunityModelResponse({
    String? message,
    CreateCommentOnPostInCommunityDataModelResponse? data,
  }) = _CreateCommentOnPostInCommunityModelResponse;

  factory CreateCommentOnPostInCommunityModelResponse.fromJson(
          Map<String, dynamic> json) =>
      _$CreateCommentOnPostInCommunityModelResponseFromJson(json);
}

@freezed
abstract class CreateCommentOnPostInCommunityDataModelResponse
    with _$CreateCommentOnPostInCommunityDataModelResponse {
  const factory CreateCommentOnPostInCommunityDataModelResponse({
    int? id,
    String? comment,
    @JsonKey(name: 'doctor_id') int? doctorId,

    /// Doctors named in [comment] (v4 only).
    @JsonKey(fromJson: Mention.listFromJson, toJson: Mention.listToJson)
    List<Mention>? mentions,

    /// v4 only.
    @JsonKey(
      name: 'voice_note',
      fromJson: VoiceNote.fromJson,
      toJson: VoiceNote.toJson,
    )
    VoiceNote? voiceNote,

    /// v4 only.
    @JsonKey(
      fromJson: CommentPicture.listFromJson,
      toJson: CommentPicture.listToJson,
    )
    List<CommentPicture>? images,
  }) = _CreateCommentOnPostInCommunityDataModelResponse;

  factory CreateCommentOnPostInCommunityDataModelResponse.fromJson(
          Map<String, dynamic> json) =>
      _$CreateCommentOnPostInCommunityDataModelResponseFromJson(json);
}
