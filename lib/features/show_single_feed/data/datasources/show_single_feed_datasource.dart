import 'package:dio/dio.dart';
import 'package:egy_akin/features/show_single_feed/data/models/get_post_by_id_model_response.dart';

import '../../../../exports.dart';
import '../../../community/data/community_media_files.dart';

abstract class ShowSingleFeedDatasource {
  Future<GetCommentsInCommunityModelResponse> getCommentsInCommunity({
    required String postId,
    required int page,
  });
  Future<AddLikeOrUnlikeOnCommentInCommunityModelResponse>
      addLikeOrUnlikeOnCommentInCommunity({
    required String commentId,
    required String status,
  });
  Future<CreateCommentOnPostInCommunityModelResponse>
      createCommentOnPostInCommunity({
    required String postId,
    required String comment,
    required int? parentId,
    CommunityUpload upload = CommunityUpload.none,
  });
  Future<DeleteCommentOnPostInCommunityModelResponse>
      deleteCommentOnPostInCommunity({
    required String commentId,
  });
  Future<CreateReplyOnCommentInCommunityModelResponse>
      createReplyOnCommentInCommunity({
    required String postId,
    required String comment,
    required int? parentId,
    CommunityUpload upload = CommunityUpload.none,
  });
  Future<GetPostByIdModelResponse> getPostById({
    required String postId,
  });
}

class ShowSingleFeedDatasourceImpl implements ShowSingleFeedDatasource {
  final ApiServices _apiServices;

  ShowSingleFeedDatasourceImpl(this._apiServices);

  @override
  Future<GetCommentsInCommunityModelResponse> getCommentsInCommunity({
    required String postId,
    required int page,
  }) async {
    return await _apiServices.getCommentsInCommunity(
      postId,
      page,
    );
  }

  @override
  Future<AddLikeOrUnlikeOnCommentInCommunityModelResponse>
      addLikeOrUnlikeOnCommentInCommunity(
          {required String commentId, required String status}) async {
    return await _apiServices.addLikeAndUnlikeOnCommentInCommunity(
        commentId, status);
  }

  @override
  Future<CreateCommentOnPostInCommunityModelResponse>
      createCommentOnPostInCommunity({
    required String postId,
    required String comment,
    required int? parentId,
    CommunityUpload upload = CommunityUpload.none,
  }) async {
    if (!upload.isEmpty) {
      return _sendWithFiles(postId, comment, parentId, upload);
    }
    return _apiServices.createCommentOnPostInCommunity(
      postId,
      comment,
      parentId,
    );
  }

  /// A comment or a reply with files: the same address, sent as a form. The
  /// words may be empty beside a voice note.
  Future<CreateCommentOnPostInCommunityModelResponse> _sendWithFiles(
    String postId,
    String comment,
    int? parentId,
    CommunityUpload upload,
  ) {
    final form = FormData();
    form.fields.addAll([
      if (comment.isNotEmpty) MapEntry('comment', comment),
      if (parentId != null) MapEntry('parent_id', '$parentId'),
    ]);
    upload.addTo(form);
    return _apiServices.createCommentWithFilesInCommunity(
      postId,
      form,
      upload.onProgress,
    );
  }

  @override
  Future<DeleteCommentOnPostInCommunityModelResponse>
      deleteCommentOnPostInCommunity({required String commentId}) async {
    return await _apiServices.deleteCommentOnPostInCommunity(commentId);
  }

  @override
  Future<CreateReplyOnCommentInCommunityModelResponse>
      createReplyOnCommentInCommunity(
          {required String postId,
          required String comment,
          required int? parentId,
          CommunityUpload upload = CommunityUpload.none}) async {
    if (!upload.isEmpty) {
      final saved = await _sendWithFiles(postId, comment, parentId, upload);
      return CreateReplyOnCommentInCommunityModelResponse(
        message: saved.message,
        data: saved.data,
      );
    }
    return await _apiServices.createReplyOnCommentInCommunity(
        postId, comment, parentId);
  }

  @override
  Future<GetPostByIdModelResponse> getPostById({required String postId}) async {
    return await _apiServices.getPostById(postId);
  }
}
