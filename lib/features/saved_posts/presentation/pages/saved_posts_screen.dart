import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/community_moderation/presentation/community_moderation.dart';
import 'package:egy_akin/features/community/presentation/widgets/desktop/desktop_post_menu_button.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/community/presentation/widgets/desktop/desktop_posts_page.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/app/shared/functions/feed_post_manage.dart';
import 'package:egy_akin/features/saved_posts/presentation/cubit/saved_posts_state.dart';
import 'package:egy_akin/features/show_single_feed/presentation/widgets/delete_feed_post_dialog.dart';

import '../../../../exports.dart';

class SavedPostsScreen extends StatefulWidget {
  final HomeModelResponse homeDataModel;
  final DoctorModel currentDoctorModel;
  final String doctorId;
  final String doctorName;
  const SavedPostsScreen({
    super.key,
    required this.homeDataModel,
    required this.currentDoctorModel,
    required this.doctorId,
    required this.doctorName,
  });

  @override
  State<SavedPostsScreen> createState() => _SavedPostsScreenState();
}

class _SavedPostsScreenState extends State<SavedPostsScreen> {
  SavedPostsCubit? _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<SavedPostsCubit>();
    _cubit!.getSavedPosts(widget.doctorId);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_cubit == null || _cubit!.isClosed) return;
      _cubit!.scrollController = ScrollController();
      _cubit!.scrollController!.addListener(_onScroll);
    });
  }

  @override
  void dispose() {
    if (_cubit != null && !_cubit!.isClosed) {
      _cubit!.scrollController!.dispose();
    }
    super.dispose();
  }

  void _onScroll() {
    if (context.read<SavedPostsCubit>().isLastPage) {
      return;
    } else {
      final maxScroll = context
          .read<SavedPostsCubit>()
          .scrollController!
          .position
          .maxScrollExtent;
      final currentScroll =
          context.read<SavedPostsCubit>().scrollController!.position.pixels;
      const threshold = 200.0;
      if (context.read<SavedPostsCubit>().isLoadingMoreForScroll == false &&
          maxScroll - currentScroll <= threshold) {
        context.read<SavedPostsCubit>().isLoadingMoreForScroll = true;

        context.read<SavedPostsCubit>().loadMoreFeeds(widget.doctorId);
      }
    }
  }

  Widget _buildPosts(SavedPostsCubit cubit, bool isDark) {
    final desktop = context.isDesktopLayout;
    final c = isDark ? NewLookColors.dark : NewLookColors.light;
    final primary = desktop ? HomeDashboardColors.primary(isDark) : c.accent;
    final titleColor = desktop ? HomeDashboardColors.title(isDark) : c.muted;
    return BlocBuilder<SavedPostsCubit, SavedPostsState>(
            builder: (context, state) {
              return state.maybeWhen(
                orElse: () {
                  return const SizedBox.shrink();
                },
                error: (message) {
                  if (!desktop) return const SizedBox.shrink();
                  return Align(
                    alignment: Alignment.topCenter,
                    child: AppEmptyState(
                      message: message,
                      actionLabel: context.tr(AppStrings.tryAgain),
                      onAction: () => cubit.getSavedPosts(widget.doctorId),
                    ),
                  );
                },
                loading: () {
                  if (desktop) {
                    return NLSkeleton(kind: NLSkeletonKind.cards, isDark: isDark);
                  }
                  return const ShimmerLoadingFeeds(
                    numberOfShimmer: 5,
                  );
                },
                loaded: (
                  response,
                  snackBarMessage,
                  dialogMessage,
                  isDeletePostLoading,
                  isDeletePostLoaded,
                  isSeeMore,
                  changeCounter,
                ) {
                  final posts = response.data?.data ?? [];
                  if (posts.isEmpty) {
                    if (desktop) {
                      return Align(
                        alignment: Alignment.topCenter,
                        child: AppEmptyState(
                          message: context.tr(AppStrings.noSavedPostsYet),
                        ),
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: () => cubit.getSavedPosts(widget.doctorId),
                      color: primary,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        children: [
                          SizedBox(
                            height: MediaQuery.sizeOf(context).height * 0.62,
                            child: _SavedPostsEmptyState(
                              isDark: isDark,
                              primary: primary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return Column(
                      children: [
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: () {
                              return cubit.getSavedPosts(widget.doctorId);
                            },
                            color: primary,
                            child: ListView.builder(
                              itemCount: posts.length,
                              physics: const AlwaysScrollableScrollPhysics(),
                              controller: cubit.scrollController,
                              padding: desktop
                                  ? DesktopPostsPage.listPadding
                                  : EdgeInsets.fromLTRB(
                                      0,
                                      16,
                                      0,
                                      32 + MediaQuery.paddingOf(context).bottom,
                                    ),
                              itemBuilder: (context, index) {
                                var feed = posts[index];
                                return PostCard(
                                  feed: feed,
                                  homeDataModel: widget.homeDataModel,
                                  isCommunitySearch: true,
                                  showPostFrom:
                                      ShowPostFromEnum.savedPosts.name,
                                  currentDoctorModel: widget.currentDoctorModel,
                                  onLikeAndUnlikeAdditional: () {
                                    cubit.addLikeOrUnlikeOnPost(
                                      feed.id.toString(),
                                      likeOrUnlike:
                                          feed.isLiked! ? 'unlike' : 'like',
                                    );
                                  },
                                  onSaveAndUnSaveAdditional: () {
                                    cubit.addSaveOrUnsaveOnPost(
                                      feed.id.toString(),
                                      saveOrUnsave:
                                          feed.isSaved == true ? 'unsave' : 'save',
                                    );
                                  },
                                  onDeleteAdditional: () {
                                    // cubit.deletePost(feed.id.toString());
                                  },
                                  isAllDoctorPosts: true,
                                  allDoctorPostsMenu: BlocConsumer<
                                      SavedPostsCubit, SavedPostsState>(
                                    listener: (context, state) {
                                      state.maybeWhen(
                                        orElse: () {},
                                        error: (message) {
                                          showHintDialog(
                                              context: context,
                                              dialogType: DialogType.error,
                                              message: message);
                                        },
                                        loaded: (
                                          response,
                                          snackBarMessage,
                                          dialogMessage,
                                          isDeletePostLoading,
                                          isDeletePostLoaded,
                                          isSeeMore,
                                          changeCounter,
                                        ) {
                                          if (snackBarMessage != '') {
                                            customSnackBar(
                                                context: context,
                                                message: snackBarMessage);
                                          }
                                        },
                                      );
                                    },
                                    builder: (context, state) {
                                      return state.maybeWhen(
                                        orElse: () {
                                          return const SizedBox.shrink();
                                        },
                                        loaded: (
                                          response,
                                          snackBarMessage,
                                          dialogMessage,
                                          isDeletePostLoading,
                                          isDeletePostLoaded,
                                          isSeeMore,
                                          changeCounter,
                                        ) {
                                          if (isDeletePostLoading &&
                                              (feed.id.toString() ==
                                                  cubit.postIdDeleted)) {
                                            return Row(
                                              children: [
                                                IconButton(tooltip: MaterialLocalizations.of(context).showMenuTooltip, 
                                                    onPressed: () {},
                                                    hoverColor:
                                                        Colors.transparent,
                                                    highlightColor:
                                                        Colors.transparent,
                                                    splashColor:
                                                        Colors.transparent,
                                                    icon: const Icon(
                                                      Icons.more_vert,
                                                      color: Colors.transparent,
                                                    )),
                                                const SizedBox(
                                                  height: 15,
                                                  width: 15,
                                                  child:
                                                      CircularProgressIndicator(
                                                    strokeWidth: 3,
                                                  ),
                                                ),
                                                const SizedBox(width: 10),
                                              ],
                                            );
                                          }

                                          final canManage = canManageFeedPost(
                                            feed: feed,
                                            currentDoctor:
                                                widget.currentDoctorModel,
                                            homeData: widget.homeDataModel,
                                          );
                                          final moderation = ModerationTarget.ofPost(
                                            feed,
                                            widget.currentDoctorModel,
                                          );
                                          if (!canManage) {
                                            return moderation == null
                                                ? const SizedBox.shrink()
                                                : PostModerationMenuButton(
                                                    target: moderation,
                                                    color: titleColor,
                                                  );
                                          }

                                          void onSelected(String value) {
                                                    switch (value) {
                                                      case kReportMenuValue:
                                                      case kBlockMenuValue:
                                                        onModerationSelected(
                                                          context,
                                                          value,
                                                          moderation,
                                                        );
                                                        break;
                                                      case 'Edit':
                                                        navigatorKey
                                                            .currentState
                                                            ?.pushNamed(
                                                          AppRoutes
                                                              .createPostInCommunity,
                                                          arguments: AppRoutesArgs
                                                              .createPostInCommunityRouteArgs(
                                                            currentDoctorModel:
                                                                widget
                                                                    .currentDoctorModel,
                                                            homeDataModel: widget
                                                                .homeDataModel,
                                                            feed: feed,
                                                          ),
                                                        );
                                                        break;
                                                      case 'Delete':
                                                        showDeleteFeedPostDialog(
                                                          context: context,
                                                          post: feed,
                                                          onConfirm: () =>
                                                              cubit.deletePost(
                                                            feed.id.toString(),
                                                          ),
                                                        );
                                                        break;
                                                    }
                                                  }

                                          if (context.isDesktopLayout) {
                                            return DesktopPostMenuButton(
                                              onSelected: onSelected,
                                              moderation: moderation,
                                            );
                                          }

                                          Widget item(IconData icon, String label,
                                                  Color color) =>
                                              Row(
                                                children: [
                                                  Container(
                                                    width: 30,
                                                    height: 30,
                                                    decoration: BoxDecoration(
                                                      color: color.withValues(
                                                          alpha: .1),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              9),
                                                    ),
                                                    child: Icon(icon,
                                                        size: 17, color: color),
                                                  ),
                                                  const SizedBox(width: 10),
                                                  Flexible(
                                                    child: Text(
                                                      context.tr(label),
                                                      style: context
                                                          .nlType.label
                                                          .copyWith(
                                                        fontSize: 14,
                                                        color: c.text,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              );
                                          return PopupMenuButton<String>(
                                                  icon: Icon(
                                                    Icons.more_vert,
                                                    color: titleColor,
                                                  ),
                                                  color: c.surface,
                                                  surfaceTintColor:
                                                      Colors.transparent,
                                                  elevation: 8,
                                                  shadowColor: Colors.black26,
                                                  position:
                                                      PopupMenuPosition.under,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            16),
                                                    side: BorderSide(
                                                        color: c.hairline),
                                                  ),
                                                  onSelected: onSelected,
                                                  itemBuilder:
                                                      (BuildContext context) {
                                                    return [
                                                      PopupMenuItem(
                                                        value: 'Edit',
                                                        child: item(
                                                          Icons.edit_outlined,
                                                          AppStrings.edit,
                                                          c.accent,
                                                        ),
                                                      ),
                                                      PopupMenuItem(
                                                        value: 'Delete',
                                                        child: item(
                                                          Icons
                                                              .delete_outline_rounded,
                                                          AppStrings.delete,
                                                          c.danger,
                                                        ),
                                                      ),
                                                      ...moderationMenuItems(
                                                        context,
                                                        moderation,
                                                      ),
                                                    ];
                                                  },
                                                );
                                        },
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            isSeeMore
                                ? const NLMoreLoading()
                                : GestureDetector(
                                    onTap: () {
                                      // Add logic here if needed
                                    },
                                    child: const Text(
                                      '',
                                    ),
                                  ),
                          ],
                        ),
                      ],
                    );
                },
              );
            },
                  );
  }

  Widget _buildDesktop(SavedPostsCubit cubit, bool isDark) {
    return Scaffold(
      body: DesktopPostsPage(
        title: context.tr(AppStrings.savedPosts),
        homeDataModel: widget.homeDataModel,
        currentDoctorModel: widget.currentDoctorModel,
        posts: _buildPosts(cubit, isDark),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    SavedPostsCubit cubit = SavedPostsCubit.get(context);
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        if (context.isDesktopLayout) return _buildDesktop(cubit, isDark);
        final c = isDark ? NewLookColors.dark : NewLookColors.light;

        return Scaffold(
          backgroundColor: c.background,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NLWineHeader(
                title: context.tr(AppStrings.savedPosts),
                backTooltip: context.tr('Back'),
                onBack: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: _buildPosts(cubit, isDark),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SavedPostsEmptyState extends StatelessWidget {
  final bool isDark;
  final Color primary;

  const _SavedPostsEmptyState({
    required this.isDark,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    final c = isDark ? NewLookColors.dark : NewLookColors.light;
    final type = context.nlType;
    final cardBg = c.surface;
    final border = c.hairline;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88.r,
              height: 88.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    primary.withOpacity(isDark ? 0.28 : 0.16),
                    primary.withOpacity(isDark ? 0.1 : 0.05),
                  ],
                ),
                border: Border.all(color: primary.withOpacity(0.22)),
              ),
              child: Icon(
                Icons.bookmark_border_rounded,
                size: 36.sp,
                color: primary,
              ),
            ),
            SizedBox(height: 18.h),
            Text(
              context.tr(AppStrings.noSavedPostsYet),
              textAlign: TextAlign.center,
              style: type.label.copyWith(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              context.tr(AppStrings.bookmarkPostsToRevisit),
              textAlign: TextAlign.center,
              style: type.small.copyWith(
                fontSize: 13.5,
                height: 1.45,
                color: c.muted,
              ),
            ),
            SizedBox(height: 18.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: border),
                boxShadow: isDark
                    ? null
                    : [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.bookmark_rounded,
                    size: 14.sp,
                    color: primary,
                  ),
                  SizedBox(width: 6.w),
                  Flexible(
                    child: Text(
                      context.tr(AppStrings.tapBookmarkOnAnyPostToSave),
                      style: type.small.copyWith(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: c.muted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
