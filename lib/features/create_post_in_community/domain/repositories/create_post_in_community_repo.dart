
import 'package:dio/dio.dart';

import '../../../../exports.dart';
import '../../../community/data/community_media_files.dart';
import 'package:dartz/dartz.dart';

abstract class CreatePostInCommunityRepository {
  Future<Either<Failure, CreatePostInCommunityModelResponse>>
      createPostWithImageInCommunity({
    required List<MultipartFile> images,
    required String? postContent,
    required String mediaType,
    required String visibility,
    required String? groupId,
    CommunityUpload upload = CommunityUpload.none,
  });

  Future<Either<Failure, CreatePostInCommunityModelResponse>>
      createPostWithTextInCommunity({
    required String postContent,
    required String? mediaType,
    required String visibility,
    required String? groupId,
    required PollModel? pollModel,
    CommunityUpload upload = CommunityUpload.none,
  });
  Future<Either<Failure, EditPostInCommunityModelResponse>>
      editPostWithImageInCommunity({
    required List<MultipartFile> images,
    required String? postContent,
    required String mediaType,
    required String visibility,
    required String? groupId,
    required String postId,
    required List<String> existingMediaPath,
    CommunityUpload upload = CommunityUpload.none,
  });
  Future<Either<Failure, EditPostInCommunityModelResponse>>
      editPostWithTextInCommunity({
    required String postContent,
    required String? mediaType,
    required String visibility,
    required String? groupId,
    required String postId,
    required PollModel? pollModel,
    CommunityUpload upload = CommunityUpload.none,
  });
}
