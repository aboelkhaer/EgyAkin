import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/widgets/profile_list_look.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/widgets/profile_parts.dart'
    show ProfileAvatar, VerifiedMark;
import 'package:egy_akin/features/v4_patient_file/presentation/widgets/patient_panel_parts.dart'
    show panelGlass;
import 'package:egy_akin/features/community_moderation/presentation/community_moderation.dart';
import 'package:egy_akin/features/community/presentation/widgets/desktop/desktop_post_menu_button.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/community/presentation/widgets/desktop/desktop_posts_page.dart';
import 'package:egy_akin/app/shared/functions/feed_post_manage.dart';
import 'package:egy_akin/features/show_single_feed/presentation/widgets/delete_feed_post_dialog.dart';

import '../../../../exports.dart';

class AllDoctorPostsScreen extends StatefulWidget {
  final HomeModelResponse homeDataModel;
  final DoctorModel currentDoctorModel;
  final String doctorId;
  final String doctorName;
  const AllDoctorPostsScreen({
    super.key,
    required this.homeDataModel,
    required this.currentDoctorModel,
    required this.doctorId,
    required this.doctorName,
  });

  @override
  State<AllDoctorPostsScreen> createState() => _AllDoctorPostsScreenState();
}

class _AllDoctorPostsScreenState extends State<AllDoctorPostsScreen> {
  AllDoctorPostsCubit? _cubit;

  @override
  void initState() {
    super.initState();
    context.read<AllDoctorPostsCubit>().getAllDoctorPosts(widget.doctorId);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cubit = context.read<AllDoctorPostsCubit>();

      if (!_cubit!.isClosed) {
        _cubit!.scrollController = ScrollController();
        _cubit!.scrollController!.addListener(_onScroll);
      }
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
    if (context.read<AllDoctorPostsCubit>().isLastPage) {
      return;
    } else {
      final maxScroll = context
          .read<AllDoctorPostsCubit>()
          .scrollController!
          .position
          .maxScrollExtent;
      final currentScroll =
          context.read<AllDoctorPostsCubit>().scrollController!.position.pixels;
      const threshold = 200.0;
      if (context.read<AllDoctorPostsCubit>().isLoadingMoreForScroll == false &&
          maxScroll - currentScroll <= threshold) {
        context.read<AllDoctorPostsCubit>().isLoadingMoreForScroll = true;

        context.read<AllDoctorPostsCubit>().loadMoreFeeds(widget.doctorId);
      }
    }
  }

  Widget _buildPosts(AllDoctorPostsCubit cubit, bool isDark) {
    final desktop = context.isDesktopLayout;
    final c = isDark ? NewLookColors.dark : NewLookColors.light;
    final primary = c.accent;
    final titleColor = c.muted;
    final isOwnProfile =
        widget.currentDoctorModel.id.toString() == widget.doctorId;
    return BlocBuilder<AllDoctorPostsCubit, AllDoctorPostsState>(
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
                      onAction: () => cubit.getAllDoctorPosts(widget.doctorId),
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
                          message: context.tr(
                            isOwnProfile
                                ? AppStrings.postsYouPublishWillShowHere
                                : AppStrings.thisDoctorHasntPostedYet,
                          ),
                        ),
                      );
                    }
                    return RefreshIndicator(
                      onRefresh: () {
                        return cubit.getAllDoctorPosts(widget.doctorId);
                      },
                      color: primary,
                      child: ListView(
                        padding: EdgeInsets.zero,
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        children: [
                          NewLookTheme(
                            isDark: isDark,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                              child: _AllPostsEmptyState(
                                isOwnProfile: isOwnProfile,
                              ),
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
                              return cubit.getAllDoctorPosts(widget.doctorId);
                            },
                            color: primary,
                            child: ListView.builder(
                              itemCount: response.data!.data!.length,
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
                                var feed = response.data!.data![index];
                                return PostCard(
                                  feed: feed,
                                  homeDataModel: widget.homeDataModel,
                                  isCommunitySearch: true,
                                  currentDoctorModel: widget.currentDoctorModel,
                                  showPostFrom:
                                      ShowPostFromEnum.allDoctorPosts.name,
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
                                      AllDoctorPostsCubit, AllDoctorPostsState>(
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

  String _title(BuildContext context) => context
      .tr('Posts by {name}')
      .replaceAll('{name}', '\u2068${widget.doctorName}\u2069');

  Widget _buildDesktop(AllDoctorPostsCubit cubit, bool isDark) {
    return Scaffold(
      body: DesktopPostsPage(
        title: _title(context),
        homeDataModel: widget.homeDataModel,
        currentDoctorModel: widget.currentDoctorModel,
        posts: _buildPosts(cubit, isDark),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    AllDoctorPostsCubit cubit = AllDoctorPostsCubit.get(context);
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        if (context.isDesktopLayout) return _buildDesktop(cubit, isDark);
        final c = isDark ? NewLookColors.dark : NewLookColors.light;
        final title = _title(context);

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.light
              .copyWith(statusBarColor: Colors.transparent),
          child: Scaffold(
            backgroundColor: c.background,
            body: SafeArea(
              top: false,
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  NewLookTheme(
                    isDark: isDark,
                    child: BlocBuilder<AllDoctorPostsCubit,
                        AllDoctorPostsState>(
                      builder: (context, state) {
                        final data = state.maybeWhen(
                          loaded: (response, _, __, ___, ____, _____, ______) =>
                              response.data,
                          orElse: () => null,
                        );
                        final posts = data?.data ?? const [];
                        return ProfileListHeader(
                          title: context.tr('Posts'),
                          name: title,
                          maxWidth: ContentWidth.feed,
                          below: widget.doctorName.trim().isEmpty
                              ? null
                              : _DoctorStrip(
                                  name: widget.doctorName,
                                  doctor: posts.isEmpty
                                      ? null
                                      : posts.first.doctor,
                                  total: data?.total,
                                ),
                        );
                      },
                    ),
                  ),
                  Expanded(
                    child: MaxWidthBox(
                      maxWidth: ContentWidth.feed,
                      child: _buildPosts(cubit, isDark),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AllPostsEmptyState extends StatelessWidget {
  final bool isOwnProfile;

  const _AllPostsEmptyState({required this.isOwnProfile});

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return ProfileListEmpty(
      icon: Icons.article_outlined,
      title: context.tr(AppStrings.noPostsYet),
      text: context.tr(isOwnProfile
          ? AppStrings.postsYouPublishWillShowHere
          : AppStrings.thisDoctorHasntPostedYet),
      footer: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: profileInset(c),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isOwnProfile ? Icons.edit_outlined : Icons.refresh_rounded,
              size: 16,
              color: c.accent,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                context.tr(isOwnProfile
                    ? AppStrings.createPostFromCommunityToGetStarted
                    : AppStrings.pullDownToRefreshThisList),
                style: context.nlType.small.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: c.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Whose posts these are, on the wine head.
class _DoctorStrip extends StatelessWidget {
  final String name;
  final DoctorModel? doctor;
  final int? total;

  const _DoctorStrip({required this.name, this.doctor, this.total});

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final d = doctor;
    final own = [d?.firstName, d?.lastName].nonNulls.join(' ').trim();
    final place = d?.workingplace?.trim() ?? '';
    final count = total ?? 0;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: panelGlass(radius: 16),
      child: Row(
        children: [
          ProfileAvatar(
            name: own.isEmpty ? name : own,
            image: (d?.image?.isEmpty ?? true) ? null : d!.image,
            size: 42,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: NLOwnText(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.label.copyWith(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: c.panelText,
                        ),
                      ),
                    ),
                    if (isVerifiedUser(d?.isSyndicateCardRequired)) ...[
                      const SizedBox(width: 5),
                      const VerifiedMark(size: 16),
                    ],
                  ],
                ),
                if (place.isNotEmpty)
                  NLOwnText(
                    place,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.small.copyWith(
                      fontSize: 12.5,
                      color: c.panelMuted,
                    ),
                  ),
              ],
            ),
          ),
          if (count > 0) ...[
            const SizedBox(width: 8),
            ProfileListCount(icon: Icons.article_outlined, count: count),
          ],
        ],
      ),
    );
  }
}
