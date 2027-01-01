
import 'package:egy_akin/features/community_moderation/presentation/blocked_doctor_listener.dart';
import 'package:egy_akin/app/shared/functions/profile_post_counts.dart';
import 'package:egy_akin/app/shared/functions/saved_posts_local_sync.dart';

import '../../../../exports.dart';

class AllDoctorPostsCubit extends SafeCubit<AllDoctorPostsState>
    with BlockedDoctorListener<AllDoctorPostsState> {
  AllDoctorPostsCubit(
      this._getAllDoctorPostsUsecase,
      this._addLikeOnPostUsecase,
      this._saveOrUnsavePostUsecase,
      this._deletePostInFeedsUsecase)
      : super(const AllDoctorPostsState.initial()) {
    listenForBlockedDoctors();
  }
  static AllDoctorPostsCubit get(context) => BlocProvider.of(context);
  final GetAllDoctorPostsUsecase _getAllDoctorPostsUsecase;
  final AddLikeOnPostUsecase _addLikeOnPostUsecase;
  final SaveOrUnsavePostUsecase _saveOrUnsavePostUsecase;
  final DeletePostInFeedsUsecase _deletePostInFeedsUsecase;
  ScrollController? scrollController;

  int currentPage = 1;
  bool isLoadingMoreForScroll = false;
  bool isLastPage = false;

  int changeCounter = 0;

  @override
  void removeItemsOfDoctor(int doctorId) {
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) {
          final page = value.response.data;
          final posts = page?.data ?? const <PostCommunityModel>[];
          final kept =
              posts.where((post) => post.doctor?.id != doctorId).toList();
          if (page == null || kept.length == posts.length) return value;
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
  }

  getAllDoctorPosts(String doctorId) async {
    emit(const AllDoctorPostsState.loading());
    currentPage = 1;
    isLastPage = false;
    isLoadingMoreForScroll = false;
    final result = await _getAllDoctorPostsUsecase.execute(
        GetAllDoctorPostsUsecaseInput(doctorId: doctorId, page: currentPage));
    result.fold(
      (l) {
        emit(AllDoctorPostsState.error(l.message));
      },
      (response) async {
        emit(AllDoctorPostsState.loaded(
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
      loaded: (value) => AllDoctorPostsState.loaded(
        value.response,
        '',
        '',
        false,
        false,
        true,
        changeCounter,
      ),
    ));
    final result = await _getAllDoctorPostsUsecase.execute(
        GetAllDoctorPostsUsecaseInput(doctorId: doctorId, page: page));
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
            emit(AllDoctorPostsState.loaded(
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

    // Store the original state for potential rollback
    final originalState = state;
    bool isCurrentlyLiked = false;
    int? originalLikesCount;

    /// **1️⃣ Optimistically Update UI**
    emit(
      state.maybeMap(
        loaded: (value) {
          final response = value.response;
          if (response.data == null || response.data!.data == null) {
            return value;
          }

          final postList = response.data!.data!;

          /// **Find Post & Update Like Status**
          final updatedPosts = postList.map((post) {
            if (post.id == int.tryParse(postId)) {
              isCurrentlyLiked = post.isLiked ?? false;
              originalLikesCount = post.likesCount ?? 0;

              // Determine new state based on explicit action
              final newLikeStatus = likeOrUnlike == 'like';
              final likesCountChange = newLikeStatus
                  ? (isCurrentlyLiked ? 0 : 1) // Like action
                  : (isCurrentlyLiked ? -1 : 0); // Unlike action

              return post.copyWith(
                isLiked: newLikeStatus,
                likesCount: originalLikesCount! + likesCountChange,
              );
            }
            return post;
          }).toList();

          /// **Update State with a New Instance**
          final updatedResponse = response.copyWith(
            data: response.data!.copyWith(data: updatedPosts),
          );

          return AllDoctorPostsState.loaded(
            updatedResponse,
            '',
            '',
            false,
            false,
            false,
            changeCounter + 1, // Increment changeCounter
          );
        },
        orElse: () => state,
      ),
    );

    /// **2️⃣ Send API Request**
    final result = await _addLikeOnPostUsecase.execute(
      AddLikeOnPostUsecaseInput(
        postId: postId,
        likeOrUnlike: likeOrUnlike,
      ),
    );

    result.fold(
      (failure) {
        /// **3️⃣ Rollback UI on Failure**
        emit(
          originalState.maybeMap(
            loaded: (value) => AllDoctorPostsState.loaded(
              value.response,
              '',
              '',
              false,
              false,
              false,
              changeCounter + 1, // Also increment on rollback
            ),
            orElse: () => originalState,
          ),
        );
      },
      (success) {
        // On success, no need to do anything as we already optimistically updated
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
  }) async {
    // Prevent multiple simultaneous actions
    if (_isUpdatingPostSaveStatus) return false;
    _isUpdatingPostSaveStatus = true;

    bool isCurrentlySaved = false; // Store current save status for rollback
    PostCommunityModel? targetPost;

    /// **1️⃣ Optimistically Update UI**
    emit(
      state.maybeMap(
        loaded: (value) {
          final response = value.response;
          if (response.data == null || response.data!.data == null) {
            debugPrint("[Save] ❌ No data found in response");
            return value;
          }

          final postList = response.data!.data!;

          /// **Find Post & Update Save Status**
          final updatedPosts = postList.map((post) {
            if (post.id == int.tryParse(postId)) {
              isCurrentlySaved = post.isSaved ?? false;
              targetPost = post;

              // Determine new state based on explicit action
              final newSavedStatus = saveOrUnsave == 'save';
              debugPrint(
                  "[Save] 🔄 Changing save status from $isCurrentlySaved to $newSavedStatus");

              return post.copyWith(
                isSaved: newSavedStatus,
              );
            }
            return post;
          }).toList();

          /// **Update State with a New Instance**
          final updatedResponse = response.copyWith(
            data: response.data!.copyWith(data: [...updatedPosts]),
          );

          debugPrint("[Save] ✅ UI Updated Optimistically");
          return AllDoctorPostsState.loaded(
            updatedResponse,
            '',
            '',
            false,
            false,
            false,
            changeCounter,
          );
        },
        orElse: () => state,
      ),
    );

    if (targetPost != null) {
      SavedPostsLocalSync.apply(
        saveOrUnsave: saveOrUnsave,
        post: targetPost!,
      );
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

        /// **3️⃣ Rollback UI on Failure**
        emit(
          state.maybeMap(
            loaded: (value) {
              final response = value.response;
              if (response.data == null || response.data!.data == null) {
                return value;
              }

              final postList = response.data!.data!;

              /// **Revert Save Status**
              final revertedPosts = postList.map((post) {
                if (post.id == int.tryParse(postId)) {
                  debugPrint(
                      "[Save] ↩️ Reverting to original save status: $isCurrentlySaved");
                  return post.copyWith(
                    isSaved: isCurrentlySaved,
                  );
                }
                return post;
              }).toList();

              /// **Update State with Reverted Data**
              final revertedResponse = response.copyWith(
                data: response.data!.copyWith(data: [...revertedPosts]),
              );

              debugPrint("[Save] 🔄 Rollback UI Due to API Failure");
              return AllDoctorPostsState.loaded(
                revertedResponse,
                '',
                '',
                false,
                false,
                false,
                changeCounter,
              );
            },
            orElse: () => state,
          ),
        );
        ProfilePostCounts.revertSaveOrUnsave(saveOrUnsave);
        if (targetPost != null) {
          SavedPostsLocalSync.revert(
            saveOrUnsave: saveOrUnsave,
            post: targetPost!,
          );
        }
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
    var wasSaved = false;
    state.maybeWhen(
      orElse: () {},
      loaded: (response, _, __, ___, ____, _____, ______) {
        for (final post in response.data?.data ?? const []) {
          if (post.id.toString() == postId) {
            wasSaved = post.isSaved ?? false;
            break;
          }
        }
      },
    );

    postIdDeleted = postId;
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) => AllDoctorPostsState.loaded(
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
            loaded: (value) => AllDoctorPostsState.loaded(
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
        ProfilePostCounts.onOwnPostDeleted(wasSaved: wasSaved);

        emit(
          state.maybeMap(
            orElse: () => state,
            loaded: (value) => AllDoctorPostsState.loaded(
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
