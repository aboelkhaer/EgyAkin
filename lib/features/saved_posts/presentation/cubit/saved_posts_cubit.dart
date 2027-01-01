import 'package:egy_akin/features/community_moderation/presentation/blocked_doctor_listener.dart';
import 'package:egy_akin/app/shared/functions/profile_post_counts.dart';
import 'package:egy_akin/features/saved_posts/presentation/cubit/saved_posts_state.dart';

import '../../../../exports.dart';

class SavedPostsCubit extends SafeCubit<SavedPostsState>
    with BlockedDoctorListener<SavedPostsState> {
  SavedPostsCubit(
      this._getSavedPostsUsecase,
      this._addLikeOnPostUsecase,
      this._saveOrUnsavePostUsecase,
      this._deletePostInFeedsUsecase)
      : super(const SavedPostsState.initial()) {
    listenForBlockedDoctors();
  }

  /// Signing out closes this cubit while a request may still be running.
  @override
  void emit(SavedPostsState state) {
    if (!isClosed) super.emit(state);
  }

  static SavedPostsCubit get(context) => BlocProvider.of(context);

  final GetSavedPostsUsecase _getSavedPostsUsecase;
  final AddLikeOnPostUsecase _addLikeOnPostUsecase;
  final SaveOrUnsavePostUsecase _saveOrUnsavePostUsecase;
  final DeletePostInFeedsUsecase _deletePostInFeedsUsecase;
  ScrollController? scrollController;

  int currentPage = 1;
  bool isLoadingMoreForScroll = false;
  bool isLastPage = false;

  int changeCounter = 0;
  String _doctorId = '';

  bool get hasLoadedList => state.maybeWhen(
        loaded: (_, __, ___, ____, _____, ______, _______) => true,
        orElse: () => false,
      );

  Future<void> ensureSavedPostsLoaded(String doctorId) async {
    if (hasLoadedList) return;
    await getSavedPosts(doctorId);
  }

  void upsertSavedPost(PostCommunityModel post) {
    if (post.id == null) return;
    final savedPost = post.copyWith(isSaved: true);
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) {
          final data = value.response.data;
          if (data == null) return value;
          final list = [...(data.data ?? const <PostCommunityModel>[])];
          final id = savedPost.id.toString();
          final existed = list.any((p) => p.id.toString() == id);
          list.removeWhere((p) => p.id.toString() == id);
          list.insert(0, savedPost);
          changeCounter++;
          final total = data.total;
          return SavedPostsState.loaded(
            value.response.copyWith(
              data: data.copyWith(
                data: list,
                total: existed || total == null ? total : total + 1,
              ),
            ),
            '',
            '',
            false,
            false,
            false,
            changeCounter,
          );
        },
      ),
    );
  }

  void removeSavedPost(String postId) {
    if (postId.isEmpty || postId == 'null') return;
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) {
          final data = value.response.data;
          if (data == null) return value;
          final list = [...(data.data ?? const <PostCommunityModel>[])];
          final index = list.indexWhere((p) => p.id.toString() == postId);
          if (index < 0) return value;
          list.removeAt(index);
          changeCounter++;
          final total = data.total;
          return SavedPostsState.loaded(
            value.response.copyWith(
              data: data.copyWith(
                data: list,
                total: total == null ? null : (total - 1).clamp(0, 1 << 30),
              ),
            ),
            '',
            '',
            false,
            false,
            false,
            changeCounter,
          );
        },
      ),
    );
  }

  @override
  void removeItemsOfDoctor(int doctorId) {
    var reload = false;
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) {
          final page = value.response.data;
          final posts = page?.data ?? const <PostCommunityModel>[];
          final kept =
              posts.where((post) => post.doctor?.id != doctorId).toList();
          if (page == null || kept.length == posts.length) return value;
          reload = kept.length < kReloadBelowPosts &&
              (page.lastPage ?? 1) > currentPage;
          return value.copyWith(
            response: value.response.copyWith(
              data: page.copyWith(data: kept),
            ),
            snackBarMessage: '',
            dialogMessage: '',
            changeCounter: ++changeCounter,
          );
        },
      ),
    );
    if (reload) getSavedPosts(_doctorId);
  }

  Future<void> getSavedPosts(String doctorId) async {
    _doctorId = doctorId;
    emit(const SavedPostsState.loading());
    currentPage = 1;
    isLastPage = false;
    isLoadingMoreForScroll = false;
    final result = await _getSavedPostsUsecase.execute(
        GetSavedPostsUsecaseInput(doctorId: doctorId, page: currentPage));
    result.fold(
      (l) {
        emit(SavedPostsState.error(l.message));
      },
      (response) async {
        emit(SavedPostsState.loaded(
          response,
          '',
          '',
          false,
          false,
          false,
          changeCounter,
        ));
      },
    );
  }

  void loadMoreFeeds(String doctorId) async {
    final page = ++currentPage;
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => SavedPostsState.loaded(
        value.response,
        '',
        '',
        false,
        false,
        true,
        changeCounter,
      ),
    ));
    final result = await _getSavedPostsUsecase.execute(
        GetSavedPostsUsecaseInput(doctorId: doctorId, page: page));
    // The list was read again from its start meanwhile.
    if (page != currentPage || isClosed) return;
    isLoadingMoreForScroll = false;
    result.fold(
      (l) {
        currentPage--;
        // The posts already read stay. The next scroll asks again.
        emit(state.maybeMap(
          orElse: () => state,
          loaded: (value) =>
              value.copyWith(snackBarMessage: l.message, isSeeMore: false),
        ));
      },
      (loadMoreFeeds) async {
        final currentState = state;
        currentState.when(
          initial: () {},
          loading: () {},
          loaded: (
            response,
            snackBarMessage,
            dialogMessage,
            isDeletePostLoading,
            isDeletePostLoaded,
            isSeeMore,
            changeCounter,
          ) {
            final updatedData = response.copyWith(
              data: response.data?.copyWith(
                data: [...?response.data?.data, ...?loadMoreFeeds.data?.data],
              ),
            );
            final lastPage = response.data?.lastPage;
            isLastPage = lastPage == null || page >= lastPage;
            emit(SavedPostsState.loaded(
              updatedData,
              '',
              '',
              false,
              false,
              false,
              changeCounter,
            ));
          },
          error: (error) {},
        );
      },
    );
  }

  bool _isUpdatingPostLikeStatus = false;

  /// False when the like was not taken: refused, or one is still on its way.
  Future<bool> addLikeOrUnlikeOnPost(
    String postId, {
    required String likeOrUnlike, // 'like' or 'unlike' (required)
  }) async {
    if (_isUpdatingPostLikeStatus) return false;
    _isUpdatingPostLikeStatus = true;

    bool isCurrentlyLiked = false;
    int currentLikesCount = 0; // Changed to non-nullable with default value

    /// 1️⃣ Optimistic UI Update
    emit(
      state.maybeMap(
        loaded: (value) {
          final response = value.response;
          if (response.data == null || response.data!.data == null) {
            return value;
          }

          final postList = response.data!.data!;

          final updatedPosts = postList.map((post) {
            if (post.id == int.tryParse(postId)) {
              isCurrentlyLiked = post.isLiked ?? false;
              currentLikesCount = post.likesCount ?? 0; // Ensure non-null value

              // Calculate new state based on explicit action
              final newLikeStatus = likeOrUnlike == 'like';
              final likesCountChange = newLikeStatus
                  ? (isCurrentlyLiked ? 0 : 1) // Like action
                  : (isCurrentlyLiked ? -1 : 0); // Unlike action

              return post.copyWith(
                isLiked: newLikeStatus,
                likesCount: currentLikesCount + likesCountChange, // Now safe
              );
            }
            return post;
          }).toList();

          final updatedResponse = response.copyWith(
            data: response.data!.copyWith(data: updatedPosts),
          );

          return SavedPostsState.loaded(
            updatedResponse,
            '',
            '',
            false,
            false,
            false,
            changeCounter + 1, // Increment to ensure UI update
          );
        },
        orElse: () => state,
      ),
    );

    /// 2️⃣ API Request
    final result = await _addLikeOnPostUsecase.execute(
      AddLikeOnPostUsecaseInput(
        postId: postId,
        likeOrUnlike: likeOrUnlike,
      ),
    );

    result.fold(
      (failure) {
        /// 3️⃣ Rollback on Failure
        emit(
          state.maybeMap(
            loaded: (value) {
              final response = value.response;
              if (response.data == null || response.data!.data == null) {
                return value;
              }

              final revertedPosts = response.data!.data!.map((post) {
                if (post.id == int.tryParse(postId)) {
                  return post.copyWith(
                    isLiked: isCurrentlyLiked,
                    likesCount: currentLikesCount, // Now using non-null value
                  );
                }
                return post;
              }).toList();

              final revertedResponse = response.copyWith(
                data: response.data!.copyWith(data: revertedPosts),
              );

              return SavedPostsState.loaded(
                revertedResponse,
                '',
                '',
                false,
                false,
                false,
                changeCounter + 1,
              );
            },
            orElse: () => state,
          ),
        );
      },
      (success) {
        // Success case - no action needed
      },
    );

    _isUpdatingPostLikeStatus = false;
    return result.isRight();
  }

  bool _isUpdatingPostSaveStatus =
      false; // Private flag to prevent multiple simultaneous actions

  /// False when it was not taken: refused, or one is still on its way.
  Future<bool> addSaveOrUnsaveOnPost(
    String postId, {
    required String saveOrUnsave, // 'save' or 'unsave' (required)
    PostCommunityModel? post,
  }) async {
    // Prevent multiple simultaneous actions
    if (_isUpdatingPostSaveStatus) return false;
    _isUpdatingPostSaveStatus = true;

    PostCommunityModel? targetPost;
    state.maybeWhen(
      orElse: () {},
      loaded: (response, _, __, ___, ____, _____, ______) {
        for (final post in response.data?.data ?? const []) {
          if (post.id.toString() == postId) {
            targetPost = post;
            break;
          }
        }
      },
    );
    targetPost ??= post;

    if (targetPost != null) {
      if (saveOrUnsave == 'save') {
        upsertSavedPost(targetPost!);
      } else {
        removeSavedPost(postId);
      }
    }

    ProfilePostCounts.onSaveOrUnsave(saveOrUnsave);

    /// **2️⃣ Send API Request**
    debugPrint("[Save] 📡 Sending $saveOrUnsave request for post $postId");
    final result = await _saveOrUnsavePostUsecase.execute(
      SaveOrUnsavePostUsecaseInput(
        postId: postId,
        saveOrUnsave: saveOrUnsave,
      ),
    );

    result.fold(
      (failure) {
        debugPrint("[Save] ❌ API Failed: ${failure.message}");
        if (targetPost != null) {
          if (saveOrUnsave == 'save') {
            removeSavedPost(postId);
          } else {
            upsertSavedPost(targetPost!);
          }
        }
        ProfilePostCounts.revertSaveOrUnsave(saveOrUnsave);
      },
      (success) {
        debugPrint("[Save] ✅ API Success: $saveOrUnsave applied successfully");
      },
    );

    _isUpdatingPostSaveStatus = false; // Reset the flag
    debugPrint("[Save] 🏁 Operation completed for post $postId");
    return result.isRight();
  }

  String postIdDeleted = '';
  Future<void> deletePost(String postId) async {
    // Step 1: Delete the post using your Cubit or repository

    postIdDeleted = postId;
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) => SavedPostsState.loaded(
          value.response,
          '',
          '',
          true,
          false,
          false,
          changeCounter,
        ),
      ),
    );

    final deleteResult = await _deletePostInFeedsUsecase.execute(
      postId,
    );
    deleteResult.fold(
      (failure) {
        emit(
          state.maybeMap(
            orElse: () => state,
            loaded: (value) => SavedPostsState.loaded(
              value.response,
              failure.message,
              '',
              false,
              false,
              false,
              changeCounter,
            ),
          ),
        );
      },
      (success) {
        // delete post from the list
        ProfilePostCounts.onOwnPostDeleted(wasSaved: true);

        emit(
          state.maybeMap(
            orElse: () => state,
            loaded: (value) => SavedPostsState.loaded(
              value.response.copyWith(
                data: value.response.data!.copyWith(
                  data: value.response.data!.data!
                      .where((element) => element.id.toString() != postId)
                      .toList(),
                ),
              ),
              success.message.toString(),
              '',
              false,
              true,
              false,
              changeCounter,
            ),
          ),
        );
      },
    );
    postIdDeleted = '';
  }
}
