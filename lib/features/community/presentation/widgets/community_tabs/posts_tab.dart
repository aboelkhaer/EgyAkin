import 'package:egy_akin/features/home/presentation/widgets/account_notices.dart';
import 'package:egy_akin/app/shared/functions/signed_in_account.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/presentation/widgets/community_chrome_scope.dart';
import 'package:egy_akin/features/community/presentation/widgets/post_removal_animator.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';

class PostsTab extends StatefulWidget {
  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;
  final ScrollController feedsScrollController;
  final Widget? listHeader;

  /// Chooses between all posts and those of the doctors I follow. Stays on
  /// screen while the feed loads or fails, so the choice can be taken back.
  final Widget? feedScope;

  /// Shown when the doctors I follow have no posts.
  final Widget? emptyFollowing;

  const PostsTab({
    super.key,
    required this.currentDoctorModel,
    required this.homeDataModel,
    required this.feedsScrollController,
    this.listHeader,
    this.feedScope,
    this.emptyFollowing,
  });

  @override
  State<PostsTab> createState() => _PostsTabState();
}

class _PostsTabState extends State<PostsTab> {
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _setupScrollListener();
    // Reset pagination state when widget is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      CommunityCubit.get(context).resetPaginationState();
    });
  }

  @override
  void didUpdateWidget(PostsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.feedsScrollController != widget.feedsScrollController) {
      _setupScrollListener();
    }
  }

  void _setupScrollListener() {
    // Remove any existing listener first to prevent duplicates
    widget.feedsScrollController.removeListener(_onScroll);
    // Add the new listener
    widget.feedsScrollController.addListener(_onScroll);
  }

  void _onScroll() {
    // Check if scroll controller is still valid
    if (!widget.feedsScrollController.hasClients) return;

    final cubit = CommunityCubit.get(context);

    // Don't load more if already loading, at last page, or not near bottom
    if (!_isLoadingMore &&
        !cubit.isLoadingMoreForScroll &&
        !cubit.isLastPage &&
        widget.feedsScrollController.position.pixels >=
            widget.feedsScrollController.position.maxScrollExtent - 300) {
      _isLoadingMore = true;
      cubit.isLoadingMoreForScroll = true;
      cubit.loadMoreFeeds();
      // Reset loading flag after a delay to prevent multiple calls
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (mounted) {
          setState(() {
            _isLoadingMore = false;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    widget.feedsScrollController.removeListener(_onScroll);
    super.dispose();
  }

  Widget _underScope(Widget body) {
    final scope = widget.feedScope;
    if (scope == null) return body;
    return Column(children: [scope, Expanded(child: body)]);
  }

  /// What scrolls with the posts, above them.
  Widget? get _header {
    final scope = widget.feedScope;
    final header = widget.listHeader;
    final switchAccount = signedInIsCommunityOnly()
        ? FollowPatientsCard(
            onSwitch: () =>
                navigatorKey.currentState?.pushNamed(AppRoutes.doctorProfile),
          )
        : null;
    if (scope == null && switchAccount == null) return header;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [?switchAccount, ?header, ?scope],
    );
  }

  @override
  Widget build(BuildContext context) {
    CommunityCubit cubit = CommunityCubit.get(context);
    final chromeInset = CommunityChromeScope.of(context);
    final endInset = CommunityChromeScope.endInsetOf(context);

    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDarkMode = themeState is ThemeLoaded && themeState.isDarkMode;

        return Container(
          decoration: BoxDecoration(
            color:
                isDarkMode ? AppColors.darkScaffoldBG : const Color(0xFFFBF8F2),
          ),
          child: BlocBuilder<CommunityCubit, CommunityState>(
            buildWhen: (previous, current) {
              // Avoid rebuilding the whole list on unrelated cubit noise.
              return previous.runtimeType != current.runtimeType ||
                  previous != current;
            },
            builder: (context, state) {
              return state.maybeWhen(
                orElse: () {
                  return CenteredScrollPadding(
                    maxWidth: ContentWidth.feed,
                    builder: (context, gutter) => Padding(
                      padding: EdgeInsets.only(
                        top: chromeInset,
                        left: gutter,
                        right: gutter + endInset,
                      ),
                      child: _underScope(
                        const ShimmerLoadingFeeds(
                          numberOfShimmer: 5,
                        ),
                      ),
                    ),
                  );
                },
                error: (message) => Padding(
                  padding: EdgeInsets.only(top: chromeInset),
                  child: _underScope(
                    LoadErrorView(
                      message: message,
                      onRetry: () => CommunityCubit.get(context).getAllFeeds(),
                    ),
                  ),
                ),
                loaded: (
                  feedsResponse,
                  isDeletePostLoading,
                  isDeletePostLoaded,
                  message,
                  isSeeMore,
                  changeCounter,
                ) {
                  final header = _header;
                  final headerCount = header != null ? 1 : 0;
                  final emptyFollowing =
                      cubit.followingOnly ? widget.emptyFollowing : null;
                  final feeds = feedsResponse.data!.data!;

                  return Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Expanded(
                        child: RefreshIndicator(
                          edgeOffset: chromeInset,
                          onRefresh: () async {
                            await cubit.getAllFeeds();
                          },
                          child: CenteredScrollPadding(
                            maxWidth: ContentWidth.feed,
                            builder: (context, gutter) => feeds.isEmpty
                                ? SingleChildScrollView(
                                    controller: widget.feedsScrollController,
                                    physics: const BouncingScrollPhysics(
                                      parent: AlwaysScrollableScrollPhysics(),
                                    ),
                                    padding: EdgeInsets.only(
                                      top: chromeInset,
                                      left: gutter,
                                      right: gutter + endInset,
                                    ),
                                    child: Column(
                                      children: [
                                        ?header,
                                        if (emptyFollowing != null)
                                          emptyFollowing
                                        else ...[
                                          SizedBox(height: 80.h),
                                          DashboardEmptyState(
                                            isDark: isDarkMode,
                                            icon: Icons.article_outlined,
                                            title: context
                                                .tr(AppStrings.noPostsYet),
                                            subtitle: context.tr(
                                              AppStrings
                                                  .communityPostsWillShowHere,
                                            ),
                                            hint: context.tr(
                                              AppStrings.pullDownToRefreshFeed,
                                            ),
                                            hintIcon: Icons.refresh_rounded,
                                          ),
                                        ],
                                        SizedBox(height: 80.h),
                                      ],
                                    ),
                                  )
                                : ListView.builder(
                                    itemCount: headerCount +
                                        feeds.length +
                                        (isSeeMore ? 1 : 0),
                                    controller: widget.feedsScrollController,
                                    physics: const BouncingScrollPhysics(
                                      parent: AlwaysScrollableScrollPhysics(),
                                    ),
                                    // Prefetch off-screen items for Facebook-like smoothness.
                                    cacheExtent: 900,
                                    keyboardDismissBehavior:
                                        ScrollViewKeyboardDismissBehavior
                                            .onDrag,
                                    padding: EdgeInsets.only(
                                      top: chromeInset,
                                      left: gutter,
                                      right: gutter + endInset,
                                      bottom: 60.h +
                                          MediaQuery.viewInsetsOf(context)
                                              .bottom,
                                    ),
                                    itemBuilder: (context, index) {
                                      if (header != null && index == 0) {
                                        return header;
                                      }

                                      final feedIndex = index - headerCount;

                                      if (feedIndex == feeds.length) {
                                        return Container(
                                          padding: EdgeInsets.symmetric(
                                              vertical: 20.h),
                                          child: const Center(
                                            child: SizedBox(
                                              height: 20,
                                              width: 20,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            ),
                                          ),
                                        );
                                      }

                                      final feed = feeds[feedIndex];
                                      final postId = feed.id.toString();
                                      return RepaintBoundary(
                                        child: PostRemovalAnimator(
                                          key: ValueKey('feed_$postId'),
                                          animateOut: cubit.removingPostIds
                                              .contains(postId),
                                          onExitComplete: () =>
                                              cubit.finishRemovingPost(postId),
                                          child: PostCard(
                                            feed: feed,
                                            homeDataModel: widget.homeDataModel,
                                            currentDoctorModel:
                                                widget.currentDoctorModel,
                                            showPostFrom:
                                                ShowPostFromEnum.feedsTab.name,
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
