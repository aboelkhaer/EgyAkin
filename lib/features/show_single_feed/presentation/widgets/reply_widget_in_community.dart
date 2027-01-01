import 'package:egy_akin/features/show_single_feed/presentation/widgets/edit_comment_sheet.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/app/shared/functions/feed_post_manage.dart';
import 'package:egy_akin/features/community_moderation/presentation/community_moderation.dart';
import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/app/shared/functions/chat_text_direction.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/community/presentation/voice/voice_note_player.dart';
import 'package:egy_akin/features/show_single_feed/presentation/widgets/comment_media.dart';
import 'package:egy_akin/features/show_single_feed/presentation/widgets/delete_feed_comment_dialog.dart';

import '../../../../exports.dart';

class ReplyWidgetInCommunity extends StatelessWidget {
  final CommentModelInCommunity replyModel;
  final HomeModelResponse homeDataModel;
  final DoctorModel currentDoctorModel;
  final CommentModelInCommunity commentModel;
  final int replyIndex;
  final PostCommunityModel updatedFeed;

  const ReplyWidgetInCommunity({
    super.key,
    required this.replyModel,
    required this.homeDataModel,
    required this.currentDoctorModel,
    required this.commentModel,
    required this.replyIndex,
    required this.updatedFeed,
  });

  int? get _authorDoctorId =>
      replyModel.doctor?.id ?? replyModel.doctorId;

  int? get _myDoctorId {
    if (currentDoctorModel.id != null) return currentDoctorModel.id;
    try {
      return resolveHomeCubit().currentDoctorModel.id;
    } catch (_) {
      return null;
    }
  }

  bool _isOwnAuthor() {
    final myId = _myDoctorId;
    final authorId = _authorDoctorId;
    return myId != null && authorId != null && myId == authorId;
  }

  void _openDoctorProfile() {
    final doctorId = _authorDoctorId;
    if (doctorId == null) return;

    navigatorKey.currentState?.pushNamed(
      AppRoutes.doctorInfoView,
      arguments: AppRoutesArgs.doctorInfoViewRouteArgs(
        doctorId: doctorId.toString(),
        currentDoctorModel: currentDoctorModel,
        isSyndicateCardRequired:
            homeDataModel.isSyndicateCardRequired?.toString() ?? '',
        accountVerification: homeDataModel.verified ?? false,
        currentDoctorRole: homeDataModel.role?.toString() ?? '',
        currentDoctorPoints:
            int.tryParse(homeDataModel.scoreValue ?? '') ?? 0,
        homeDataModel: homeDataModel,
        initialIndex: 0,
        isNavigateToTheButtonOfInformationTab: false,
      ),
    );
  }

  /// The answer goes under the same comment and names this reply's doctor.
  Future<void> _answer(BuildContext context, ShowSingleFeedCubit cubit) async {
    if (!await PermissionHelper.hasPermission(
      AppPermissions.replyFeedComment,
    )) {
      if (context.mounted) {
        customSnackBar(
          context: context,
          message: context.tr(AppStrings.youDontHavePermissionToReplyOnFeeds),
        );
      }
      return;
    }
    if (cubit.isClosed) return;
    await cubit.beginReplyTo(
      commentModel,
      answering: replyModel,
      myId: currentDoctorModel.id,
    );
  }

  bool _canDelete() {
    return homeDataModel.role == AppStrings.roleAdmin ||
        _isOwnAuthor() ||
        hostsFeedDiscussion(
          feed: updatedFeed,
          currentDoctor: currentDoctorModel,
        );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = ShowSingleFeedCubit.get(context);
    cubit.listKeyForReplies.putIfAbsent(
      commentModel.id!,
      () => GlobalKey<AnimatedListState>(),
    );

    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final primary = HomeDashboardColors.primary(isDark);

        return BlocBuilder<ShowSingleFeedCubit, ShowSingleFeedState>(
          builder: (context, state) {
            return state.maybeWhen(
              orElse: () => const SizedBox.shrink(),
              loaded: (
                commentsResponse,
                changeCounter,
                feed,
                isSendCommentLoading,
                isSendCommentLoaded,
                message,
                highlightedCommentId,
                isDeleteCommentLoading,
                isDeleteCommentLoaded,
                isSendReplyLoading,
                isSendReplyLoaded,
                isSeeMore,
              ) {
                final isHighlighted =
                    replyModel.id.toString() == highlightedCommentId;
                final isOwn = _isOwnAuthor();
                final moderation = ModerationTarget.ofComment(
                  replyModel,
                  currentDoctorModel,
                );
                final displayDoctor = resolveDoctorForAvatar(
                      replyModel.doctor ??
                          (isOwn ? currentDoctorModel : null),
                    ) ??
                    replyModel.doctor ??
                    (isOwn ? currentDoctorModel : null);
                final name = doctorDisplayName(
                  displayDoctor,
                  fallback: isOwn
                      ? doctorDisplayName(currentDoctorModel)
                      : '',
                );
                final isVerified = doctorIsVerified(displayDoctor);
                final replyText = replyModel.comment ?? '';
                final deleting = isDeleteCommentLoading &&
                    replyModel.id.toString() == cubit.deleteCommentId;

                return AnimatedContainer(
                  key: cubit.listKeyForReplies[replyModel.id],
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: isHighlighted
                        ? primary.withOpacity(isDark ? 0.16 : 0.1)
                        : (isDark
                            ? Colors.white.withOpacity(0.03)
                            : Colors.black.withOpacity(0.02)),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: isHighlighted
                          ? primary.withOpacity(0.3)
                          : HomeDashboardColors.border(isDark)
                              .withOpacity(0.45),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: _openDoctorProfile,
                            child: DoctorCircleAvatar(
                              doctor: displayDoctor ?? replyModel.doctor,
                              primary: primary,
                              size: 28.r,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: Row(
                              children: [
                                Flexible(
                                  child: GestureDetector(
                                    onTap: _openDoctorProfile,
                                    child: Text(
                                      name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5.sp,
                                        fontWeight: FontWeight.w800,
                                        height: 1.1,
                                        color: isOwn
                                            ? HomeDashboardColors.success
                                            : HomeDashboardColors.title(
                                                isDark),
                                      ),
                                    ),
                                  ),
                                ),
                                if (isVerified)
                                  Padding(
                                    padding: EdgeInsetsDirectional.only(
                                      start: 3.w,
                                    ),
                                    child: const VerificationIcon(
                                      duration: 300,
                                      isSmaller: true,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          if (_canDelete() || moderation != null)
                            deleting
                                ? Padding(
                                    padding: EdgeInsetsDirectional.only(
                                      start: 4.w,
                                    ),
                                    child: SizedBox(
                                      width: 12,
                                      height: 12,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 1.4,
                                        color: primary,
                                      ),
                                    ),
                                  )
                                : PopupMenuButton<String>(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 30,
                                      minHeight: 30,
                                    ),
                                    iconSize: 16.sp,
                                    icon: Icon(
                                      Icons.more_horiz_rounded,
                                      color: HomeDashboardColors.subtitle(
                                          isDark),
                                    ),
                                    tooltip: context.tr('More'),
                                    onSelected: (value) async {
                                      if (value == 'Edit') {
                                        final saved =
                                            await showEditCommentSheet(
                                          context,
                                          replyModel,
                                          takesFiles:
                                              !(updatedFeed.casePost?.isCase ??
                                                  false),
                                        );
                                        if (saved != null && !cubit.isClosed) {
                                          cubit.showEdited(saved);
                                        }
                                        return;
                                      }
                                      if (value != 'Delete') {
                                        onModerationSelected(
                                          context,
                                          value,
                                          moderation,
                                        );
                                        return;
                                      }
                                      showDeleteFeedCommentDialog(
                                        context: context,
                                        isReply: true,
                                        onConfirm: () {
                                          cubit.deleteReplyOnComment(
                                            replyModel.id.toString(),
                                            commentModel,
                                            replyIndex,
                                            feed,
                                            commentsResponse,
                                            homeDataModel,
                                            currentDoctorModel,
                                          );
                                        },
                                      );
                                    },
                                    itemBuilder: (context) => [
                                      if (_isOwnAuthor())
                                        PopupMenuItem(
                                          value: 'Edit',
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.edit_outlined,
                                                size: 18.sp,
                                                color: HomeDashboardColors.title(isDark),
                                              ),
                                              SizedBox(width: 8.w),
                                              Text(context.tr(AppStrings.edit)),
                                            ],
                                          ),
                                        ),
                                      if (_canDelete())
                                        PopupMenuItem(
                                          value: 'Delete',
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.delete_outline_rounded,
                                                size: 18.sp,
                                                color:
                                                    HomeDashboardColors.danger,
                                              ),
                                              SizedBox(width: 8.w),
                                              Text(
                                                context.tr(AppStrings.delete),
                                                style: TextStyle(
                                                  color: HomeDashboardColors
                                                      .danger,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ...moderationMenuItems(
                                        context,
                                        moderation,
                                      ),
                                    ],
                                  ),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: 28.r + 8.w,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (replyModel.voiceNote case final voice?)
                              Container(
                                key: ValueKey(
                                  'reply-bubble-${replyModel.id}',
                                ),
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 10.h,
                                ),
                                decoration: BoxDecoration(
                                  color: HomeDashboardColors.surfaceBg(
                                      isDark),
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (replyText.isNotEmpty)
                                      Align(
                                        alignment:
                                            ChatTextDirection.resolve(
                                                      replyText,
                                                    ) ==
                                                    TextDirection.rtl
                                                ? Alignment.centerRight
                                                : Alignment.centerLeft,
                                        child: _replyWords(
                                          context,
                                          replyText,
                                          isDark,
                                        ),
                                      ),
                                    if (replyText.isNotEmpty)
                                      SizedBox(height: 8.h),
                                    VoiceNotePlayer(
                                      key: ValueKey(
                                        'comment-voice-${voice.id}',
                                      ),
                                      note: voice,
                                      framed: false,
                                    ),
                                  ],
                                ),
                              )
                            else if (replyText.isNotEmpty)
                            Container(
                              width: double.infinity,
                              alignment:
                                  ChatTextDirection.resolve(replyText) ==
                                          TextDirection.rtl
                                      ? Alignment.centerRight
                                      : Alignment.centerLeft,
                              child: _replyWords(
                                context,
                                replyText,
                                isDark,
                              ),
                            ),
                            CommentMedia(
                              pictures: replyModel.images,
                              voice: null,
                            ),
                            SizedBox(height: 6.h),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    cubit.addLikeOrUnlikeOnReplyInCommunity(
                                      commentId: replyModel.id.toString(),
                                    );
                                  },
                                  child: AnimatedContainer(
                                    duration:
                                        const Duration(milliseconds: 180),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8.w,
                                      vertical: 4.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: replyModel.isLiked == true
                                          ? const Color(0xFFD23A4E)
                                              .withOpacity(
                                              isDark ? 0.18 : 0.1,
                                            )
                                          : HomeDashboardColors.surfaceBg(
                                              isDark),
                                      borderRadius:
                                          BorderRadius.circular(16.r),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          replyModel.isLiked == true
                                              ? Icons.favorite_rounded
                                              : Icons
                                                  .favorite_border_rounded,
                                          size: 13.sp,
                                          color: replyModel.isLiked == true
                                              ? const Color(0xFFD23A4E)
                                              : HomeDashboardColors.subtitle(
                                                  isDark),
                                        ),
                                        SizedBox(width: 4.w),
                                        Text(
                                          '${replyModel.likesCount ?? 0}',
                                          style: TextStyle(
                                            fontSize: 10.5.sp,
                                            fontWeight: FontWeight.w700,
                                            color: replyModel.isLiked == true
                                                ? context.tokens.danger
                                                : HomeDashboardColors
                                                    .subtitle(isDark),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                SizedBox(width: 6.w),
                                TextButton.icon(
                                  key: ValueKey('answer-${replyModel.id}'),
                                  onPressed: () => _answer(context, cubit),
                                  style: TextButton.styleFrom(
                                    foregroundColor:
                                        HomeDashboardColors.subtitle(isDark),
                                    visualDensity: VisualDensity.compact,
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 8.w),
                                  ),
                                  icon: Icon(Icons.reply_rounded, size: 14.sp),
                                  label: Text(
                                    context.tr(AppStrings.reply),
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  [
                                    TimeAgoService.instance
                                        .formatTimeAgoFromString(
                                      replyModel.createdAt.toString(),
                                      context,
                                    ),
                                    if (replyModel.editedAt != null)
                                      context.tr('Edited'),
                                  ].join(' · '),
                                  style: TextStyle(
                                    fontSize: 9.5.sp,
                                    fontWeight: FontWeight.w500,
                                    color: HomeDashboardColors.subtitle(
                                        isDark),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _replyWords(BuildContext context, String replyText, bool isDark) =>
      HashtagText(
        content: replyText,
        mentions: replyModel.mentions,
        currentDoctorModel: currentDoctorModel,
        homeDataModel: homeDataModel,
        disableTrimLines: true,
        showLinkPreviews: false,
        style: TextStyle(
          fontSize: 12.5.sp,
          fontWeight: FontWeight.w500,
          height: 1.4,
          fontFamily: 'IBMPlexSansArabic',
          color: HomeDashboardColors.title(isDark),
        ),
        hashtagStyle: TextStyle(
          fontSize: 12.5.sp,
          fontWeight: FontWeight.w700,
          height: 1.4,
          fontFamily: 'IBMPlexSansArabic',
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkAccent
              : AppColors.accent,
        ),
      );
}
