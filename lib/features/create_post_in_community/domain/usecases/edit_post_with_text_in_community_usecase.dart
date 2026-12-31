import 'package:dartz/dartz.dart';
import '../../../../exports.dart';
import '../../../community/data/community_media_files.dart';

class EditPostWithTextInCommunityUsecase
    implements
        BaseUseCase<EditPostWithTextInCommunityUsecaseInput,
            EditPostInCommunityModelResponse> {
  final CreatePostInCommunityRepository repository;

  EditPostWithTextInCommunityUsecase(this.repository);

  @override
  Future<Either<Failure, EditPostInCommunityModelResponse>> execute(
    EditPostWithTextInCommunityUsecaseInput input,
  ) async {
    return await repository.editPostWithTextInCommunity(
      postContent: input.postContent,
      mediaType: input.mediaType,
      visibility: input.visibility,
      groupId: input.groupId,
      postId: input.postId,
      pollModel: input.pollModel,
      upload: input.upload,
    );
  }
}

class EditPostWithTextInCommunityUsecaseInput {
  final CommunityUpload upload;
  final String postId;
  final String postContent;
  final String? mediaType;
  final String visibility;
  final String? groupId;
  final PollModel? pollModel;

  EditPostWithTextInCommunityUsecaseInput({
    required this.postContent,
    required this.mediaType,
    required this.visibility,
    required this.groupId,
    required this.postId,
    required this.pollModel,
    this.upload = CommunityUpload.none,
  });
}
