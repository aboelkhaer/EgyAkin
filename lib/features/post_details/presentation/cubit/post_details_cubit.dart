import 'package:egy_akin/app/shared/functions/animate_to_bottom_of_screen.dart';
import '../../../../exports.dart';

class PostDetailsCubit extends SafeCubit<PostDetailsState> {
  PostDetailsCubit(
    this._getPostCommentsUsecase,
    this._deletePostCommentUsecase,
    this._addCommentOnPostUsecase,
  ) : super(const PostDetailsState.initial());
  static PostDetailsCubit get(context) => BlocProvider.of(context);
  final GetPostCommentsUsecase _getPostCommentsUsecase;
  final DeletePostCommentUsecase _deletePostCommentUsecase;
  final AddCommentOnPostUsecase _addCommentOnPostUsecase;
  ScrollController postDetailsScrollController = ScrollController();
  String newComment = '';

  getPostComments(String postId) async {
    emit(const PostDetailsState.loading());
    final result = await _getPostCommentsUsecase.execute(postId);

    result.fold(
      (l) {
        emit(PostDetailsState.error(l.message));
      },
      (result) async {
        emit(PostDetailsState.loaded(result.data ?? []));
      },
    );
  }

  void deletePostComment(String commentId) async {
    final result = await _deletePostCommentUsecase.execute(commentId);

    result.fold(
      (l) {
        emit(PostDetailsState.error(l.message));
      },
      (result) async {
        state.maybeMap(
          loaded: (value) {
            final updatedComments = value.comments
                .where((comment) => comment.id.toString() != commentId)
                .toList();
            emit(PostDetailsState.loaded(updatedComments));
          },
          orElse: () => state,
        );
      },
    );
  }

  void addCommentOnPost(String postId) async {
    if (newComment.trim() != '') {
      emit(const PostDetailsState.loading());
      final result = await _addCommentOnPostUsecase.execute(
        AddCommentOnPostUseCaseInput(
          postId: postId,
          content: newComment,
        ),
      );

      result.fold(
        (l) {
          emit(PostDetailsState.error(l.message));
        },
        (result) async {
          newComment = '';
          final getCommentsResult =
              await _getPostCommentsUsecase.execute(postId);
          getCommentsResult.fold(
            (l) {
              emit(PostDetailsState.error(l.message));
            },
            (r) {
              emit(PostDetailsState.loaded(r.data!));
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (postDetailsScrollController.hasClients) {
                  animateToBottomOfScreen(postDetailsScrollController);
                }
              });
            },
          );
        },
      );
    }
  }
}
