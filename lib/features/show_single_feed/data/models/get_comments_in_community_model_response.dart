// ignore_for_file: invalid_annotation_target
import 'package:egy_akin/features/community/data/models/community_media.dart';
import 'package:egy_akin/features/v4_mentions/data/mention.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../../exports.dart';

part 'get_comments_in_community_model_response.freezed.dart';
part 'get_comments_in_community_model_response.g.dart';

@freezed
abstract class GetCommentsInCommunityModelResponse
    with _$GetCommentsInCommunityModelResponse {
  const factory GetCommentsInCommunityModelResponse({
    bool? value,
    PostCommentsData? data,
    String? message,
  }) = _GetCommentsInCommunityModelResponse;

  factory GetCommentsInCommunityModelResponse.fromJson(
          Map<String, dynamic> json) =>
      _$GetCommentsInCommunityModelResponseFromJson(json);
}

@freezed
abstract class PostCommentsData with _$PostCommentsData {
  const factory PostCommentsData({
    @JsonKey(name: 'current_page') int? currentPage,
    List<CommentModelInCommunity>? data,
    @JsonKey(name: 'first_page_url') String? firstPageUrl,
    int? from,
    @JsonKey(name: 'last_page') int? lastPage,
    @JsonKey(name: 'last_page_url') String? lastPageUrl,
    List<Link>? links,
    @JsonKey(name: 'next_page_url') String? nextPageUrl,
    String? path,
    @JsonKey(name: 'per_page') int? perPage,
    @JsonKey(name: 'prev_page_url') String? prevPageUrl,
    int? to,
    int? total,
  }) = _PostCommentsData;

  factory PostCommentsData.fromJson(Map<String, dynamic> json) =>
      _$PostCommentsDataFromJson(json);
}

@freezed
abstract class CommentModelInCommunity with _$CommentModelInCommunity {
  const factory CommentModelInCommunity({
    int? id,
    @JsonKey(name: 'feed_post_id') int? feedPostId,
    @JsonKey(name: 'doctor_id') int? doctorId,
    String? comment,
    @JsonKey(name: 'parent_id') int? parentId,
    @JsonKey(name: 'created_at') String? createdAt,
    @JsonKey(name: 'updated_at') String? updatedAt,

    /// When the author last corrected it (v4 only).
    @JsonKey(name: 'edited_at') String? editedAt,
    @JsonKey(name: 'likes_count') int? likesCount,
    @JsonKey(name: 'replies_count') int? repliesCount,
    bool? isLiked,
    DoctorModel? doctor,
    List<CommentModelInCommunity>? replies,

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
  }) = _CommentModelInCommunity;

  factory CommentModelInCommunity.fromJson(Map<String, dynamic> json) =>
      _$CommentModelInCommunityFromJson(json);
}
