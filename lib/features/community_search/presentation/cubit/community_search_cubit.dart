import 'package:egy_akin/features/community_moderation/presentation/blocked_doctor_listener.dart';
import 'package:egy_akin/app/shared/functions/profile_post_counts.dart';
import 'package:egy_akin/app/shared/functions/saved_posts_local_sync.dart';
import 'package:egy_akin/features/community/data/community_api.dart';
import 'package:egy_akin/features/community_search/presentation/cubit/community_search_state.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_profile_models.dart';

import '../../../../exports.dart';

class CommunitySearchCubit extends SafeCubit<CommunitySearchState>
    with BlockedDoctorListener<CommunitySearchState> {
  CommunitySearchCubit(
      this._getResponseOfSearchInCommunityUsecase,
      this._addLikeOnPostUsecase,
      this._saveOrUnsavePostUsecase,
      {CommunityApi? communityApi})
      : _communityApi = communityApi,
        super(const CommunitySearchState.initial()) {
    listenForBlockedDoctors();
  }
  static CommunitySearchCubit get(context) => BlocProvider.of(context);
  final GetResponseOfSearchInCommunityUsecase
      _getResponseOfSearchInCommunityUsecase;
  final AddLikeOnPostUsecase _addLikeOnPostUsecase;
  final SaveOrUnsavePostUsecase _saveOrUnsavePostUsecase;
  bool isSearchContentEmpty = true;
  Timer? _debounce;
  final CommunityApi? _communityApi;

  /// The doctors who match [shownQuery], found together with its posts.
  final ValueNotifier<List<DoctorCard>> people = ValueNotifier(const []);

  /// From the first letter typed until its results are on the page.
  final ValueNotifier<bool> searching = ValueNotifier(false);

  /// The words the results on the page are for; [searchValue] may be ahead.
  String shownQuery = '';

  /// How long ready posts wait for the doctors, so both show at once.
  static const peopleWait = Duration(milliseconds: 800);

  /// Goes up with each search; an answer to an older one is dropped.
  int _request = 0;

  String? searchValue;

  bool isLoadingMoreForScroll = false;
  bool isLastPage = false;
  // ScrollController? scrollController;
  int currentPage = 1;
  int changeCounter = 0;

  /// The first search of a page opened with its words: nothing of a search
  /// before stays on it.
  void openWith(String value) {
    isSearchContentEmpty = false;
    searchValue = value;
    _search(const Duration(milliseconds: 100), fresh: true);
  }

  /// Searches [searchValue] once the typing stops. Results already on the
  /// page stay there until the new ones come.
  void getResponseOfSearchInCommunity([int milliseconds = 500]) {
    searching.value = true;
    _search(Duration(milliseconds: milliseconds));
  }

  void _search(Duration wait, {bool fresh = false}) {
    currentPage = 1;
    isLastPage = false;
    isLoadingMoreForScroll = false;
    final request = ++_request;
    _debounce?.cancel();
    _debounce = Timer(wait, () async {
      final query = searchValue ?? '';
      searching.value = true;
      final keepsResults =
          !fresh && state.maybeMap(orElse: () => false, loaded: (_) => true) &&
              shownQuery.isNotEmpty;
      if (!keepsResults) emit(const CommunitySearchState.loading());

      final doctors = _findPeople(query);
      final result = await _getResponseOfSearchInCommunityUsecase.execute(
        GetResponseOfSearchInCommunityUsecaseInput(
          page: 1,
          searchContent: query,
        ),
      );
      if (isClosed || request != _request) return;

      await result.fold((l) async {
        searching.value = false;
        emit(CommunitySearchState.error(l.message));
      }, (response) async {
        final found = await doctors
            .then<List<DoctorCard>?>((list) => list)
            .timeout(peopleWait, onTimeout: () => null);
        if (isClosed || request != _request) return;
        people.value = found ?? const [];
        shownQuery = query;
        searching.value = false;
        emit(CommunitySearchState.loaded(
          '',
          '',
          response,
          false,
          ++changeCounter,
        ));
        if (found != null) return;
        final late = await doctors;
        if (!isClosed && request == _request) people.value = late;
      });
    });
  }

  Future<List<DoctorCard>> _findPeople(String typed) async {
    final query = typed.trim();
    // A hashtag is never a name.
    if (query.length < 2 || query.startsWith('#')) return const [];
    final api = _communityApi ??
        (sl.isRegistered<CommunityApi>() ? sl<CommunityApi>() : null);
    try {
      return await api?.people(query) ?? const [];
    } catch (_) {
      // The posts are still there; typing again asks again.
      return const [];
    }
  }

  void _stopSearching() {
    _debounce?.cancel();
    _request++;
    searching.value = false;
    people.value = const [];
    shownQuery = '';
  }

  @override
  Future<void> close() async {
    _debounce?.cancel();
    await super.close();
    people.dispose();
    searching.dispose();
  }

  void loadMorePosts(String searchContent) async {
    if (isLastPage) return;

    final request = _request;
    currentPage++;
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => CommunitySearchState.loaded(
        '',
        '',
        value.response,
        true, // Set isSeeMore to true to show a loading indicator
        changeCounter,
      ),
    ));

    final result = await _getResponseOfSearchInCommunityUsecase.execute(
      GetResponseOfSearchInCommunityUsecaseInput(
        page: currentPage,
        searchContent: searchContent,
      ),
    );
    // Other words were searched meanwhile.
    if (isClosed || request != _request) return;

    result.fold(
      (l) {
        currentPage--; // Roll back the page increment if the API call fails
        emit(CommunitySearchState.error(l.message));
      },
      (loadMorePosts) {
        final currentState = state;
        currentState.when(
          initial: () {},
          loading: () {},
          loaded: (
            snackBarMessage,
            dialogMessage,
            response,
            isSeeMore,
            changeCounter,
          ) {
            // Check if the new data is empty
            if (loadMorePosts.data?.data?.isEmpty ?? true) {
              // No more posts to load, set isLastPage to true
              isLastPage = true;
              isLoadingMoreForScroll = false;

              // Emit the current state without updating the data
              emit(CommunitySearchState.loaded(
                '',
                '',
                response,
                false,
                changeCounter,
              ));
            } else {
              // Merge the new data with the existing data
              final updatedData = response.copyWith(
                data: response.data?.copyWith(
                  data: [
                    ...(response.data?.data ?? []),
                    ...(loadMorePosts.data?.data ?? []),
                  ],
                ),
              );

              // Check if this is the last page
              isLastPage = (response.data?.lastPage != null &&
                  currentPage >= response.data!.lastPage!);
              isLoadingMoreForScroll = false;

              // Emit the updated state
              emit(CommunitySearchState.loaded(
                '',
                '',
                updatedData,
                false,
                changeCounter,
              ));
            }
          },
          error: (error) {},
        );
      },
    );
  }

  /// The search box was emptied.
  resetPostsList() {
    _stopSearching();
    emit(
      state.maybeMap(
        orElse: () => state,
        loading: (_) => const CommunitySearchState.initial(),
        loaded: (value) {
          final emptyResponse = value.response.copyWith(
            data: value.response.data?.copyWith(
                  data: [],
                ) ??
                const GetPostsCommunityDataModelResponse(data: []),
          );

          return CommunitySearchState.loaded(
            '',
            '',
            emptyResponse,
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
    if (people.value.any((d) => d.id == doctorId)) {
      people.value = [
        for (final d in people.value)
          if (d.id != doctorId) d,
      ];
    }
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
    if (reload) getResponseOfSearchInCommunity(0);
  }

  void clearSearchResults() {
    searchValue = null;
    isSearchContentEmpty = true;
    currentPage = 1;
    isLastPage = false;
    isLoadingMoreForScroll = false;
    _stopSearching();
    emit(const CommunitySearchState.initial());
  }

  bool _isUpdatingPostLikeStatus = false;

  /// False when the like was not taken: refused, or one is still on its way.
  Future<bool> addLikeOrUnlikeOnPost(
    String postId, {
    required String likeOrUnlike, // 'like' or 'unlike' (required)
  }) async {
    // Prevent multiple simultaneous actions
    if (_isUpdatingPostLikeStatus) return false;
    _isUpdatingPostLikeStatus = true;

    // Store the current like status for rollback in case of failure
    bool isCurrentlyLiked = false;
    int? currentLikesCount;

    /// 1️⃣ Optimistic UI Update
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) {
          final response = value.response;

          // Null checks for response data structure
          if (response.data == null || response.data!.data == null) {
            return value;
          }

          final postList = response.data!.data!;

          // Create updated posts list
          final updatedPosts = postList.map((post) {
            if (post.id.toString() == postId) {
              // Store current values
              isCurrentlyLiked = post.isLiked ?? false;
              currentLikesCount = post.likesCount ?? 0;

              // Calculate new state based on explicit action
              final newLikeStatus = likeOrUnlike == 'like';
              final likesCountChange = newLikeStatus
                  ? (isCurrentlyLiked ? 0 : 1) // Like action
                  : (isCurrentlyLiked ? -1 : 0); // Unlike action

              return post.copyWith(
                isLiked: newLikeStatus,
                likesCount: currentLikesCount! + likesCountChange,
              );
            }
            return post;
          }).toList();

          // Update state hierarchy
          final updatedData = response.data!.copyWith(data: updatedPosts);
          final updatedResponse = response.copyWith(data: updatedData);

          return CommunitySearchState.loaded(
            '',
            '',
            updatedResponse,
            false,
            changeCounter,
          );
        },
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
            orElse: () => state,
            loaded: (value) {
              final response = value.response;
              if (response.data == null || response.data!.data == null) {
                return value;
              }

              // Revert to original values
              final revertedPosts = response.data!.data!.map((post) {
                if (post.id.toString() == postId) {
                  return post.copyWith(
                    isLiked: isCurrentlyLiked,
                    likesCount: currentLikesCount,
                  );
                }
                return post;
              }).toList();

              final revertedData = response.data!.copyWith(data: revertedPosts);
              final revertedResponse = response.copyWith(data: revertedData);

              return CommunitySearchState.loaded(
                '',
                '',
                revertedResponse,
                false,
                changeCounter,
              );
            },
          ),
        );
      },
      (success) {
        // Optional success handling can be added here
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
            debugPrint('[Save] ❌ No data found in response');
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
                  '[Save] 🔄 Changing save status from $isCurrentlySaved to $newSavedStatus');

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

          debugPrint('[Save] ✅ UI Updated Optimistically');
          return CommunitySearchState.loaded(
            '',
            '',
            updatedResponse,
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
    debugPrint('[Save] 📡 Sending $saveOrUnsave request for post $postId');
    final result = await _saveOrUnsavePostUsecase.execute(
      SaveOrUnsavePostUsecaseInput(
        postId: postId,
        saveOrUnsave: saveOrUnsave,
      ),
    );

    result.fold(
      (failure) {
        debugPrint('[Save] ❌ API Failed: ${failure.message}');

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
                      '[Save] ↩️ Reverting to original save status: $isCurrentlySaved');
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

              debugPrint('[Save] 🔄 Rollback UI Due to API Failure');
              return CommunitySearchState.loaded(
                '',
                '',
                revertedResponse,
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
        debugPrint('[Save] ✅ API Success: $saveOrUnsave applied successfully');
      },
    );

    _isUpdatingPostSaveStatus = false; // Reset the flag
    debugPrint('[Save] 🏁 Operation completed for post $postId');
    return result.isRight();
  }

  final Set<String> removingPostIds = {};

  Future<void> deletePost(String postId) async {
    var wasSaved = false;
    String? content;
    state.maybeWhen(
      orElse: () {},
      loaded: (_, __, response, ___, ____) {
        for (final post in response.data?.data ?? const []) {
          if (post.id.toString() == postId) {
            wasSaved = post.isSaved ?? false;
            content = post.content;
            break;
          }
        }
      },
    );

    final ok = await sl<CommunityCubit>().deletePost(
      postId,
      wasSaved: wasSaved,
      postContent: content,
      animateInFeed: false,
    );
    if (!ok || isClosed) return;

    // Keep the card mounted so [PostRemovalAnimator] can play.
    removingPostIds.add(postId);
    changeCounter++;
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) => CommunitySearchState.loaded(
          value.snackBarMessage,
          value.dialogMessage,
          value.response,
          value.isSeeMore,
          changeCounter,
        ),
      ),
    );
  }

  void finishRemovingPost(String postId) {
    if (isClosed) return;
    if (!removingPostIds.remove(postId)) return;

    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) {
          final updatedPosts = value.response.data?.data
              ?.where((post) => post.id.toString() != postId)
              .toList();
          changeCounter++;
          return CommunitySearchState.loaded(
            'Post deleted successfully',
            '',
            value.response.copyWith(
              data: value.response.data?.copyWith(
                data: updatedPosts,
              ),
            ),
            false,
            changeCounter,
          );
        },
      ),
    );
  }
}
