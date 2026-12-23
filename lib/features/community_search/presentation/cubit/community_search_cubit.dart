import 'package:egy_akin/features/community_moderation/presentation/blocked_doctor_listener.dart';
import 'package:egy_akin/app/shared/functions/profile_post_counts.dart';
import 'package:egy_akin/app/shared/functions/saved_posts_local_sync.dart';
import 'package:egy_akin/features/community_search/presentation/cubit/community_search_state.dart';

import '../../../../exports.dart';

class CommunitySearchCubit extends SafeCubit<CommunitySearchState>
    with BlockedDoctorListener<CommunitySearchState> {
  CommunitySearchCubit(
      this._getResponseOfSearchInCommunityUsecase,
      this._addLikeOnPostUsecase,
      this._saveOrUnsavePostUsecase,
      this._addVoteAndUnvoteUsecase,
      this._addOptionOnPollUsecase)
      : super(const CommunitySearchState.initial()) {
    listenForBlockedDoctors();
  }
  static CommunitySearchCubit get(context) => BlocProvider.of(context);
  final GetResponseOfSearchInCommunityUsecase
      _getResponseOfSearchInCommunityUsecase;
  final AddLikeOnPostUsecase _addLikeOnPostUsecase;
  final SaveOrUnsavePostUsecase _saveOrUnsavePostUsecase;
  final AddVoteAndUnvoteUsecase _addVoteAndUnvoteUsecase;
  final AddOptionOnPollUsecase _addOptionOnPollUsecase;
  bool isSearchContentEmpty = true;
  Timer? _debounce;

  String? searchValue;
  final Map<int, Set<int>> postSelectedOptions = {};
  final Map<int, int?> postSelectedOption = {};

  bool isLoadingMoreForScroll = false;
  bool isLastPage = false;
  // ScrollController? scrollController;
  int currentPage = 1;
  int changeCounter = 0;

  void getResponseOfSearchInCommunity([int? milliseconds]) {
    currentPage = 1;
    _debounce
        ?.cancel(); // Cancel the previous request if the user is still typing

    _debounce = Timer(Duration(milliseconds: milliseconds ?? 1000), () async {
      emit(const CommunitySearchState.loading());

      final result = await _getResponseOfSearchInCommunityUsecase.execute(
        GetResponseOfSearchInCommunityUsecaseInput(
          page: currentPage,
          searchContent: searchValue ?? '',
        ),
      );

      result.fold((l) => emit(CommunitySearchState.error(l.message)),
          (response) {
        emit(CommunitySearchState.loaded(
          '',
          '',
          response,
          false,
          changeCounter,
        ));
        if (isSearchContentEmpty == true) {
          resetPostsList();
        }
      });
    });
  }

  void loadMorePosts(String searchContent) async {
    if (isLastPage) return;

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

  resetPostsList() {
    emit(
      state.maybeMap(
        orElse: () => state,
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
    postSelectedOptions.clear();
    postSelectedOption.clear();
    _debounce?.cancel();
    emit(const CommunitySearchState.initial());
  }

  bool _isUpdatingPostLikeStatus = false;

  Future<void> addLikeOrUnlikeOnPost(
    String postId, {
    required String likeOrUnlike, // 'like' or 'unlike' (required)
  }) async {
    // Prevent multiple simultaneous actions
    if (_isUpdatingPostLikeStatus) return;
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
  }

  bool _isUpdatingPostSaveStatus =
      false; // Private flag to prevent multiple simultaneous actions

  Future<void> addSaveOrUnsaveOnPost(
    String postId, {
    required String saveOrUnsave, // 'save' or 'unsave' (required)
  }) async {
    // Prevent multiple simultaneous actions
    if (_isUpdatingPostSaveStatus) return;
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

  void addVoteAndUnVote(
    String pollId,
    int optionId,
  ) async {
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) {
          // Update the posts with the new poll data
          final updatedPosts = value.response.data!.data!.map((post) {
            if (post.poll?.id.toString() == pollId) {
              final poll = post.poll!;
              final isMultipleChoice = poll.allowMultipleChoice ?? false;

              int? previouslyVotedOptionId;
              if (!isMultipleChoice) {
                // Find the previously voted option (for single-choice polls)
                previouslyVotedOptionId = poll.options!
                    .firstWhere(
                      (opt) => opt.isVoted ?? false,
                      orElse: () => const PollOptionsModelResponse(id: -1),
                    )
                    .id;
              }

              // Update the poll options
              final updatedOptions = poll.options!.map((option) {
                if (option.id == optionId) {
                  // Toggle new vote
                  return option.copyWith(
                    votesCount: (option.votesCount ?? 0) +
                        (option.isVoted == true ? -1 : 1),
                    isVoted: !(option.isVoted ?? false),
                  );
                } else if (!isMultipleChoice &&
                    option.id == previouslyVotedOptionId) {
                  // Reduce previous vote count for single-choice polls
                  return option.copyWith(
                    votesCount: (option.votesCount ?? 0) - 1,
                    isVoted: false,
                  );
                }
                return option;
              }).toList();

              // Update the poll with the new options
              final updatedPoll = poll.copyWith(options: updatedOptions);
              return post.copyWith(poll: updatedPoll);
            }
            return post;
          }).toList();

          // Create a new `randomPosts` object with the updated posts
          final updatedRandomPosts = value.response.data!.copyWith(
            data: updatedPosts,
          );

          // Create a new `GetGroupsTabModelResponse` with the updated data
          final updatedResponse = value.response.copyWith(
            data: updatedRandomPosts,
          );

          // Emit the new state with the updated response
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

    // Make the API call to update the vote
    final result = await _addVoteAndUnvoteUsecase.execute(
      AddVoteAndUnvoteUsecaseInput(
        pollId: pollId,
        optionId: optionId,
      ),
    );

    result.fold(
      (l) {
        // Handle failure (e.g., show an error message)
      },
      (r) async {
        // Optionally re-fetch data from the server if needed
      },
    );
  }

  refreshScreen() {
    changeCounter = changeCounter + 1;
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => CommunitySearchState.loaded(
        '',
        '',
        value.response,
        value.isSeeMore,
        changeCounter,
      ),
    ));
  }

  addOptionOnPoll(
    String pollId,
    String option,
  ) async {
    final result = await _addOptionOnPollUsecase.execute(
      AddOptionOnPollUsecaseInput(
        pollId: pollId,
        option: option,
      ),
    );

    result.fold(
      (l) {
        emit(
          state.maybeMap(
            orElse: () => state,
            loaded: (value) => CommunitySearchState.loaded(
              'Failed to add option', // Snackbar message for failure
              '', // No dialog message
              value.response,
              value.isSeeMore,
              value.changeCounter +
                  1, // Increment changeCounter to trigger UI update
            ),
          ),
        );
      },
      (newOptionResponse) async {
        if (newOptionResponse.data == null) return;

        PollOptionsModelResponse newOption = PollOptionsModelResponse(
          id: newOptionResponse.data!.id,
          pollId: int.parse(newOptionResponse.data!.pollId.toString()),
          optionText: newOptionResponse.data!.option.toString(),
          createdAt: newOptionResponse.data!.createdAt,
          updatedAt: newOptionResponse.data!.updatedAt,
          votesCount: 0, // Default votes count for new option
          isVoted: false,
        );

        emit(
          state.maybeMap(
            orElse: () => state,
            loaded: (value) {
              // Ensure response and data exist
              final updatedPosts = value.response.data?.data?.map((post) {
                if (post.poll?.id.toString() == pollId) {
                  return post.copyWith(
                    poll: post.poll?.copyWith(
                      options: [
                        ...(post.poll?.options ?? []), // Keep old options
                        newOption, // Append new option
                      ],
                    ),
                  );
                }
                return post;
              }).toList();

              // Create a new instance of GetResponseOfSearchModel with updated posts
              final updatedResponse = GetResponseOfSearchModel(
                data: value.response.data?.copyWith(
                  data: updatedPosts,
                ),
              );

              return CommunitySearchState.loaded(
                '', // Snackbar message for success
                '', // No dialog message
                updatedResponse,
                value.isSeeMore,
                value.changeCounter +
                    1, // Increment changeCounter to trigger UI update
              );
            },
          ),
        );
      },
    );
  }
}
