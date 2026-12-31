import 'package:dartz/dartz.dart';

import '../../../../exports.dart';
import '../../../community/data/community_media_files.dart';

class CreatePostWithTextInCommunityUsecase
    implements
        BaseUseCase<CreatePostWithTextInCommunityUsecaseInput,
            CreatePostInCommunityModelResponse> {
  final CreatePostInCommunityRepository repository;

  CreatePostWithTextInCommunityUsecase(this.repository);

  @override
  Future<Either<Failure, CreatePostInCommunityModelResponse>> execute(
    CreatePostWithTextInCommunityUsecaseInput input,
  ) async {
    return await repository.createPostWithTextInCommunity(
      postContent: input.postContent,
      mediaType: input.mediaType,
      visibility: input.visibility,
      groupId: input.groupId,
      pollModel: input.pollModel,
      upload: input.upload,
    );
  }
}

class CreatePostWithTextInCommunityUsecaseInput {
  final CommunityUpload upload;
  final String postContent;
  final String? mediaType;
  final String visibility;
  final String? groupId;
  final PollModel? pollModel;

  CreatePostWithTextInCommunityUsecaseInput({
    required this.postContent,
    required this.mediaType,
    required this.visibility,
    required this.groupId,
    required this.pollModel,
    this.upload = CommunityUpload.none,
  });
}
