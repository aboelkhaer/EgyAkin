import 'package:dartz/dartz.dart';
import '../../../../exports.dart';
import '../../../community/data/community_media_files.dart';

class CreateReplyOnCommentInCommunityUsecase
    implements
        BaseUseCase<CreateReplyOnCommentInCommunityUsecaseInput,
            CreateReplyOnCommentInCommunityModelResponse> {
  final ShowSingleFeedRepository repository;

  CreateReplyOnCommentInCommunityUsecase(this.repository);

  @override
  Future<Either<Failure, CreateReplyOnCommentInCommunityModelResponse>> execute(
      CreateReplyOnCommentInCommunityUsecaseInput input) async {
    return await repository.createReplyOnCommentInCommunity(
      postId: input.postId,
      comment: input.comment,
      parentId: input.parentId,
      upload: input.upload,
    );
  }
}

class CreateReplyOnCommentInCommunityUsecaseInput {
  final String postId;
  final String comment;
  final int? parentId;
  final CommunityUpload upload;

  CreateReplyOnCommentInCommunityUsecaseInput({
    required this.postId,
    required this.comment,
    this.parentId,
    this.upload = CommunityUpload.none,
  });
}
