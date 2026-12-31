
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../exports.dart';
import '../../../community/data/community_media_files.dart';

class EditPostWithImageInCommunityUsecase
    implements
        BaseUseCase<EditPostWithImageInCommunityUsecaseInput,
            EditPostInCommunityModelResponse> {
  final CreatePostInCommunityRepository repository;

  EditPostWithImageInCommunityUsecase(this.repository);

  @override
  Future<Either<Failure, EditPostInCommunityModelResponse>> execute(
    EditPostWithImageInCommunityUsecaseInput input,
  ) async {
    return await repository.editPostWithImageInCommunity(
      postContent: input.postContent,
      mediaType: input.mediaType,
      visibility: input.visibility,
      groupId: input.groupId,
      postId: input.postId,
      images: input.images,
      existingMediaPath: input.existingMediaPath,
      upload: input.upload,
    );
  }
}

class EditPostWithImageInCommunityUsecaseInput {
  final CommunityUpload upload;
  final String postId;
  final String? postContent;
  final List<MultipartFile> images;
  final String mediaType;
  final String visibility;
  final String? groupId;
  final List<String> existingMediaPath;

  EditPostWithImageInCommunityUsecaseInput({
    required this.postContent,
    required this.mediaType,
    required this.visibility,
    required this.groupId,
    required this.postId,
    required this.images,
    required this.existingMediaPath,
    this.upload = CommunityUpload.none,
  });
}
