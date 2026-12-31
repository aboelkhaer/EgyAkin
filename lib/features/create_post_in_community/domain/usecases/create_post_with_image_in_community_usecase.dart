
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../exports.dart';
import '../../../community/data/community_media_files.dart';

class CreatePostWithImageInCommunityUsecase
    implements
        BaseUseCase<CreatePostWithImageInCommunityUsecaseInput,
            CreatePostInCommunityModelResponse> {
  final CreatePostInCommunityRepository repository;

  CreatePostWithImageInCommunityUsecase(this.repository);

  @override
  Future<Either<Failure, CreatePostInCommunityModelResponse>> execute(
    CreatePostWithImageInCommunityUsecaseInput input,
  ) async {
    return await repository.createPostWithImageInCommunity(
      images: input.images,
      postContent: input.postContent,
      mediaType: input.mediaType,
      visibility: input.visibility,
      groupId: input.groupId,
      upload: input.upload,
    );
  }
}

class CreatePostWithImageInCommunityUsecaseInput {
  final CommunityUpload upload;
  final String? postContent;
  final List<MultipartFile> images;
  final String mediaType;
  final String visibility;
  final String? groupId;

  CreatePostWithImageInCommunityUsecaseInput(
      {required this.postContent,
      required this.images,
      required this.mediaType,
      required this.visibility,
      required this.groupId,
      this.upload = CommunityUpload.none});
}
