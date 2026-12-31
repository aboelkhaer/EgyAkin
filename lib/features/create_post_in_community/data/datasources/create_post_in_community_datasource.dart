import 'dart:developer';

import 'package:dio/dio.dart';

import '../../../../exports.dart';
import '../../../community/data/community_media_files.dart';

abstract class CreatePostInCommunityDatasource {
  Future<CreatePostInCommunityModelResponse> createPostWithImageInCommunity({
    required List<MultipartFile> images,
    required String? postContent,
    required String mediaType,
    required String visibility,
    required String? groupId,
    CommunityUpload upload = CommunityUpload.none,
  });
  Future<CreatePostInCommunityModelResponse> createPostWithTextInCommunity({
    required String postContent,
    required String? mediaType,
    required String visibility,
    required String? groupId,
    required PollModel? pollModel,
    CommunityUpload upload = CommunityUpload.none,
  });
  Future<EditPostInCommunityModelResponse> editPostWithImageInCommunity({
    required List<MultipartFile> images,
    required String? postContent,
    required String mediaType,
    required String visibility,
    required String? groupId,
    required String postId,
    required List<String> existingMediaPath,
    CommunityUpload upload = CommunityUpload.none,
  });
  Future<EditPostInCommunityModelResponse> editPostWithTextInCommunity({
    required String postContent,
    required String? mediaType,
    required String visibility,
    required String? groupId,
    required String postId,
    required PollModel? pollModel,
    CommunityUpload upload = CommunityUpload.none,
  });
}

class CreatePostInCommunityDatasourceImpl
    implements CreatePostInCommunityDatasource {
  final ApiServices _apiServices;

  CreatePostInCommunityDatasourceImpl(this._apiServices);

  /// The fields of a post beside its voice note. A poll is written the way
  /// the server reads one from a form.
  static FormData _form({
    required String? postContent,
    required String? mediaType,
    required String visibility,
    required String? groupId,
    required CommunityUpload upload,
    List<MultipartFile> images = const [],
    List<String> existingMediaPath = const [],
    PollModel? poll,
  }) {
    final form = FormData();
    form.fields.addAll([
      if (postContent != null) MapEntry('content', postContent),
      if (mediaType != null) MapEntry('media_type', mediaType),
      MapEntry('visibility', visibility),
      if (groupId != null) MapEntry('group_id', groupId),
      for (final path in existingMediaPath)
        MapEntry('existing_media_path[]', path),
      if (poll != null && poll.hasQuestion) ...[
        MapEntry('poll[question]', poll.question!),
        for (final option in poll.options ?? const <String>[])
          MapEntry('poll[options][]', option),
        for (final (key, value) in [
          ('allow_multiple_choice', poll.allowMultipleChoices),
          ('allow_add_options', poll.allowAddOptions),
          ('show_names', poll.showNames),
        ])
          if (value != null) MapEntry('poll[$key]', value ? '1' : '0'),
      ],
    ]);
    form.files.addAll([
      for (final image in images) MapEntry('media_path[]', image),
    ]);
    upload.addTo(form);
    return form;
  }

  @override
  Future<CreatePostInCommunityModelResponse> createPostWithImageInCommunity({
    required List<MultipartFile> images,
    required String? postContent,
    required String mediaType,
    required String visibility,
    required String? groupId,
    CommunityUpload upload = CommunityUpload.none,
  }) => upload.isEmpty
      ? _apiServices.createPostWithImageInCommunity(
          postContent,
          mediaType,
          visibility,
          groupId,
          images,
          upload.onProgress,
        )
      : _apiServices.createPostWithVoiceInCommunity(
          _form(
            postContent: postContent,
            mediaType: mediaType,
            visibility: visibility,
            groupId: groupId,
            images: images,
            upload: upload,
          ),
          upload.onProgress,
        );

  @override
  Future<CreatePostInCommunityModelResponse> createPostWithTextInCommunity({
    required String postContent,
    required String? mediaType,
    required String visibility,
    required String? groupId,
    required PollModel? pollModel,
    CommunityUpload upload = CommunityUpload.none,
  }) => upload.isEmpty
      ? _apiServices.createPostWithTextInCommunity(
          postContent,
          null,
          visibility,
          groupId,
          pollModel?.toJson(),
        )
      : _apiServices.createPostWithVoiceInCommunity(
          _form(
            postContent: postContent,
            mediaType: null,
            visibility: visibility,
            groupId: groupId,
            poll: pollModel,
            upload: upload,
          ),
          upload.onProgress,
        );

  @override
  Future<EditPostInCommunityModelResponse> editPostWithTextInCommunity({
    required String postContent,
    required String? mediaType,
    required String visibility,
    required String? groupId,
    required String postId,
    required PollModel? pollModel,
    CommunityUpload upload = CommunityUpload.none,
  }) {
    log(mediaType.toString());
    return upload.isEmpty
        ? _apiServices.editPostWithTextInCommunity(
            postId,
            postContent,
            mediaType,
            visibility,
            groupId,
            pollModel?.toJson(),
          )
        : _apiServices.editPostWithVoiceInCommunity(
            postId,
            _form(
              postContent: postContent,
              mediaType: mediaType,
              visibility: visibility,
              groupId: groupId,
              poll: pollModel,
              upload: upload,
            ),
            upload.onProgress,
          );
  }

  @override
  Future<EditPostInCommunityModelResponse> editPostWithImageInCommunity({
    required List<MultipartFile> images,
    required String? postContent,
    required String mediaType,
    required String visibility,
    required String? groupId,
    required String postId,
    required List<String> existingMediaPath,
    CommunityUpload upload = CommunityUpload.none,
  }) => upload.isEmpty
      ? _apiServices.editPostWithImageInCommunity(
          postId,
          postContent,
          mediaType,
          visibility,
          groupId,
          images,
          existingMediaPath,
          upload.onProgress,
        )
      : _apiServices.editPostWithVoiceInCommunity(
          postId,
          _form(
            postContent: postContent,
            mediaType: mediaType,
            visibility: visibility,
            groupId: groupId,
            images: images,
            existingMediaPath: existingMediaPath,
            upload: upload,
          ),
          upload.onProgress,
        );
}
