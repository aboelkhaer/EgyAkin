import 'dart:io';
import 'dart:math' as math;

import 'package:dartz/dartz.dart' show Either, Left;
import 'package:egy_akin/features/community/data/community_media_files.dart';
import 'package:egy_akin/features/community_moderation/presentation/blocked_doctor_listener.dart';
import 'package:egy_akin/features/show_single_feed/domain/usecases/get_post_by_id_usecase.dart';

import '../../../../exports.dart';

class ShowSingleFeedCubit extends SafeCubit<ShowSingleFeedState>
    with BlockedDoctorListener<ShowSingleFeedState> {
  ShowSingleFeedCubit(
      this._getCommentsInCommunityUsecase,
      this._addLikeOrUnlikeOnCommentInCommunityUsecase,
      this._createCommentOnPostInCommunityUsecase,
      this._deleteCommentOnPostInCommunityUsecase,
      this._createReplyOnCommentInCommunityUsecase,
      this._getPostByIdUsecase)
      : super(const ShowSingleFeedState.initial()) {
    listenForBlockedDoctors();
  }

  /// Signing out closes this cubit while a request may still be running.
  @override
  void emit(ShowSingleFeedState state) {
    if (!isClosed) super.emit(state);
  }

  static ShowSingleFeedCubit get(context) => BlocProvider.of(context);

  final GetCommentsInCommunityUsecase _getCommentsInCommunityUsecase;
  final AddLikeOrUnlikeOnCommentInCommunityUsecase
      _addLikeOrUnlikeOnCommentInCommunityUsecase;
  final CreateCommentOnPostInCommunityUsecase
      _createCommentOnPostInCommunityUsecase;
  final DeleteCommentOnPostInCommunityUsecase
      _deleteCommentOnPostInCommunityUsecase;
  final CreateReplyOnCommentInCommunityUsecase
      _createReplyOnCommentInCommunityUsecase;
  // ScrollController scrollController = ScrollController();
  final GetPostByIdUsecase _getPostByIdUsecase;


  CommentModelInCommunity? commentToReply;

  /// The reply being answered; the answer goes under the same comment.
  CommentModelInCommunity? replyToAnswer;

  /// Set by the comment box: writes a doctor's name in it as a mention.
  void Function(int doctorId, String name)? writeName;
  /// Extra top inset while replying so early comments can sit above the keyboard.
  double replyAnchorTopPadding = 0;
  /// Items playing exit animation before being removed from the list.
  final Set<String> exitingItemIds = {};
  bool isLoadingMoreForScroll = false;
  bool isLastPage = false;
  int _currentPage = 1;

  TextEditingController commentContent = TextEditingController();
  final FocusNode commentFocusNode = FocusNode();
  ScrollController? feedScrollController;
  final GlobalKey composerKey = GlobalKey(debugLabel: 'feed-comment-composer');
  final Map<String, GlobalKey> _commentKeys = {};
  int changeCounter = 0;

  /// How much of a comment's files is sent, 0..1. Null while none go out.
  final ValueNotifier<double?> uploadProgress = ValueNotifier(null);

  /// Sends a comment with its files, and shows how far they are.
  Future<Either<Failure, T>> _sendWithFiles<T>(
    List<File> pictures,
    VoiceNoteDraft? voice,
    Future<Either<Failure, T>> Function(CommunityUpload upload) send,
  ) async {
    if (pictures.isEmpty && voice == null) return send(CommunityUpload.none);
    uploadProgress.value = 0;
    var smaller = const <File>[];
    try {
      smaller = await CreatePostInCommunityCubit.smallerForUpload(pictures);
      return await send(
        await CommunityUpload.of(
          pictures: smaller,
          voice: voice,
          onProgress: (sent, total) {
            if (!isClosed && total > 0) uploadProgress.value = sent / total;
          },
        ),
      );
    } catch (error) {
      debugPrint('Comment files failed: $error');
      return Left(Failure(0, 'The files could not be read. Add them again.'));
    } finally {
      unawaited(CreatePostInCommunityCubit.deletePrepared(smaller, pictures));
      if (!isClosed) uploadProgress.value = null;
    }
  }

  final GlobalKey<AnimatedListState> listKeyForComments =
      GlobalKey<AnimatedListState>();

  GlobalKey keyForComment(String commentId) {
    return _commentKeys.putIfAbsent(
      commentId,
      () => GlobalKey(debugLabel: 'feed-comment-$commentId'),
    );
  }

  /// Best-effort doctor for optimistic own comments/replies so name + badge
  /// show immediately (route/local [current] is sometimes incomplete).
  DoctorModel _doctorForOptimisticOwnComment(
    DoctorModel current, {
    List<CommentModelInCommunity> comments = const [],
    PostCommunityModel? feed,
  }) {
    final resolved = resolveDoctorForAvatar(current) ?? current;
    if (doctorDisplayName(resolved).isNotEmpty) return resolved;

    final myId = resolved.id ?? current.id;
    if (myId != null) {
      for (final c in comments) {
        final d = c.doctor;
        if (d?.id == myId && doctorDisplayName(d).isNotEmpty) {
          return resolveDoctorForAvatar(d) ?? d!;
        }
        for (final r in c.replies ?? const <CommentModelInCommunity>[]) {
          final rd = r.doctor;
          if (rd?.id == myId && doctorDisplayName(rd).isNotEmpty) {
            return resolveDoctorForAvatar(rd) ?? rd!;
          }
        }
      }
      final feedDoctor = feed?.doctor;
      if (feedDoctor?.id == myId &&
          doctorDisplayName(feedDoctor).isNotEmpty) {
        return resolveDoctorForAvatar(feedDoctor) ?? feedDoctor!;
      }
    }
    return resolved;
  }

  /// Drops the doctor's comments (with the replies under them) and replies.
  @override
  void removeItemsOfDoctor(int doctorId) {
    bool by(CommentModelInCommunity c) =>
        (c.doctor?.id ?? c.doctorId) == doctorId;
    final target = commentToReply;
    if (target != null && by(target)) {
      commentToReply = null;
      replyAnchorTopPadding = 0;
    }
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) {
          final page = value.commentsResponse.data;
          if (page == null) return value;
          var removed = 0;
          final kept = <CommentModelInCommunity>[];
          for (final comment in page.data ?? const <CommentModelInCommunity>[]) {
            final replies =
                comment.replies ?? const <CommentModelInCommunity>[];
            if (by(comment)) {
              removed += 1 + (comment.repliesCount ?? replies.length);
              continue;
            }
            final left = replies.where((reply) => !by(reply)).toList();
            final gone = replies.length - left.length;
            removed += gone;
            kept.add(
              gone == 0
                  ? comment
                  : comment.copyWith(
                      replies: left,
                      repliesCount: math.max(
                        left.length,
                        (comment.repliesCount ?? replies.length) - gone,
                      ),
                    ),
            );
          }
          if (removed == 0) return value;
          return value.copyWith(
            commentsResponse: value.commentsResponse.copyWith(
              data: page.copyWith(data: kept),
            ),
            feed: value.feed.copyWith(
              commentsCount: math.max(
                0,
                (value.feed.commentsCount ?? removed) - removed,
              ),
            ),
            message: '',
            changeCounter: ++changeCounter,
          );
        },
      ),
    );
  }

  void clearReplyTarget({bool refresh = true}) {
    commentToReply = null;
    replyToAnswer = null;
    replyAnchorTopPadding = 0;
    if (refresh) refreshScreen();
  }

  bool isItemExiting(String itemId) => exitingItemIds.contains(itemId);

  /// Called when a delete exit animation finishes — removes the item from state.
  void finalizeExitingItem(String itemId) {
    if (!exitingItemIds.remove(itemId)) return;

    final currentState = state.maybeMap(
      orElse: () => null,
      loaded: (value) => value,
    );
    if (currentState == null) return;

    final comments =
        List<CommentModelInCommunity>.from(
            currentState.commentsResponse.data?.data ?? []);

    final commentIndex =
        comments.indexWhere((c) => c.id.toString() == itemId);

    if (commentIndex != -1) {
      comments.removeAt(commentIndex);
    } else {
      for (var i = 0; i < comments.length; i++) {
        final replies = comments[i].replies;
        if (replies == null ||
            !replies.any((r) => r.id.toString() == itemId)) {
          continue;
        }
        comments[i] = comments[i].copyWith(
          replies: replies.where((r) => r.id.toString() != itemId).toList(),
          repliesCount: ((comments[i].repliesCount ?? 1) - 1) < 0
              ? 0
              : (comments[i].repliesCount ?? 1) - 1,
        );
        break;
      }
    }

    emit(
      ShowSingleFeedState.loaded(
        currentState.commentsResponse.copyWith(
          data: currentState.commentsResponse.data?.copyWith(
            data: comments,
          ),
        ),
        changeCounter + 1,
        currentState.feed,
        currentState.isSendCommentLoading,
        currentState.isSendCommentLoaded,
        '',
        currentState.highlightedCommentId,
        false,
        currentState.isDeleteCommentLoaded,
        currentState.isSendReplyLoading,
        currentState.isSendReplyLoaded,
        currentState.isSeeMore,
      ),
    );
  }

  void _beginExitAnimation(String itemId) {
    exitingItemIds.add(itemId);
    deleteCommentId = '';
    refreshScreen();
  }

  /// Puts [saved] in place of the comment or reply it corrects.
  void showEdited(CommentModelInCommunity saved) {
    CommentModelInCommunity withNewText(CommentModelInCommunity old) =>
        old.copyWith(
          comment: saved.comment ?? old.comment,
          mentions: saved.mentions,
          voiceNote: saved.voiceNote,
          images: saved.images,
          editedAt: saved.editedAt ?? DateTime.now().toIso8601String(),
        );
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) => value.copyWith(
          changeCounter: value.changeCounter + 1,
          message: '',
          commentsResponse: value.commentsResponse.copyWith(
            data: value.commentsResponse.data?.copyWith(
              data: [
                for (final comment
                    in value.commentsResponse.data?.data ??
                        const <CommentModelInCommunity>[])
                  if (comment.id == saved.id)
                    withNewText(comment)
                  else
                    comment.copyWith(
                      replies: [
                        for (final reply
                            in comment.replies ??
                                const <CommentModelInCommunity>[])
                          reply.id == saved.id ? withNewText(reply) : reply,
                      ],
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Focus the composer and scroll the target comment just above it.
  /// [answering] is the reply under [comment] that is answered: its doctor is
  /// named, so the answer says whom it is for.
  Future<void> beginReplyTo(
    CommentModelInCommunity comment, {
    CommentModelInCommunity? answering,
    int? myId,
  }) async {
    commentToReply = comment;
    replyToAnswer = answering;
    replyAnchorTopPadding = 0;
    refreshScreen();

    await Future<void>.delayed(const Duration(milliseconds: 16));
    if (isClosed) return;

    commentFocusNode.requestFocus();
    final named = answering?.doctor;
    if (named?.id != null && named!.id != myId) {
      writeName?.call(named.id!, doctorDisplayName(named));
    }

    // Wait until keyboard + reply chip are ready, then scroll once.
    await _waitForKeyboard(keyForComment(comment.id.toString()));
    if (isClosed) return;

    await Future<void>.delayed(const Duration(milliseconds: 80));
    if (isClosed) return;
    await WidgetsBinding.instance.endOfFrame;
    if (isClosed) return;

    await scrollItemAboveComposer(comment.id.toString());
  }

  Future<void> _waitForKeyboard(GlobalKey commentKey) async {
    final started = DateTime.now();
    const timeout = Duration(milliseconds: 400);
    double lastInset = 0;
    var stableFrames = 0;

    while (DateTime.now().difference(started) < timeout) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      if (isClosed) return;

      final ctx = commentKey.currentContext;
      if (ctx == null || !ctx.mounted) continue;

      final inset = MediaQuery.viewInsetsOf(ctx).bottom;
      if (inset > 60) {
        // Keyboard started; wait until inset stops growing.
        if ((inset - lastInset).abs() < 1) {
          stableFrames++;
          if (stableFrames >= 2) {
            await WidgetsBinding.instance.endOfFrame;
            return;
          }
        } else {
          stableFrames = 0;
        }
        lastInset = inset;
      }
    }

    await WidgetsBinding.instance.endOfFrame;
  }

  /// Places a comment/reply (full card) clearly above the composer bar.
  Future<void> scrollItemAboveComposer(
    String itemId, {
    bool didApplyTopPad = false,
  }) async {
    final controller = feedScrollController;
    if (controller == null || !controller.hasClients) return;

    final ctx = keyForComment(itemId).currentContext;
    if (ctx == null || !ctx.mounted) return;

    final commentBox = ctx.findRenderObject() as RenderBox?;
    if (commentBox == null || !commentBox.hasSize || !commentBox.attached) {
      return;
    }

    final position = controller.position;
    final viewportContext = position.context.notificationContext;
    final viewportBox = viewportContext?.findRenderObject() as RenderBox?;
    if (viewportBox == null || !viewportBox.hasSize) return;

    final viewportTopGlobal = viewportBox.localToGlobal(Offset.zero).dy;
    final commentTopGlobal = commentBox.localToGlobal(Offset.zero).dy;
    final commentBottomInViewport =
        (commentTopGlobal - viewportTopGlobal) + commentBox.size.height;

    // Align to the real composer top (not an estimate of keyboard + bar).
    const gap = 16.0;
    double targetBottom;
    final composerBox =
        composerKey.currentContext?.findRenderObject() as RenderBox?;
    if (composerBox != null && composerBox.hasSize) {
      final composerTopGlobal = composerBox.localToGlobal(Offset.zero).dy;
      targetBottom = composerTopGlobal - viewportTopGlobal - gap;
    } else {
      final media = MediaQuery.of(ctx);
      final keyboard = media.viewInsets.bottom;
      final fallbackComposer = commentToReply != null ? 130.h : 100.h;
      targetBottom =
          viewportBox.size.height - keyboard - fallbackComposer - gap;
    }

    if (targetBottom <= 0) return;

    final delta = commentBottomInViewport - targetBottom;
    final idealTarget = position.pixels + delta;

    // Early items often can't move down (already at scroll 0). Inject top
    // padding so they can sit just above the keyboard/composer.
    if (idealTarget < position.minScrollExtent - 0.5 && !didApplyTopPad) {
      final missing = position.minScrollExtent - idealTarget;
      if (missing > 1) {
        replyAnchorTopPadding = missing;
        refreshScreen();
        await Future<void>.delayed(const Duration(milliseconds: 16));
        if (isClosed) return;
        await WidgetsBinding.instance.endOfFrame;
        if (isClosed) return;
        await scrollItemAboveComposer(
          itemId,
          didApplyTopPad: true,
        );
        return;
      }
    }

    final target = idealTarget.clamp(
      position.minScrollExtent,
      position.maxScrollExtent,
    );

    if ((target - position.pixels).abs() < 1) return;

    await controller.animateTo(
      target,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _revealNewlyAddedItem(
    String itemId, {
    double alignment = 0.1,
  }) async {
    if (!commentFocusNode.hasFocus) {
      // Already unfocused (preferred).
    } else {
      commentFocusNode.unfocus();
    }

    // Artificial top pad causes a visible jump — clear it before scrolling.
    if (replyAnchorTopPadding != 0) {
      replyAnchorTopPadding = 0;
      refreshScreen();
    }

    // Let keyboard dismiss + new item mount before measuring.
    await WidgetsBinding.instance.endOfFrame;
    await Future<void>.delayed(const Duration(milliseconds: 90));
    if (isClosed) return;
    await WidgetsBinding.instance.endOfFrame;
    if (isClosed) return;

    final ctx = keyForComment(itemId).currentContext;
    if (ctx == null || !ctx.mounted) return;

    try {
      await Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
        alignment: alignment,
        alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
      );
    } catch (_) {
      // Ignore if the item unmounted mid-animation.
    }
  }

  Future<void> _clearHighlightSoon() async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (isClosed) return;
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) => ShowSingleFeedState.loaded(
          value.commentsResponse,
          value.changeCounter,
          value.feed,
          false,
          false,
          '',
          null,
          value.isDeleteCommentLoading,
          value.isDeleteCommentLoaded,
          value.isSendReplyLoading,
          value.isSendReplyLoaded,
          value.isSeeMore,
        ),
      ),
    );
  }

  @override
  Future<void> close() {
    commentFocusNode.dispose();
    uploadProgress.dispose();
    return super.close();
  }

  bool _isLastCommentsPage({
    required int currentPage,
    required PostCommentsData? pagination,
    bool itemsAreSinglePageOnly = false,
  }) {
    if (pagination == null) return true;

    final nextPageUrl = pagination.nextPageUrl?.trim();
    if (nextPageUrl == null || nextPageUrl.isEmpty) return true;

    final lastPage = pagination.lastPage;
    if (lastPage != null && currentPage >= lastPage) return true;

    final loadedCount = pagination.data?.length ?? 0;
    final perPage = pagination.perPage ?? 10;
    final total = pagination.total;

    // Single API page response: fewer items than page size means no more pages.
    if (itemsAreSinglePageOnly && loadedCount < perPage) return true;

    // Merged list / known totals.
    if (total != null && loadedCount >= total) return true;

    return false;
  }

  Future<PostCommunityModel> getPostByIdWhenComeFromNotification(
      String postId) async {
    emit(const ShowSingleFeedState.loading());

    final result = await _getPostByIdUsecase.execute(postId);
    return result.fold(
      (l) {
        // Handle error case
        emit(ShowSingleFeedState.error(l.message));
        return const PostCommunityModel(); // Return default/empty model
      },
      (r) {
        // Handle success case
        emit(ShowSingleFeedState.loaded(
          // You'll need to provide all required parameters for the loaded state
          // This is just a placeholder - adjust according to your actual state
          const GetCommentsInCommunityModelResponse(),
          0,
          r.data!,
          false,
          false,
          '',
          null,
          false,
          false,
          false,
          false,
          false,
        ));
        return r.data!;
      },
    );
  }

  getCommentsInCommunity(
      String postId, PostCommunityModel feed, bool isComeFromNotification,
      {String? highlightedCommentId}) async {
    commentToReply = null;
    replyAnchorTopPadding = 0;
    exitingItemIds.clear();
    _currentPage = 1;
    isLastPage = false;
    isLoadingMoreForScroll = false;
    if (highlightedCommentId == null) {
      // Clear previous post's comments without a full-screen loading flash.
      emit(const ShowSingleFeedState.initial());

      final result = await _getCommentsInCommunityUsecase.execute(
        GetCommentsInCommunityUsecaseInput(
          postId: postId,
          page: _currentPage,
        ),
      );
      result.fold(
        (l) {
          emit(ShowSingleFeedState.error(l.message));
        },
        (r) async {
          isLastPage = _isLastCommentsPage(
            currentPage: _currentPage,
            pagination: r.data,
            itemsAreSinglePageOnly: true,
          );
          if (highlightedCommentId == null) {
            emit(
              ShowSingleFeedState.loaded(
                r,
                changeCounter,
                feed,
                false,
                false,
                '',
                null,
                false,
                false,
                false,
                false,
                false,
              ),
            );
          }
        },
      );
    }
    // Remove highlight after 100 milliseconds
    if (highlightedCommentId != null) {
      await Future.delayed(const Duration(seconds: 1));
      emit(
        state.maybeMap(
          orElse: () => state,
          loaded: (value) => ShowSingleFeedState.loaded(
            value.commentsResponse,
            changeCounter,
            feed,
            false,
            true,
            '',
            null,
            false,
            false,
            false,
            false,
            false,
          ),
        ),
      );
    }
  }

  loadMoreComments(String postId) async {
    // Don't load more if we're already at the last page or currently loading
    if (isLoadingMoreForScroll || isLastPage) return;

    // Re-check against current pagination before requesting page 2+.
    final currentPagination = state.maybeWhen(
      loaded: (commentsResponse, _, __, ___, ____, _____, ______, _______,
              ________, _________, __________, ___________) =>
          commentsResponse.data,
      orElse: () => null,
    );
    if (_isLastCommentsPage(
      currentPage: _currentPage,
      pagination: currentPagination,
    )) {
      isLastPage = true;
      return;
    }

    _currentPage++;
    isLoadingMoreForScroll = true;

    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => ShowSingleFeedState.loaded(
        value.commentsResponse,
        value.changeCounter,
        value.feed,
        value.isSendCommentLoading,
        value.isSendCommentLoaded,
        '',
        value.highlightedCommentId,
        value.isDeleteCommentLoading,
        value.isDeleteCommentLoaded,
        value.isSendReplyLoading,
        value.isSendReplyLoaded,
        true, // isSeeMore = true while loading
      ),
    ));

    final result = await _getCommentsInCommunityUsecase.execute(
      GetCommentsInCommunityUsecaseInput(
        postId: postId,
        page: _currentPage,
      ),
    );

    result.fold(
      (failure) {
        _currentPage--;
        isLoadingMoreForScroll = false;
        emit(state.maybeMap(
          orElse: () => ShowSingleFeedState.error(failure.message),
          loaded: (value) => ShowSingleFeedState.loaded(
            value.commentsResponse,
            value.changeCounter,
            value.feed,
            value.isSendCommentLoading,
            value.isSendCommentLoaded,
            failure.message,
            value.highlightedCommentId,
            value.isDeleteCommentLoading,
            value.isDeleteCommentLoaded,
            value.isSendReplyLoading,
            value.isSendReplyLoaded,
            false,
          ),
        ));
      },
      (loadMoreComments) {
        isLoadingMoreForScroll = false;

        // Update the state with the new comments
        emit(state.maybeMap(
          orElse: () => state,
          loaded: (value) {
            final newPageItems = loadMoreComments.data?.data ?? [];
            isLastPage = newPageItems.isEmpty ||
                _isLastCommentsPage(
                  currentPage: _currentPage,
                  pagination: loadMoreComments.data,
                  itemsAreSinglePageOnly: true,
                );

            // Merge the existing comments with the new ones
            final updatedComments = value.commentsResponse.copyWith(
              data: value.commentsResponse.data?.copyWith(
                data: [
                  ...(value.commentsResponse.data?.data ?? []),
                  ...newPageItems,
                ],
                currentPage: _currentPage,
                lastPage: loadMoreComments.data?.lastPage,
                nextPageUrl: loadMoreComments.data?.nextPageUrl,
                total: loadMoreComments.data?.total ??
                    value.commentsResponse.data?.total,
                perPage: loadMoreComments.data?.perPage ??
                    value.commentsResponse.data?.perPage,
              ),
            );

            return ShowSingleFeedState.loaded(
              updatedComments,
              value.changeCounter + 1, // Increment to trigger UI updates
              value.feed,
              value.isSendCommentLoading,
              value.isSendCommentLoaded,
              '',
              value.highlightedCommentId,
              value.isDeleteCommentLoading,
              value.isDeleteCommentLoaded,
              value.isSendReplyLoading,
              value.isSendReplyLoaded,
              false, // isSeeMore = false after loading
            );
          },
        ));
      },
    );
  }

  refreshScreen() {
    changeCounter++;
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) => ShowSingleFeedState.loaded(
          value.commentsResponse,
          changeCounter,
          value.feed,
          value.isSendCommentLoading,
          value.isSendCommentLoaded,
          '',
          null,
          value.isDeleteCommentLoading,
          value.isDeleteCommentLoaded,
          value.isSendReplyLoading,
          value.isSendReplyLoaded,
          value.isSeeMore,
        ),
      ),
    );
  }

  bool _isLikingOrUnlikingPost = false; // Add this private flag
  String showPostFrom = '';
  Future<void> addOrRemoveLike() async {
    // Prevent multiple simultaneous actions
    if (_isLikingOrUnlikingPost) return;

    _isLikingOrUnlikingPost = true; // Set the flag to true
    Future<bool>? answer;

    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) {
          // Get the current feed
          final currentFeed = value.feed;

          // Toggle the like status
          final isCurrentlyLiked = currentFeed.isLiked ?? false;

          final updatedLikesCount = isCurrentlyLiked
              ? (currentFeed.likesCount ?? 0) - 1 // Decrease likes count
              : (currentFeed.likesCount ?? 0) + 1; // Increase likes count

          if (showPostFrom == ShowPostFromEnum.feedsTab.name) {
            // Call the like/unlike API
            answer = sl<CommunityCubit>().addLikeOrUnlikeOnPost(
              currentFeed.id.toString(),
              likeOrUnlike: isCurrentlyLiked ? 'unlike' : 'like',
            );

            // Update the post state with the new like status and likes count
            sl<CommunityCubit>().updatePost(
              currentFeed.copyWith(
                isLiked: !isCurrentlyLiked,
                likesCount: updatedLikesCount,
              ),
            );
          }
          if (showPostFrom == ShowPostFromEnum.groupsTab.name) {
            answer = sl<GroupsCubit>().addLikeOrUnlikeOnPost(currentFeed.id.toString(),
                likeOrUnlike: isCurrentlyLiked ? 'unlike' : 'like');
          }
          if (showPostFrom == ShowPostFromEnum.groupDetails.name) {
            answer = sl<GroupDetailsInCommunityCubit>().addLikeOrUnlikeOnPost(
                currentFeed.id.toString(),
                likeOrUnlike: isCurrentlyLiked ? 'unlike' : 'like');
          }
          if (showPostFrom == ShowPostFromEnum.searchTab.name) {
            answer = sl<CommunitySearchCubit>().addLikeOrUnlikeOnPost(
                currentFeed.id.toString(),
                likeOrUnlike: isCurrentlyLiked ? 'unlike' : 'like');
          }
          if (showPostFrom == ShowPostFromEnum.allDoctorPosts.name) {
            answer = sl<AllDoctorPostsCubit>().addLikeOrUnlikeOnPost(
                currentFeed.id.toString(),
                likeOrUnlike: isCurrentlyLiked ? 'unlike' : 'like');
          }
          if (showPostFrom == ShowPostFromEnum.savedPosts.name) {
            answer = sl<SavedPostsCubit>().addLikeOrUnlikeOnPost(
                currentFeed.id.toString(),
                likeOrUnlike: isCurrentlyLiked ? 'unlike' : 'like');
          }
          if (showPostFrom == ShowPostFromEnum.notification.name) {
            answer = sl<CommunityCubit>().addLikeOrUnlikeOnPost(
                currentFeed.id.toString(),
                likeOrUnlike: isCurrentlyLiked ? 'unlike' : 'like');
          }

          // Emit the new state with updated data
          return ShowSingleFeedState.loaded(
            value.commentsResponse,
            value.changeCounter,
            currentFeed.copyWith(
              isLiked: !isCurrentlyLiked, // Toggle the isLiked flag
              likesCount: updatedLikesCount, // Update likes count
            ),
            value.isSendCommentLoading,
            value.isSendCommentLoaded,
            '',
            null,
            value.isDeleteCommentLoading,
            value.isDeleteCommentLoaded,
            value.isSendReplyLoading,
            value.isSendReplyLoaded,
            value.isSeeMore,
          );
        },
      ),
    );
    final taken = await (answer ?? Future.value(true));
    if (!taken) _takeBackLike();
    _isLikingOrUnlikingPost = false;
  }

  /// The server did not take the like: the post shows what it showed before.
  void _takeBackLike() {
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) {
          final liked = value.feed.isLiked ?? false;
          final feed = value.feed.copyWith(
            isLiked: !liked,
            likesCount: (value.feed.likesCount ?? 0) + (liked ? -1 : 1),
          );
          if (showPostFrom == ShowPostFromEnum.feedsTab.name) {
            sl<CommunityCubit>().updatePost(feed);
          }
          return value.copyWith(feed: feed, message: '');
        },
      ),
    );
  }

  bool _isSavingOrUnsavingPost = false; // Add this as a private flag

  Future<void> addOrRemoveSave() async {
    // Prevent multiple simultaneous actions
    if (_isSavingOrUnsavingPost) return;

    _isSavingOrUnsavingPost = true; // Set the flag to true
    Future<bool>? answer;

    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) {
          // Get the current feed
          final currentFeed = value.feed;

          // Toggle the save status
          final isCurrentlySaved = currentFeed.isSaved ?? false;

          final saveOrUnsave = isCurrentlySaved ? 'unsave' : 'save';

          //! feedsTab
          if (showPostFrom == ShowPostFromEnum.feedsTab.name) {
            // Call the save or unsave API
            answer = sl<CommunityCubit>().addSaveOrUnsaveOnPost(
              currentFeed.id.toString(),
              saveOrUnsave: saveOrUnsave,
            );

            // Update the post state with the new save status
            sl<CommunityCubit>().updatePost(
              currentFeed.copyWith(
                isSaved: !isCurrentlySaved,
              ),
            );
          }
          //! groupsTab
          if (showPostFrom == ShowPostFromEnum.groupsTab.name) {
            answer = sl<GroupsCubit>().addSaveOrUnsaveOnPost(
              currentFeed.id.toString(),
              saveOrUnsave: saveOrUnsave,
            );
          }
          //! groupDetails
          if (showPostFrom == ShowPostFromEnum.groupDetails.name) {
            answer = sl<GroupDetailsInCommunityCubit>().addSaveOrUnsaveOnPost(
              currentFeed.id.toString(),
              saveOrUnsave: saveOrUnsave,
            );
          }
          //! searchTab
          if (showPostFrom == ShowPostFromEnum.searchTab.name) {
            answer = sl<CommunitySearchCubit>().addSaveOrUnsaveOnPost(
              currentFeed.id.toString(),
              saveOrUnsave: saveOrUnsave,
            );
          }
          //! allDoctorPosts
          if (showPostFrom == ShowPostFromEnum.allDoctorPosts.name) {
            answer = sl<AllDoctorPostsCubit>().addSaveOrUnsaveOnPost(
              currentFeed.id.toString(),
              saveOrUnsave: saveOrUnsave,
            );
          }
          //! savedPosts
          if (showPostFrom == ShowPostFromEnum.savedPosts.name) {
            answer = sl<SavedPostsCubit>().addSaveOrUnsaveOnPost(
              currentFeed.id.toString(),
              saveOrUnsave: saveOrUnsave,
              post: currentFeed,
            );
          }
          //! notification
          if (showPostFrom == ShowPostFromEnum.notification.name) {
            answer = sl<SavedPostsCubit>().addSaveOrUnsaveOnPost(
              currentFeed.id.toString(),
              saveOrUnsave: saveOrUnsave,
              post: currentFeed,
            );
          }

          // Emit the new state with updated data
          return ShowSingleFeedState.loaded(
            value.commentsResponse,
            value.changeCounter,
            currentFeed.copyWith(
              isSaved: !isCurrentlySaved, // Toggle the isSaved flag
            ),
            value.isSendCommentLoading,
            value.isSendCommentLoaded,
            '',
            null,
            value.isDeleteCommentLoading,
            value.isDeleteCommentLoaded,
            value.isSendReplyLoading,
            value.isSendReplyLoaded,
            value.isSeeMore,
          );
        },
      ),
    );

    final taken = await (answer ?? Future.value(true));
    if (!taken) {
      // The server did not take it: the post shows what it showed before.
      emit(
        state.maybeMap(
          orElse: () => state,
          loaded: (value) => value.copyWith(
            feed: value.feed.copyWith(isSaved: !(value.feed.isSaved ?? false)),
            message: '',
          ),
        ),
      );
    }
    _isSavingOrUnsavingPost = false;
  }

  bool _isUpdatingLikeStatus = false; // Add this as a private flag

  addLikeOrUnlikeOnCommentInCommunity({
    required String commentId,
  }) async {
    // Prevent multiple simultaneous actions
    if (_isUpdatingLikeStatus) return;

    _isUpdatingLikeStatus = true; // Set the flag to true
    bool isCurrentlyLiked = false;

    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) {
          final commentsResponse = value.commentsResponse;
          if (commentsResponse.data == null) {
            return value;
          }

          final updatedData = commentsResponse.copyWith(
            data: commentsResponse.data!.copyWith(
              data: commentsResponse.data!.data!.map((comment) {
                if (comment.id.toString() == commentId) {
                  isCurrentlyLiked = comment.isLiked ?? false;
                  final updatedLikesCount = isCurrentlyLiked
                      ? (comment.likesCount ?? 0) - 1
                      : (comment.likesCount ?? 0) + 1;

                  return comment.copyWith(
                    isLiked: !isCurrentlyLiked,
                    likesCount: updatedLikesCount,
                  );
                }
                return comment;
              }).toList(),
            ),
          );

          return value.copyWith(
            commentsResponse: updatedData,
            isSendCommentLoaded: false,
            isSendCommentLoading: false,
            isDeleteCommentLoaded: false,
            isDeleteCommentLoading: false,
            highlightedCommentId: null,
          );
        },
      ),
    );

    final status = isCurrentlyLiked ? 'unlike' : 'like';

    final result = await _addLikeOrUnlikeOnCommentInCommunityUsecase.execute(
      AddLikeOrUnlikeOnCommentInCommunityUsecaseInput(
        commentId: commentId,
        status: status,
      ),
    );

    result.fold(
      (failure) {
        // Rollback UI changes on failure
        emit(
          state.maybeMap(
            orElse: () => state,
            loaded: (value) {
              final commentsResponse = value.commentsResponse;
              if (commentsResponse.data == null) {
                return value;
              }

              final revertedData = commentsResponse.copyWith(
                data: commentsResponse.data!.copyWith(
                  data: commentsResponse.data!.data!.map((comment) {
                    if (comment.id.toString() == commentId) {
                      final revertedLikesCount = !isCurrentlyLiked
                          ? (comment.likesCount ?? 0) - 1
                          : (comment.likesCount ?? 0) + 1;

                      return comment.copyWith(
                        isLiked: isCurrentlyLiked,
                        likesCount: revertedLikesCount,
                      );
                    }
                    return comment;
                  }).toList(),
                ),
              );

              return value.copyWith(commentsResponse: revertedData);
            },
          ),
        );
      },
      (success) {
        // Optionally handle success
      },
    );

    _isUpdatingLikeStatus = false; // Reset the flag
  }

  addLikeOrUnlikeOnReplyInCommunity({
    required String commentId, // The unique ID (can be a comment or reply)
  }) async {
    if (_isUpdatingLikeStatus) return;

    debugPrint(
        'Starting addLikeOrUnlikeOnReplyInCommunity with commentId: $commentId');

    _isUpdatingLikeStatus = true;
    bool? isCurrentlyLiked;
    bool found = false; // Flag to track if the comment or reply was found

    // Optimistically update the UI
    emit(
      state.maybeMap(
        orElse: () {
          debugPrint('State is not loaded. Current state: $state');
          return state;
        },
        loaded: (value) {
          final commentsResponse = value.commentsResponse;
          if (commentsResponse.data == null) {
            debugPrint('No comments data available.');
            return value;
          }

          // Iterate through comments and their replies to find the matching ID
          final updatedData = commentsResponse.copyWith(
            data: commentsResponse.data!.copyWith(
              data: commentsResponse.data!.data!.map((comment) {
                if (comment.id.toString() == commentId) {
                  // Found a matching parent comment
                  debugPrint(
                      'Found matching parent comment. Updating likes...');
                  isCurrentlyLiked = comment.isLiked ?? false;
                  final updatedLikesCount = isCurrentlyLiked == true
                      ? (comment.likesCount ?? 0) - 1
                      : (comment.likesCount ?? 0) + 1;

                  found = true; // Mark as found
                  return comment.copyWith(
                    isLiked: !(isCurrentlyLiked ?? false),
                    likesCount: updatedLikesCount,
                  );
                }

                // Search within replies of the current comment
                final updatedReplies = comment.replies?.map((reply) {
                  if (reply.id.toString() == commentId) {
                    debugPrint('Found matching reply. Updating likes...');
                    isCurrentlyLiked = reply.isLiked ?? false;
                    final updatedLikesCount = isCurrentlyLiked == true
                        ? (reply.likesCount ?? 0) - 1
                        : (reply.likesCount ?? 0) + 1;

                    found = true; // Mark as found
                    return reply.copyWith(
                      isLiked: !(isCurrentlyLiked ?? false),
                      likesCount: updatedLikesCount,
                    );
                  }
                  return reply;
                }).toList();

                return comment.copyWith(replies: updatedReplies);
              }).toList(),
            ),
          );

          if (!found) {
            debugPrint(
                'Error: No matching comment or reply found with ID: $commentId');
          }

          debugPrint('UI state updated optimistically.');
          return value.copyWith(commentsResponse: updatedData);
        },
      ),
    );

    if (isCurrentlyLiked == null) {
      debugPrint('Error: isCurrentlyLiked is null. Skipping API call.');
      _isUpdatingLikeStatus = false;
      return;
    }

    final status = isCurrentlyLiked! ? 'unlike' : 'like';
    debugPrint('Calling API with status: $status');

    // Make the API call
    final result = await _addLikeOrUnlikeOnCommentInCommunityUsecase.execute(
      AddLikeOrUnlikeOnCommentInCommunityUsecaseInput(
        commentId: commentId, // Send the unique ID
        status: status,
      ),
    );

    result.fold(
      (failure) {
        debugPrint('API call failed: $failure');
        CommentModelInCommunity back(CommentModelInCommunity liked) =>
            liked.copyWith(
              isLiked: isCurrentlyLiked,
              likesCount:
                  (liked.likesCount ?? 0) + (isCurrentlyLiked! ? 1 : -1),
            );
        emit(
          state.maybeMap(
            orElse: () => state,
            loaded: (value) => value.copyWith(
              commentsResponse: value.commentsResponse.copyWith(
                data: value.commentsResponse.data?.copyWith(
                  data: [
                    for (final comment in value.commentsResponse.data?.data ??
                        const <CommentModelInCommunity>[])
                      comment.id.toString() == commentId
                          ? back(comment)
                          : comment.copyWith(
                              replies: [
                                for (final reply in comment.replies ??
                                    const <CommentModelInCommunity>[])
                                  reply.id.toString() == commentId
                                      ? back(reply)
                                      : reply,
                              ],
                            ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      (success) {
        debugPrint('API call succeeded.');
      },
    );

    _isUpdatingLikeStatus = false;
    debugPrint('Finished addLikeOrUnlikeOnReplyInCommunity.');
  }

  /// True when the server took it.
  Future<bool> createCommentOnPostInCommunity(
    String postId,
    String comment,
    PostCommunityModel feed,
    List<CommentModelInCommunity> commentsList,
    DoctorModel currentDoctorModel, {
    String? sentText,
    List<File> pictures = const [],
    VoiceNoteDraft? voice,
  }) async {
    commentContent.clear();
    commentFocusNode.unfocus();

    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) => ShowSingleFeedState.loaded(
          value.commentsResponse,
          changeCounter,
          value.feed,
          true, // Indicates loading
          false,
          '',
          value.highlightedCommentId,
          value.isDeleteCommentLoading,
          value.isDeleteCommentLoaded,
          value.isSendReplyLoading,
          value.isSendReplyLoaded,
          value.isSeeMore,
        ),
      ),
    );

    final result = await _sendWithFiles(
      pictures,
      voice,
      (upload) => _createCommentOnPostInCommunityUsecase.execute(
        CreateCommentOnPostInCommunityUsecaseInput(
          postId: postId,
          comment: sentText ?? comment,
          upload: upload,
        ),
      ),
    );

    result.fold(
      // Handle error case
      (l) {
        emit(
          state.maybeMap(
            orElse: () => state,
            loaded: (value) => ShowSingleFeedState.loaded(
              value.commentsResponse,
              changeCounter,
              value.feed,
              false, // No loading
              false, // Not successful
              l.message,
              value.highlightedCommentId,
              value.isDeleteCommentLoading,
              value.isDeleteCommentLoaded,
              value.isSendReplyLoading,
              value.isSendReplyLoaded,
              value.isSeeMore,
            ),
          ),
        );
      },
      // Handle success case
      (r) async {
        // As it is now: a like, or comments read while this one was sent,
        // are in it.
        final baseFeed = state.maybeMap(
          loaded: (value) => value.feed,
          orElse: () => feed,
        );
        final updatedFeed = baseFeed.copyWith(
          commentsCount: (baseFeed.commentsCount ?? 0) + 1,
        );
        try {
          sl<CommunityCubit>().updatePost(updatedFeed);
        } catch (_) {}

        final optimisticDoctor = _doctorForOptimisticOwnComment(
          currentDoctorModel,
          comments: commentsList,
          feed: updatedFeed,
        );
        final newComment = CommentModelInCommunity(
          id: r.data!.id,
          feedPostId: int.parse(postId),
          doctorId: optimisticDoctor.id ?? currentDoctorModel.id,
          doctor: optimisticDoctor,
          // With a doctor named in it, the server's text is the one its
          // mentions fit.
          comment: sentText == null || sentText == comment
              ? comment
              : r.data!.comment ?? comment,
          mentions: r.data!.mentions,
          voiceNote: r.data!.voiceNote,
          images: r.data!.images,
          createdAt: DateTime.now().toIso8601String(),
          updatedAt: DateTime.now().toIso8601String(),
          likesCount: 0,
          repliesCount: 0,
          isLiked: false,
          replies: [],
        );

        emit(
          state.maybeMap(
            orElse: () => state,
            loaded: (value) {
              final previousTotal = value.commentsResponse.data?.total ??
                  (value.commentsResponse.data?.data?.length ?? 0);
              return ShowSingleFeedState.loaded(
                value.commentsResponse.copyWith(
                  data: value.commentsResponse.data?.copyWith(
                    data: [
                      newComment,
                      for (final old in value.commentsResponse.data?.data ??
                          const <CommentModelInCommunity>[])
                        if (old.id != newComment.id) old,
                    ],
                    total: previousTotal + 1,
                  ),
                ),
                changeCounter + 1,
                updatedFeed,
                false,
                true,
                '',
                r.data!.id.toString(),
                value.isDeleteCommentLoading,
                value.isDeleteCommentLoaded,
                value.isSendReplyLoading,
                value.isSendReplyLoaded,
                value.isSeeMore,
              );
            },
          ),
        );

        // Soft reveal near the top — no reply-padding jump.
        await _revealNewlyAddedItem(r.data!.id.toString(), alignment: 0.06);
        await _clearHighlightSoon();
      },
    );
    return result.isRight();
  }

  // handleAfterCreateComment(){
  //   emit(state)
  // }

//! Delete comment
  String deleteCommentId = '';
  deleteCommentOnPostInCommunity(
    String commentId,
    PostCommunityModel feed,
    int index,
    HomeModelResponse homeDataModel,
    DoctorModel currentDoctorModel,
  ) async {
    deleteCommentId = commentId;
    final currentState = state.maybeMap(
      orElse: () => null,
      loaded: (value) => value,
    );

    if (currentState == null) return;

    final comments = currentState.commentsResponse.data?.data ?? const [];
    CommentModelInCommunity? matchedComment;
    for (final c in comments) {
      if (c.id?.toString() == commentId) {
        matchedComment = c;
        break;
      }
    }
    matchedComment ??=
        (index >= 0 && index < comments.length) ? comments[index] : null;
    final deletedComment = matchedComment;
    if (deletedComment == null) {
      deleteCommentId = '';
      return;
    }

    final isReply = deletedComment.parentId != null;

    emit(ShowSingleFeedState.loaded(
      currentState.commentsResponse,
      changeCounter,
      currentState.feed,
      false,
      false,
      '',
      null,
      true,
      false,
      false,
      false,
      false,
    ));

    final result =
        await _deleteCommentOnPostInCommunityUsecase.execute(commentId);

    // As it is now: comments read or sent meanwhile are in it.
    final latest = state.maybeMap(
      orElse: () => currentState,
      loaded: (value) => value,
    );

    result.fold(
      (l) {
        deleteCommentId = '';
        emit(ShowSingleFeedState.loaded(
          latest.commentsResponse,
          changeCounter,
          latest.feed,
          false,
          false,
          l.message,
          null,
          false,
          false,
          false,
          false,
          latest.isSeeMore,
        ));
      },
      (r) async {
        final deletedRepliesCount = !isReply
            ? math.max(
                deletedComment.replies?.length ?? 0,
                deletedComment.repliesCount ?? 0,
              )
            : 0;
        final totalDeleted = 1 + deletedRepliesCount;

        final updatedFeed = latest.feed.copyWith(
          commentsCount: ((latest.feed.commentsCount ?? 0) - totalDeleted) < 0
              ? 0
              : (latest.feed.commentsCount ?? 0) - totalDeleted,
        );

        try {
          sl<CommunityCubit>().updatePost(updatedFeed);
        } catch (_) {}

        // Keep the item mounted so the exit animation can play.
        emit(ShowSingleFeedState.loaded(
          latest.commentsResponse,
          changeCounter + 1,
          updatedFeed,
          false,
          false,
          '',
          null,
          false,
          true,
          false,
          false,
          latest.isSeeMore,
        ));

        _beginExitAnimation(commentId);
      },
    );
  }

  final Map<int, GlobalKey<AnimatedListState>> listKeyForReplies = {};

//! delete reply
  Future<void> deleteReplyOnComment(
    String replyId,
    CommentModelInCommunity commentModel,
    int replyIndex,
    PostCommunityModel feed,
    GetCommentsInCommunityModelResponse commentsResponse,
    HomeModelResponse homeDataModel,
    DoctorModel currentDoctorModel,
  ) async {
    deleteCommentId = replyId;

    final currentState = state.maybeMap(
      orElse: () => null,
      loaded: (value) => value,
    );

    if (currentState == null) return;

    emit(
      ShowSingleFeedState.loaded(
        currentState.commentsResponse,
        changeCounter,
        currentState.feed,
        false,
        false,
        '',
        null,
        true,
        false,
        false,
        false,
        false,
      ),
    );

    final result =
        await _deleteCommentOnPostInCommunityUsecase.execute(replyId);

    // As it is now: comments read or sent meanwhile are in it.
    final latest = state.maybeMap(
      orElse: () => currentState,
      loaded: (value) => value,
    );

    result.fold(
      (failure) {
        deleteCommentId = '';
        emit(
          ShowSingleFeedState.loaded(
            latest.commentsResponse,
            changeCounter,
            latest.feed,
            false,
            false,
            failure.message,
            null,
            false,
            false,
            false,
            false,
            latest.isSeeMore,
          ),
        );
      },
      (success) async {
        final updatedFeed = latest.feed.copyWith(
          commentsCount: ((latest.feed.commentsCount ?? 0) - 1) < 0
              ? 0
              : (latest.feed.commentsCount ?? 0) - 1,
        );

        try {
          sl<CommunityCubit>().updatePost(updatedFeed);
        } catch (_) {}

        // Keep the reply mounted so the exit animation can play.
        emit(
          ShowSingleFeedState.loaded(
            latest.commentsResponse,
            changeCounter + 1,
            updatedFeed,
            false,
            false,
            '',
            null,
            false,
            true,
            false,
            false,
            latest.isSeeMore,
          ),
        );

        _beginExitAnimation(replyId);
      },
    );
  }

  //! create reply

  /// True when the server took it.
  Future<bool> createReplyOnComment(
    String postId,
    String commentId,
    CommentModelInCommunity parentComment,
    DoctorModel currentDoctorModel, {
    String? commentText,
    String? sentText,
    List<File> pictures = const [],
    VoiceNoteDraft? voice,
  }) async {
    final replyText = (commentText ?? commentContent.text).trim();
    commentContent.clear();
    commentFocusNode.unfocus();
    // Keep reply chip until success so composer height doesn't jump mid-send.

    // Start the loading state for sending a reply
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) => ShowSingleFeedState.loaded(
          value.commentsResponse,
          changeCounter,
          value.feed,
          false,
          false,
          '',
          value.highlightedCommentId,
          value.isDeleteCommentLoading,
          value.isDeleteCommentLoaded,
          true, // Sending a reply
          false,
          value.isSeeMore,
        ),
      ),
    );

    // Execute the use case for creating a reply
    final result = await _sendWithFiles(
      pictures,
      voice,
      (upload) => _createReplyOnCommentInCommunityUsecase.execute(
        CreateReplyOnCommentInCommunityUsecaseInput(
          postId: postId,
          comment: sentText ?? replyText,
          parentId: int.parse(commentId),
          upload: upload,
        ),
      ),
    );

    // Handle the result
    result.fold(
      // Error case
      (failure) {
        emit(
          state.maybeMap(
            orElse: () => state,
            loaded: (value) => ShowSingleFeedState.loaded(
              value.commentsResponse,
              changeCounter,
              value.feed,
              false,
              false,
              failure.message,
              value.highlightedCommentId,
              value.isDeleteCommentLoading,
              value.isDeleteCommentLoaded,
              false,
              false,
              value.isSeeMore,
            ),
          ),
        );
      },
      // Success case
      (success) async {
        // Get current state
        final currentState = state.maybeMap(
          orElse: () => null,
          loaded: (value) => value,
        );

        if (currentState == null) return;

        // Update the feed's comments count
        final updatedFeed = currentState.feed.copyWith(
          commentsCount: (currentState.feed.commentsCount ?? 0) + 1,
        );
        try {
          sl<CommunityCubit>().updatePost(updatedFeed);
        } catch (_) {}

        // Create the new reply model
        final existingComments =
            currentState.commentsResponse.data?.data ??
                const <CommentModelInCommunity>[];
        final optimisticDoctor = _doctorForOptimisticOwnComment(
          currentDoctorModel,
          comments: existingComments,
          feed: updatedFeed,
        );
        final newReply = CommentModelInCommunity(
          id: success.data!.id,
          feedPostId: parentComment.feedPostId,
          parentId: parentComment.id,
          doctorId: optimisticDoctor.id ?? currentDoctorModel.id,
          doctor: optimisticDoctor,
          comment: sentText == null || sentText == replyText
              ? replyText
              : success.data!.comment ?? replyText,
          mentions: success.data!.mentions,
          voiceNote: success.data!.voiceNote,
          images: success.data!.images,
          createdAt: DateTime.now().toIso8601String(),
          updatedAt: DateTime.now().toIso8601String(),
          likesCount: 0,
          repliesCount: 0,
          isLiked: false,
          replies: [],
        );

        // Under the parent comment as it is now, with the replies and likes
        // that came while this one was sent.
        final updatedComments = (currentState.commentsResponse.data?.data ?? [])
            .map((comment) => comment.id == parentComment.id
                ? comment.copyWith(
                    replies: [...(comment.replies ?? []), newReply],
                    repliesCount: (comment.repliesCount ?? 0) + 1,
                  )
                : comment)
            .toList();

        // Create updated comments response
        final updatedCommentsResponse = currentState.commentsResponse.copyWith(
          data: currentState.commentsResponse.data?.copyWith(
            data: updatedComments,
            total: (currentState.commentsResponse.data?.total ??
                    updatedComments.length) +
                1,
          ),
        );

        commentToReply = null;
        replyToAnswer = null;

        emit(
          ShowSingleFeedState.loaded(
            updatedCommentsResponse,
            changeCounter + 1,
            updatedFeed,
            false,
            false,
            '',
            success.data!.id.toString(), // Highlight the new reply
            currentState.isDeleteCommentLoading,
            currentState.isDeleteCommentLoaded,
            false,
            true, // Reply sent successfully
            currentState.isSeeMore,
          ),
        );

        await _revealNewlyAddedItem(
          success.data!.id.toString(),
          alignment: 0.35,
        );
        await _clearHighlightSoon();
        commentContent.clear();
      },
    );
    return result.isRight();
  }
}
