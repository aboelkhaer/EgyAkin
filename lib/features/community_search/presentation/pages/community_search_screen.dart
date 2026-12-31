import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/community/presentation/widgets/post_removal_animator.dart';
import 'package:egy_akin/features/community_search/presentation/cubit/community_search_state.dart';
import 'package:egy_akin/features/community_search/presentation/widgets/people_results.dart';
import 'package:egy_akin/features/community_search/presentation/widgets/search_motion.dart';
import 'package:egy_akin/features/community_search/presentation/widgets/desktop/desktop_community_search_view.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';

import '../../../../exports.dart';

class CommunitySearchScreen extends StatefulWidget {
  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;
  final String? initialValueInSearch;
  const CommunitySearchScreen({
    super.key,
    required this.currentDoctorModel,
    required this.homeDataModel,
    this.initialValueInSearch,
  });

  @override
  State<CommunitySearchScreen> createState() => _CommunitySearchScreenState();
}

class _CommunitySearchScreenState extends State<CommunitySearchScreen> {
  late final CommunitySearchCubit _cubit;
  late final ScrollController _scrollController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cubit = context.read<CommunitySearchCubit>();
    _scrollController = ScrollController()..addListener(_onScroll);

    // Initialize search if initial value is provided
    if (widget.initialValueInSearch != null) {
      // _searchController.text = widget.initialValueInSearch!;
      _cubit.openWith(widget.initialValueInSearch!);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_cubit.isLastPage ||
        _cubit.isLoadingMoreForScroll ||
        _cubit.searching.value) {
      return;
    }

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    const threshold = 200.0;

    if (maxScroll - currentScroll <= threshold) {
      _cubit.isLoadingMoreForScroll = true;
      if (_cubit.shownQuery.isNotEmpty) {
        _cubit.loadMorePosts(_cubit.shownQuery);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final CommunitySearchCubit cubit = CommunitySearchCubit.get(context);

    if (context.isDesktopLayout) {
      return DesktopCommunitySearchView(
        cubit: cubit,
        currentDoctorModel: widget.currentDoctorModel,
        homeDataModel: widget.homeDataModel,
        scrollController: _scrollController,
        initialValueInSearch: widget.initialValueInSearch,
      );
    }

    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDarkMode = themeState is ThemeLoaded && themeState.isDarkMode;
        final c = isDarkMode ? NewLookColors.dark : NewLookColors.light;

        return PopScope(
          onPopInvoked: (didPop) {
            if (didPop) {
              // Clear search results when navigating back
              cubit.clearSearchResults();
            }
          },
          child: Scaffold(
            backgroundColor: c.background,
            body: Column(
              children: [
                // Header with Search and Add Button
                NLWineHeader(
                  title: context.tr(AppStrings.searchInCommunity),
                  onBack: () {
                    navigatorKey.currentState?.maybePop();
                  },
                  titleWidget: NewLookFields(
                    focusColor: c.panelAccent,
                    child: CustomTextFormField(
                      title: context.tr(AppStrings.searchInCommunity),
                      prefixIcon: SearchStatusIcon(
                        searching: cubit.searching,
                        color: c.muted,
                        activeColor: c.accent,
                      ),
                      initialValue: widget.initialValueInSearch,
                      autoFocus: widget.initialValueInSearch == null
                          ? true
                          : false,
                      textInputType: TextInputType.text,
                      onChanged: (value) {
                        if (value.isNotEmpty) {
                          cubit.currentPage = 1;
                          cubit.isSearchContentEmpty = false;

                          cubit.searchValue = value;

                          cubit.getResponseOfSearchInCommunity();
                        } else {
                          cubit.isSearchContentEmpty = true;
                          cubit.searchValue = value;
                          // Reset to empty state when search is cleared
                          cubit.resetPostsList();
                        }
                      },
                      validator: (value) {
                        return null;
                      },
                    ),
                  ),
                  actions: [
                    NLWineButton(
                      icon: Icons.add_rounded,
                      tooltip: context.tr(AppStrings.add),
                      onPressed: () {
                        navigatorKey.currentState?.pushNamed(
                          AppRoutes.createPostInCommunity,
                          arguments:
                              AppRoutesArgs.createPostInCommunityRouteArgs(
                            currentDoctorModel: widget.currentDoctorModel,
                            homeDataModel: widget.homeDataModel,
                          ),
                        );
                      },
                    ),
                  ],
                ),
                Expanded(
                  child:
                      BlocConsumer<CommunitySearchCubit, CommunitySearchState>(
                    listener: (context, state) {
                      state.maybeWhen(
                        orElse: () {},
                        error: (message) {
                          customSnackBar(context: context, message: message);
                        },
                      );
                    },
                    builder: (context, state) {
                      final isIdle = cubit.shownQuery.isEmpty ||
                          cubit.isSearchContentEmpty ||
                          (cubit.searchValue?.isEmpty ?? true);
                      return SearchViews(
                        searching: cubit.searching,
                        view: state.maybeWhen(
                          orElse: () => SearchView.idle,
                          loading: () => SearchView.loading,
                          loaded: (_, __, ___, ____, _____) => isIdle
                              ? SearchView.idle
                              : SearchView.results,
                        ),
                        child: state.maybeWhen(
                        orElse: () {
                          // Show empty state for initial state
                          if (widget.initialValueInSearch != null &&
                              cubit.searchValue != '') {
                            return const SizedBox.shrink();
                          }
                          return Center(
                            child: DashboardEmptyState(
                              isDark: isDarkMode,
                              icon: Icons.search_rounded,
                              title: context.tr(
                                  AppStrings.startTypingToSearchForPosts),
                              subtitle: context.tr(
                                AppStrings.searchPostsAcrossCommunity,
                              ),
                              hint: context.tr(
                                AppStrings.tryTopicDoctorNameOrKeyword,
                              ),
                              hintIcon: Icons.keyboard_rounded,
                            ),
                          );
                        },
                        loading: () {
                          return const ShimmerLoadingFeeds(
                            numberOfShimmer: 5,
                          );
                        },
                        loaded: (
                          snackBarMessage,
                          dialogMessage,
                          response,
                          isSeeMore,
                          changeCounter,
                        ) {
                          // Check if search is empty and show initial state

                          if (isIdle) {
                            return Center(
                              child: DashboardEmptyState(
                                isDark: isDarkMode,
                                icon: Icons.search_rounded,
                                title: context.tr(
                                    AppStrings.startTypingToSearchForPosts),
                                subtitle: context.tr(
                                  AppStrings.searchPostsAcrossCommunity,
                                ),
                                hint: context.tr(
                                  AppStrings.tryTopicDoctorNameOrKeyword,
                                ),
                                hintIcon: Icons.keyboard_rounded,
                              ),
                            );
                          }

                          final people = PeopleResults(
                            key: const ValueKey('search-people'),
                            people: cubit.people,
                            homeDataModel: widget.homeDataModel,
                            currentDoctorModel: widget.currentDoctorModel,
                          );
                          return response.data?.data?.isEmpty ?? true
                              ? ListView(
                                  key: ValueKey('none-${cubit.shownQuery}'),
                                  padding: EdgeInsets.only(top: 12, bottom: 60.h),
                                  children: [
                                  people,
                                  DashboardEmptyState(
                                    isDark: isDarkMode,
                                    icon: Icons.search_off_rounded,
                                    title:
                                        '${context.tr(AppStrings.noPostsFoundFor)} “${cubit.shownQuery}”',
                                    subtitle: context
                                        .tr(AppStrings.tryDifferentSearchTerms),
                                    hint: context.tr(
                                      AppStrings.checkSpellingOrFewerWords,
                                    ),
                                    hintIcon: Icons.tips_and_updates_outlined,
                                  ),
                                  ],
                                )
                              : ListView.builder(
                                  // New results start from the top.
                                  key: ValueKey('found-${cubit.shownQuery}'),
                                  itemCount: response.data!.data!.length + 1,
                                  controller: _scrollController,
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: EdgeInsets.fromLTRB(
                                    0,
                                    12,
                                    0,
                                    60.h,
                                  ),
                                  itemBuilder: (context, row) {
                                    if (row == 0) return people;
                                    final index = row - 1;
                                    var feed = response.data!.data![index];
                                    final postId = feed.id.toString();
                                    return PostRemovalAnimator(
                                      key: ValueKey('search_feed_$postId'),
                                      animateOut: cubit.removingPostIds
                                          .contains(postId),
                                      onExitComplete: () =>
                                          cubit.finishRemovingPost(postId),
                                      child: PostCard(
                                        feed: feed,
                                        homeDataModel: widget.homeDataModel,
                                        isCommunitySearch: true,
                                        showPostFrom:
                                            ShowPostFromEnum.searchTab.name,
                                        currentDoctorModel:
                                            widget.currentDoctorModel,
                                        highlightWord: cubit.shownQuery,
                                        onLikeAndUnlikeAdditional: () {
                                          cubit.addLikeOrUnlikeOnPost(
                                            feed.id.toString(),
                                            likeOrUnlike: feed.isLiked!
                                                ? 'unlike'
                                                : 'like',
                                          );
                                        },
                                        onSaveAndUnSaveAdditional: () {
                                          cubit.addSaveOrUnsaveOnPost(
                                            feed.id.toString(),
                                            saveOrUnsave:
                                                feed.isSaved == true
                                                    ? 'unsave'
                                                    : 'save',
                                          );
                                        },
                                        onDeleteAdditional: () {
                                          cubit.deletePost(
                                              feed.id.toString());
                                        },
                                      ),
                                    );
                                  },
                                );
                        },
                        ),
                      );
                    },
                  ),
                ),
                BlocBuilder<CommunitySearchCubit, CommunitySearchState>(
                  builder: (context, state) {
                    return state.maybeWhen(
                      orElse: () {
                        return const SizedBox.shrink();
                      },
                      loaded: (
                        snackBarMessage,
                        dialogMessage,
                        response,
                        isSeeMore,
                        changeCounter,
                      ) {
                        return isSeeMore
                            ? const NLMoreLoading()
                            : const SizedBox.shrink();
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
