import 'package:egy_akin/features/community/presentation/voice/voice_note_player.dart';
import 'package:egy_akin/features/community_moderation/presentation/community_moderation.dart';
import 'package:egy_akin/features/community/presentation/widgets/post_actions.dart';
import 'package:egy_akin/features/community/presentation/widgets/desktop/desktop_post_menu_button.dart';
import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/widgets/admin_only_badge.dart';
import 'package:egy_akin/features/community/presentation/widgets/share_button.dart';
import 'package:egy_akin/features/community/presentation/widgets/post_like_action.dart';
import 'package:egy_akin/app/shared/functions/feed_post_manage.dart';
import 'package:egy_akin/features/show_single_feed/presentation/widgets/delete_feed_post_dialog.dart';
import 'package:egy_akin/features/v4_cases/presentation/widgets/case_post_extras.dart';
import '../../../../exports.dart';

class PostCard extends StatelessWidget {
  final PostCommunityModel feed;
  final HomeModelResponse homeDataModel;
  final DoctorModel currentDoctorModel;
  final bool isGroupPosts;
  final bool isCommunitySearch;
  final bool isAllDoctorPosts;
  final Widget? allDoctorPostsMenu;
  final String? highlightWord;
  final String showPostFrom;

  final void Function()? onLikeAndUnlikeAdditional;
  final void Function()? onSaveAndUnSaveAdditional;
  final void Function()? onDeleteAdditional;

  /// For the owner of the group this post is in.
  final VoidCallback? onRemoveFromGroup;

  const PostCard({
    super.key,
    required this.feed,
    required this.homeDataModel,
    required this.currentDoctorModel,
    this.isGroupPosts = false,
    this.onLikeAndUnlikeAdditional,
    this.onSaveAndUnSaveAdditional,
    this.onDeleteAdditional,
    this.onRemoveFromGroup,
    this.allDoctorPostsMenu,
    this.isAllDoctorPosts = false,
    this.isCommunitySearch = false,
    this.highlightWord,
    required this.showPostFrom,
  });

  @override
  Widget build(BuildContext context) {
    CommunityCubit cubit = CommunityCubit.get(context);
    final moderation = ModerationTarget.ofPost(
      feed,
      currentDoctorModel,
    )?.removableFromGroup(onRemoveFromGroup);

    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDarkMode = themeState is ThemeLoaded && themeState.isDarkMode;

        final desktop = context.isDesktopLayout;
        final tokens = context.tokens;
        final c = isDarkMode ? NewLookColors.dark : NewLookColors.light;
        final type = context.nlType;
        return Container(
          margin: desktop
              ? EdgeInsets.only(bottom: isGroupPosts ? 0 : AppSpace.lg)
              : EdgeInsets.only(
                  bottom: isGroupPosts ? 0 : 12,
                  left: isGroupPosts ? 0 : 16,
                  right: isGroupPosts ? 0 : 16,
                ),
          // Desktop: the same flat card as the rest of the desktop kit.
          decoration: desktop
              ? BoxDecoration(
                  color: tokens.surface,
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: tokens.border),
                )
              : BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: c.hairline),
                  boxShadow: isDarkMode
                      ? null
                      : [
                          BoxShadow(
                            color: const Color(0xFF3A1A22).withValues(
                              alpha: 0.05,
                            ),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                ),
          child: Column(
            children: [
              Container(
                padding: desktop
                    ? EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 12.h)
                    : const EdgeInsets.fromLTRB(14, 14, 14, 12),
                child: Column(
                  children: [
                    // Inside the group itself its name says nothing new.
                    !isGroupPosts && feed.group?.id != null
                        ? Column(
                            children: [
                              InkWell(
                                onTap: () {
                                  navigatorKey.currentState?.pushNamed(
                                    AppRoutes.groupDetailsInCommunity,
                                    arguments: AppRoutesArgs
                                        .groupDetailsInCommunityRouteArgs(
                                      currentDoctorModel: currentDoctorModel,
                                      homeDataModel: homeDataModel,
                                      groupId: feed.group!.id.toString(),
                                    ),
                                  );
                                },
                                splashColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                hoverColor: Colors.transparent,
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.groups_outlined,
                                      size: 17,
                                      color: c.muted,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      context.tr(AppStrings.postedAt),
                                      style: type.small.copyWith(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: c.muted,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Flexible(
                                      child: Text(
                                        feed.group!.name ?? '',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: type.label.copyWith(
                                          fontSize: 13,
                                          color: c.accent,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Divider(height: 22, color: c.hairline),
                            ],
                          )
                        : const SizedBox.shrink(),

                    InkWell(
                      onTap: () {
                        navigatorKey.currentState?.pushNamed(
                          AppRoutes.showSingleFeed,
                          arguments: AppRoutesArgs.showSingleFeedRouteArgs(
                            homeDataModel: homeDataModel,
                            currentDoctorModel: currentDoctorModel,
                            feed: feed,
                            isComeFromNotification: false,
                            feedId: '',
                            showPostFrom: showPostFrom,
                          ),
                        );
                      },
                      splashColor: Colors.transparent,
                      highlightColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(80.r),
                              child: GestureDetector(
                                onTap: () {
                                  // Handle user profile navigation here
                                },
                                child: GestureDetector(
                                  onTap: () {
                                    if (feed.doctor?.id == null) return;
                                    navigatorKey.currentState?.pushNamed(
                                      AppRoutes.doctorInfoView,
                                      arguments:
                                          AppRoutesArgs.doctorInfoViewRouteArgs(
                                        doctorId: feed.doctor!.id.toString(),
                                        currentDoctorModel: currentDoctorModel,
                                        currentDoctorPoints: int.tryParse(
                                              homeDataModel.scoreValue ?? '',
                                            ) ??
                                            0,
                                        accountVerification:
                                            homeDataModel.verified ?? false,
                                        initialIndex: 0,
                                        isSyndicateCardRequired: homeDataModel
                                                .isSyndicateCardRequired
                                                ?.toString() ??
                                            '',
                                        currentDoctorRole:
                                            homeDataModel.role?.toString() ??
                                                '',
                                        homeDataModel: homeDataModel,
                                        isNavigateToTheButtonOfInformationTab:
                                            false,
                                      ),
                                    );
                                  },
                                  child: DoctorCircleAvatar(
                                    doctor: feed.doctor,
                                    primary: AppColors.brand(context),
                                    size: desktop ? 40.r : 42,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Flexible(
                                            child: GestureDetector(
                                              onTap: () {
                                                if (feed.doctor?.id == null) return;
                                                navigatorKey.currentState
                                                    ?.pushNamed(
                                                  AppRoutes.doctorInfoView,
                                                  arguments: AppRoutesArgs
                                                      .doctorInfoViewRouteArgs(
                                                    doctorId: feed.doctor!.id
                                                        .toString(),
                                                    currentDoctorModel:
                                                        currentDoctorModel,
                                                    currentDoctorPoints:
                                                        int.tryParse(
                                                              homeDataModel
                                                                      .scoreValue ??
                                                                  '',
                                                            ) ??
                                                            0,
                                                    accountVerification:
                                                        homeDataModel
                                                                .verified ??
                                                            false,
                                                    initialIndex: 0,
                                                    isSyndicateCardRequired:
                                                        homeDataModel
                                                                .isSyndicateCardRequired
                                                                ?.toString() ??
                                                            '',
                                                    currentDoctorRole:
                                                        homeDataModel.role
                                                                ?.toString() ??
                                                            '',
                                                    homeDataModel:
                                                        homeDataModel,
                                                    isNavigateToTheButtonOfInformationTab:
                                                        false,
                                                  ),
                                                );
                                              },
                                              child: Text(
                                                doctorDisplayName(
                                                  feed.doctor,
                                                  fallback: '',
                                                ),
                                                style: type.label.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                  color: c.text,
                                                  fontSize: 15,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ),
                                          doctorIsVerified(feed.doctor)
                                              ? const VerificationIcon(
                                                  isPatientCard: false,
                                                )
                                              : const SizedBox.shrink(),
                                        ],
                                      ),
                                      Text(
                                        [
                                          capitalizeFirstText(
                                                [
                                                  feed.doctor?.workingplace,
                                                  feed.doctor?.specialty,
                                                  context.tr(AppStrings.memberOfGroup),
                                                ]
                                                    .map(
                                                        (e) => (e ?? '').trim())
                                                    .firstWhere(
                                                      (e) => e.isNotEmpty,
                                                      orElse: () => context.tr(
                                                          AppStrings.memberOfGroup),
                                                    ),
                                              ) ??
                                              context.tr(AppStrings.memberOfGroup),
                                          TimeAgoService.instance
                                              .formatTimeAgoFromString(
                                                  feed.createdAt.toString(),
                                                  context),
                                        ]
                                            .where((e) => e.trim().isNotEmpty)
                                            .join(' · '),
                                        style: type.small.copyWith(
                                          color: c.muted,
                                          fontSize: 12.5,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                isAllDoctorPosts
                                    ? allDoctorPostsMenu!
                                    : BlocConsumer<CommunityCubit,
                                        CommunityState>(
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
                                              feedsResponse,
                                              isDeletePostLoading,
                                              isDeletePostLoaded,
                                              message,
                                              isSeeMore,
                                              changeCounter,
                                            ) {
                                              if (message != '') {
                                                customSnackBar(
                                                    context: context,
                                                    message: message);
                                              }
                                            },
                                          );
                                        },
                                        builder: (context, state) {
                                          // From the post itself: the feed may not be
                                          // loaded here (a group opened from a
                                          // notice).
                                          final deleting = state.maybeWhen(
                                            orElse: () => false,
                                            loaded: (_, isDeleting, __, ___,
                                                    ____, _____) =>
                                                isDeleting &&
                                                feed.id.toString() ==
                                                    cubit.postIdDeleted,
                                          );
                                          if (deleting) {
                                            return Row(
                                              children: [
                                                IconButton(
                                                    tooltip:
                                                        MaterialLocalizations
                                                                .of(context)
                                                            .showMenuTooltip,
                                                    onPressed: () {},
                                                    hoverColor:
                                                        Colors.transparent,
                                                    highlightColor:
                                                        Colors.transparent,
                                                    splashColor:
                                                        Colors.transparent,
                                                    icon: const Icon(
                                                      Icons.more_vert,
                                                      color: Colors
                                                          .transparent,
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

                                          // Owner: edit/delete own post.
                                          // Admin: edit/delete any post.
                                          final canManage =
                                              canManageFeedPost(
                                            feed: feed,
                                            currentDoctor:
                                                currentDoctorModel,
                                            homeData: homeDataModel,
                                          );
                                          if (!canManage) {
                                            return moderation == null
                                                ? const SizedBox.shrink()
                                                : PostModerationMenuButton(
                                                    target: moderation,
                                                    color: c.muted,
                                                  );
                                          }

                                          final showAdminBadge =
                                              showAdminOnlyBadgeOnFeedPost(
                                            feed: feed,
                                            currentDoctor:
                                                currentDoctorModel,
                                            homeData: homeDataModel,
                                          );

                                          void onSelected(String value) {
                                            switch (value) {
                                              case kRemoveFromGroupMenuValue:
                                              case kReportMenuValue:
                                              case kBlockMenuValue:
                                                onModerationSelected(
                                                  context,
                                                  value,
                                                  moderation,
                                                );
                                                break;
                                              case 'Edit':
                                                navigatorKey.currentState
                                                    ?.pushNamed(
                                                  AppRoutes
                                                      .createPostInCommunity,
                                                  arguments: AppRoutesArgs
                                                      .createPostInCommunityRouteArgs(
                                                    currentDoctorModel:
                                                        currentDoctorModel,
                                                    homeDataModel:
                                                        homeDataModel,
                                                    feed: feed,
                                                  ),
                                                );
                                                break;
                                              case 'Delete':
                                                if (isGroupPosts ||
                                                    isCommunitySearch) {
                                                  showDeleteFeedPostDialog(
                                                    context: context,
                                                    post: feed,
                                                    onConfirm: () {
                                                      onDeleteAdditional!();
                                                    },
                                                  );
                                                } else {
                                                  showDeleteFeedPostDialog(
                                                    context: context,
                                                    post: feed,
                                                    onConfirm: () {
                                                      cubit.deletePost(
                                                        feed.id.toString(),
                                                      );
                                                    },
                                                  );
                                                }

                                                break;
                                            }
                                          }

                                          if (context.isDesktopLayout) {
                                            return DesktopPostMenuButton(
                                              onSelected: onSelected,
                                              moderation: moderation,
                                            );
                                          }

                                          return PopupMenuButton<String>(
                                            // Over the home's bottom bar.
                                            useRootNavigator: true,
                                            icon: Icon(
                                              Icons.more_vert,
                                              color: c.muted,
                                            ),
                                            onSelected: onSelected,
                                            itemBuilder:
                                                (BuildContext context) {
                                              return [
                                                PopupMenuItem(
                                                  value: 'Edit',
                                                  child: AdminOnlyBadge(
                                                    showBadge:
                                                        showAdminBadge,
                                                    style:
                                                        BadgeStyle.premium,
                                                    fontSize: 8.sp,
                                                    badgePadding: EdgeInsets
                                                        .symmetric(
                                                            horizontal: 3.w,
                                                            vertical:
                                                                0.5.h),
                                                    showIcon: false,
                                                    glowEffect: true,
                                                    pulseAnimation: true,
                                                    badgeText: 'A',
                                                    top: -5,
                                                    right: -5,
                                                    child: Row(
                                                      children: [
                                                        const Icon(
                                                            Icons.edit,
                                                            color: AppColors
                                                                .description),
                                                        SizedBox(
                                                            width: 8.w),
                                                        Text(
                                                          context.tr(
                                                              AppStrings
                                                                  .edit),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                PopupMenuItem(
                                                  value: 'Delete',
                                                  child: AdminOnlyBadge(
                                                    showBadge:
                                                        showAdminBadge,
                                                    style:
                                                        BadgeStyle.premium,
                                                    fontSize: 8.sp,
                                                    badgePadding: EdgeInsets
                                                        .symmetric(
                                                            horizontal: 3.w,
                                                            vertical:
                                                                0.5.h),
                                                    showIcon: false,
                                                    glowEffect: true,
                                                    pulseAnimation: true,
                                                    badgeText: 'A',
                                                    top: -5,
                                                    right: -5,
                                                    child: Row(
                                                      children: [
                                                        const Icon(
                                                            Icons.delete,
                                                            color: AppColors
                                                                .description),
                                                        SizedBox(
                                                            width: 8.w),
                                                        Text(
                                                          context.tr(
                                                              AppStrings
                                                                  .delete),
                                                        ),
                                                      ],
                                                    ),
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
                                      ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // const SizedBox(height: 20),
                    (feed.content ?? '').toString().trim().isEmpty
                        ? const SizedBox.shrink()
                        : Directionality(
                            textDirection: isArabic(feed.content.toString())
                                ? TextDirection.rtl
                                : TextDirection.ltr,
                            child: Row(
                              children: [
                                Flexible(
                                  child: GestureDetector(
                                    onLongPress: () async {
                                      final text = feed.content.toString();
                                      await Clipboard.setData(
                                        ClipboardData(text: text),
                                      );
                                      if (!context.mounted) return;
                                      customSnackBar(
                                        context: context,
                                        message: context
                                            .tr(AppStrings.messageCopied),
                                      );
                                    },
                                    child: HashtagText(
                                      content: feed.content.toString(),
                                      style: desktop
                                          ? null
                                          : type.body.copyWith(
                                              fontSize: 15.5,
                                              height: 1.5,
                                              color: c.text,
                                            ),
                                      mentions: feed.mentions,
                                      trimLines: 4,
                                      currentDoctorModel: currentDoctorModel,
                                      homeDataModel: homeDataModel,
                                      highlightWord: highlightWord,
                                      trimCollapsedText:
                                          context.tr(AppStrings.seeMore),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ],
                ),
              ),

              if (feed.voiceNote case final voice?)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    14,
                    (feed.content ?? '').trim().isEmpty ? 10 : 0,
                    14,
                    10,
                  ),
                  child: VoiceNotePlayer(
                    key: ValueKey('post-voice-${voice.id}'),
                    note: voice,
                  ),
                ),

              CasePostExtras(
                feed: feed,
                currentDoctorModel: currentDoctorModel,
                homeDataModel: homeDataModel,
              ),

              //! Poll UI (if poll exists)
              if (!CasePostExtras.replacesPoll(feed))
                ViewPollWidget(
                  feed: feed,
                  currentDoctorModel: currentDoctorModel,
                  homeDataModel: homeDataModel,
                ),

              ImagesInPostCard(
                feed: feed,
                homeDataModel: homeDataModel,
                currentDoctorModel: currentDoctorModel,
                showPostFrom: showPostFrom,
              ),

              InkWell(
                onTap: () {
                  navigatorKey.currentState?.pushNamed(
                    AppRoutes.showSingleFeed,
                    arguments: AppRoutesArgs.showSingleFeedRouteArgs(
                      homeDataModel: homeDataModel,
                      currentDoctorModel: currentDoctorModel,
                      feed: feed,
                      isComeFromNotification: false,
                      feedId: '',
                      showPostFrom: showPostFrom,
                    ),
                  );
                },
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                hoverColor: Colors.transparent,
                focusColor: Colors.transparent,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 14),
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                        color: desktop ? tokens.divider : c.hairline,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                              // Heart = like/unlike · count = open likers
                              PostLikeAction(
                                isLiked: feed.isLiked == true,
                                likesCount: feed.likesCount ?? 0,
                                isDark: isDarkMode,
                                homeDataModel: homeDataModel,
                                currentDoctorModel: currentDoctorModel,
                                postId: feed.id.toString(),
                                onToggleLike: () {
                                  if (isGroupPosts || isCommunitySearch) {
                                    onLikeAndUnlikeAdditional!();
                                  } else {
                                    cubit.addLikeOrUnlikeOnPost(
                                      feed.id.toString(),
                                      likeOrUnlike: feed.isLiked! ? 'unlike' : 'like',
                                    );
                                  }
                                },
                              ),
                              const SizedBox(width: 8),
                              PostCommentAction(
                                count: int.tryParse('${feed.commentsCount ?? 0}') ?? 0,
                                onTap: () {
                                  navigatorKey.currentState?.pushNamed(
                                    AppRoutes.showSingleFeed,
                                    arguments: AppRoutesArgs.showSingleFeedRouteArgs(
                                      homeDataModel: homeDataModel,
                                      currentDoctorModel: currentDoctorModel,
                                      feed: feed,
                                      isComeFromNotification: false,
                                      feedId: '',
                                      showPostFrom: showPostFrom,
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: 4),
                              ShareButton(feed: feed),
                              ],
                            ),
                          ),
                        ),
                      ),
                      PostSaveAction(
                        isSaved: feed.isSaved == true,
                        onTap: () {
                          if (isGroupPosts || isCommunitySearch) {
                            onSaveAndUnSaveAdditional?.call();
                          } else {
                            cubit.addSaveOrUnsaveOnPost(
                              feed.id.toString(),
                              saveOrUnsave:
                                  feed.isSaved == true ? 'unsave' : 'save',
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
