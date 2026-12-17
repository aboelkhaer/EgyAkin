import 'package:egy_akin/features/community/presentation/widgets/post_removal_animator.dart';
import 'package:egy_akin/features/community_search/presentation/cubit/community_search_state.dart';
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
      _cubit.isSearchContentEmpty = false;
      _cubit.searchValue = widget.initialValueInSearch;
      _cubit.getResponseOfSearchInCommunity(100);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_cubit.isLastPage || _cubit.isLoadingMoreForScroll) return;

    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    const threshold = 200.0;

    if (maxScroll - currentScroll <= threshold) {
      _cubit.isLoadingMoreForScroll = true;
      final searchValue = widget.initialValueInSearch ?? _cubit.searchValue;

      if (searchValue?.isNotEmpty ?? false) {
        _cubit.loadMorePosts(searchValue!);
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

        return PopScope(
          onPopInvoked: (didPop) {
            if (didPop) {
              // Clear search results when navigating back
              cubit.clearSearchResults();
            }
          },
          child: Scaffold(
            backgroundColor:
                isDarkMode ? AppColors.darkScaffoldBG : Colors.white,
            appBar: PreferredSize(
              preferredSize: const Size.fromHeight(0),
              child: AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                systemOverlayStyle: isDarkMode
                    ? SystemUiOverlayStyle.light
                    : SystemUiOverlayStyle.dark,
              ),
            ),
            body: Column(
              children: [
                // Header with Search and Add Button
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
                  child: Row(
                    children: [
                      IconButton(tooltip: MaterialLocalizations.of(context).backButtonTooltip, 
                        onPressed: () {
                          navigatorKey.currentState?.pop();
                        },
                        icon: Icon(
                          Icons.arrow_back_ios,
                          color:
                              isDarkMode ? AppColors.darkTitle : Colors.black,
                        ),
                      ),
                      Expanded(
                        child: CustomTextFormField(
                          title: context.tr(AppStrings.searchInCommunity),
                          textAlign: TextAlign.center,
                          isSearchIconInCenter:
                              cubit.isSearchContentEmpty ? true : false,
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
                      const SizedBox(width: 10),
                      IconButton(tooltip: context.tr(AppStrings.add), 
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
                        icon: Icon(
                          Icons.add,
                          size: 30,
                          color:
                              isDarkMode ? AppColors.darkTitle : Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
                Divider(
                  color:
                      isDarkMode ? AppColors.darkBorder : Colors.grey.shade200,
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
                      return state.maybeWhen(
                        orElse: () {
                          // Show empty state for initial state
                          if (widget.initialValueInSearch != null) {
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

                          if (cubit.isSearchContentEmpty ||
                              (cubit.searchValue?.isEmpty ?? true)) {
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

                          return response.data!.data!.isEmpty ||
                                  response.data!.data == null
                              ? Center(
                                  child: DashboardEmptyState(
                                    isDark: isDarkMode,
                                    icon: Icons.search_off_rounded,
                                    title:
                                        '${context.tr(AppStrings.noPostsFoundFor)} “${cubit.searchValue}”',
                                    subtitle: context
                                        .tr(AppStrings.tryDifferentSearchTerms),
                                    hint: context.tr(
                                      AppStrings.checkSpellingOrFewerWords,
                                    ),
                                    hintIcon: Icons.tips_and_updates_outlined,
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: response.data!.data!.length,
                                  controller: _scrollController,
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  padding: EdgeInsets.fromLTRB(
                                    0,
                                    8.h,
                                    0,
                                    60.h,
                                  ),
                                  itemBuilder: (context, index) {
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
                                        highlightWord: _cubit.searchValue,
                                        viewPollWidget: ViewPollWidget(
                                          poll: feed.poll,
                                          currentDoctorModel:
                                              widget.currentDoctorModel,
                                          homeDataModel: widget.homeDataModel,
                                          selectedOptions: _cubit
                                                  .postSelectedOptions[
                                                      feed.id] ??
                                              {},
                                          onAddOption:
                                              (pollId, option) async {
                                            await _cubit.addOptionOnPoll(
                                                pollId, option);
                                          },
                                          initiallyExpanded: false,
                                          selectedOption: _cubit
                                              .postSelectedOption[feed.id],
                                          onOptionSelected: (optionId) {
                                            _cubit.postSelectedOption[
                                                feed.id!] = optionId;
                                            _cubit.addVoteAndUnVote(
                                              feed.poll!.id.toString(),
                                              optionId!,
                                            );
                                            _cubit.refreshScreen();
                                          },
                                          onOptionToggled:
                                              (optionId, isSelected) {
                                            _cubit.postSelectedOptions[
                                                feed.id!] ??= {};
                                            _cubit.addVoteAndUnVote(
                                              feed.poll!.id.toString(),
                                              optionId,
                                            );
                                            if (isSelected) {
                                              _cubit
                                                  .postSelectedOptions[
                                                      feed.id!]!
                                                  .add(optionId);
                                            } else {
                                              _cubit
                                                  .postSelectedOptions[
                                                      feed.id!]!
                                                  .remove(optionId);
                                            }
                                            _cubit.refreshScreen();
                                          },
                                        ),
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
                            ? Column(
                                children: [
                                  SizedBox(
                                    height: 15,
                                    width: 15,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 3,
                                      color: isDarkMode
                                          ? AppColors.darkTitle
                                          : AppColors.primary,
                                    ),
                                  ),
                                  SizedBox(height: 20.h),
                                ],
                              )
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
