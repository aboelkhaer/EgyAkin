import 'package:egy_akin/features/community/presentation/widgets/share_button.dart';
import 'package:egy_akin/features/community/presentation/widgets/post_actions.dart';
import 'package:egy_akin/features/community/presentation/widgets/post_like_action.dart';
import 'package:egy_akin/features/community/presentation/voice/voice_note_player.dart';
import 'package:egy_akin/features/show_single_feed/presentation/widgets/images_in_single_post.dart';
import 'package:egy_akin/features/v4_cases/presentation/widgets/case_post_extras.dart';
import '../../../../exports.dart';

class FeedContentInCommunity extends StatelessWidget {
  final HomeModelResponse homeDataModel;
  final DoctorModel currentDoctorModel;
  final PostCommunityModel feed;
  final String? highlightWord;
  const FeedContentInCommunity({
    super.key,
    required this.homeDataModel,
    required this.currentDoctorModel,
    required this.feed,
    this.highlightWord,
  });

  @override
  Widget build(BuildContext context) {
    ShowSingleFeedCubit cubit = ShowSingleFeedCubit.get(context);
    bool isArabic =
        RegExp(r'[\u0600-\u06FF]').hasMatch(feed.content.toString());
    return Column(
      crossAxisAlignment:
          isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        feed.content == null || feed.content == ''
            ? const SizedBox.shrink()
            : Column(
                children: [
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.only(
                        left: 20, right: 20, bottom: 20, top: 10),
                    // child: RichText(
                    //   textAlign: feed.content == null
                    //       ? TextAlign.start // Default alignment when no content
                    //       : isArabic // Check for RTL characters
                    //           ? TextAlign.right // Align right for RTL languages
                    //           : TextAlign.left, // Align left for LTR languages
                    //   text: buildHashtagText(
                    //     '${feed.content}',
                    //     currentDoctorModel,
                    //     homeDataModel,
                    //     highlightWord,
                    //   ),
                    //   textDirection: feed.content == null
                    //       ? null
                    //       : isArabic
                    //           ? ui.TextDirection.rtl
                    //           : ui.TextDirection.ltr,
                    // ),
                    child: HashtagText(
                      content: feed.content.toString(),
                      mentions: feed.mentions,
                      trimLines: null,
                      currentDoctorModel: currentDoctorModel,
                      homeDataModel: homeDataModel,
                      disableTrimLines: true,
                    ),
                  ),
                ],
              ),
        if (feed.voiceNote case final voice?)
          Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              feed.content == null || feed.content == '' ? 12 : 0,
              16,
              12,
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
          whole: true,
        ),
        //! Poll
        if (!CasePostExtras.replacesPoll(feed))
          ViewPollWidget(
            feed: feed,
            currentDoctorModel: currentDoctorModel,
            homeDataModel: homeDataModel,
            whole: true,
          ),
        feed.mediaPath == null || feed.mediaPath!.isEmpty
            ? const SizedBox.shrink()
            : ImagesInSinglePost(
                mediaPaths: feed.mediaPath!,
                heroTag: feed.id.toString(),
              ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: postActionColors(context).hairline)),
          ),
          child: BlocBuilder<ThemeBloc, ThemeState>(
            builder: (context, themeState) {
              final isDarkMode =
                  themeState is ThemeLoaded && themeState.isDarkMode;

              return BlocBuilder<ShowSingleFeedCubit, ShowSingleFeedState>(
                builder: (context, state) {
                  final feedResponse = state.maybeWhen(
                    loaded: (
                      _,
                      __,
                      updatedFeed,
                      ___,
                      ____,
                      _____,
                      ______,
                      _______,
                      ________,
                      _________,
                      __________,
                      ___________,
                    ) =>
                        updatedFeed,
                    orElse: () => feed,
                  );
                  final commentsCount = state.maybeWhen(
                    loaded: (
                      _,
                      __,
                      updatedFeed,
                      ___,
                      ____,
                      _____,
                      ______,
                      _______,
                      ________,
                      _________,
                      __________,
                      ___________,
                    ) =>
                        updatedFeed.commentsCount,
                    orElse: () => feed.commentsCount,
                  );

                  return Row(
                    children: [
                      // Heart = like/unlike · count = open likers
                      PostLikeAction(
                        isLiked: feedResponse.isLiked == true,
                        likesCount: feedResponse.likesCount ?? 0,
                        isDark: isDarkMode,
                        homeDataModel: homeDataModel,
                        currentDoctorModel: currentDoctorModel,
                        postId: feedResponse.id.toString(),
                        onToggleLike: () => cubit.addOrRemoveLike(),
                      ),
                      SizedBox(width: 4.w),
                      PostCommentAction(
                        count: int.tryParse('${commentsCount ?? 0}') ?? 0,
                        onTap: cubit.commentFocusNode.requestFocus,
                      ),
                      SizedBox(width: 6.w),
                      ShareButton(feed: feedResponse),
                      const Spacer(),
                      PostSaveAction(
                        isSaved: feedResponse.isSaved == true,
                        onTap: () => cubit.addOrRemoveSave(),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
