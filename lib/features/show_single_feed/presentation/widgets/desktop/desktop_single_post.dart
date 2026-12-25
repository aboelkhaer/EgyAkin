import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/presentation/widgets/desktop/desktop_post_menu_button.dart';
import 'package:egy_akin/features/community_moderation/presentation/community_moderation.dart';

/// The post page on desktop: the post card, and its comments beside it with
/// the comment box pinned at the bottom. Below [_twoColumnWidth] the
/// comments go under the post.
///
/// It only lays out the phone page's own pieces; [commentsScrollController]
/// is the cubit's, so loading more and jumping to a reply keep working.
class DesktopSinglePost extends StatelessWidget {
  const DesktopSinglePost({
    super.key,
    required this.feed,
    required this.homeDataModel,
    required this.currentDoctorModel,
    required this.commentsScrollController,
    required this.composerKey,
    required this.canManage,
    this.moderation,
    required this.onMenuSelected,
    required this.onOpenDoctor,
  });

  static const double _twoColumnWidth = 1100;
  static const double _commentsWidth = 400;

  final PostCommunityModel feed;
  final HomeModelResponse homeDataModel;
  final DoctorModel currentDoctorModel;
  final ScrollController commentsScrollController;
  final Key composerKey;
  final bool canManage;
  final ModerationTarget? moderation;
  final ValueChanged<String> onMenuSelected;
  final VoidCallback onOpenDoctor;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= _twoColumnWidth;
        return AppPageBody(
          title: context.tr(AppStrings.postTag),
          breadcrumbs: [
            AppBreadcrumb(
              context.tr(AppStrings.community),
              onTap: () => Navigator.of(context).maybePop(),
            ),
            AppBreadcrumb(context.tr(AppStrings.postTag)),
          ],
          actions: [
            if (canManage || moderation != null)
              DesktopPostMenuButton(
                onSelected: onMenuSelected,
                canManage: canManage,
                moderation: moderation,
              ),
          ],
          maxWidth: ContentWidth.wide,
          scrolls: false,
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.xl),
            child: wide ? _twoColumns(context) : _oneColumn(context),
          ),
        );
      },
    );
  }

  Widget _twoColumns(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: SingleChildScrollView(child: _postCard(context))),
        const SizedBox(width: AppSpace.xl),
        SizedBox(
          width: _commentsWidth,
          child: AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    controller: commentsScrollController,
                    child: _comments(),
                  ),
                ),
                _composer(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _oneColumn(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: commentsScrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _postBody(context),
                  Divider(height: 1, color: context.tokens.border),
                  _comments(),
                ],
              ),
            ),
          ),
          _composer(),
        ],
      ),
    );
  }

  Widget _postCard(BuildContext context) {
    return AppCard(padding: EdgeInsets.zero, child: _postBody(context));
  }

  Widget _postBody(BuildContext context) {
    final t = context.tokens;
    final doctor = feed.doctor;
    final time = feed.createdAt == null
        ? ''
        : TimeAgoService.instance.formatTimeAgoFromString(
            feed.createdAt.toString(),
            context,
          );
    final about = [
      doctor?.specialty,
      time,
    ].where((part) => part != null && part.trim().isNotEmpty).join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 4),
          child: InkWell(
            key: const ValueKey('single-post-author'),
            onTap: onOpenDoctor,
            borderRadius: BorderRadius.circular(AppRadius.control),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (doctor != null)
                  AppDoctorName(doctor: doctor, avatarSize: 44),
                if (about.isNotEmpty)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 54),
                    child: Text(
                      about,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption.copyWith(color: t.muted),
                    ),
                  ),
              ],
            ),
          ),
        ),
        FeedContentInCommunity(
          homeDataModel: homeDataModel,
          currentDoctorModel: currentDoctorModel,
          feed: feed,
        ),
      ],
    );
  }

  Widget _comments() {
    return CommentsInCommunity(
      homeDataModel: homeDataModel,
      currentDoctorModel: currentDoctorModel,
      feed: feed,
    );
  }

  Widget _composer() {
    return KeyedSubtree(
      key: composerKey,
      child: WriteCommentInCommunity(
        accountVerification: homeDataModel.verified ?? false,
        isSyndicateCardRequired:
            homeDataModel.isSyndicateCardRequired ?? 'Required',
        feed: feed,
        currentDoctorModel: currentDoctorModel,
      ),
    );
  }
}
