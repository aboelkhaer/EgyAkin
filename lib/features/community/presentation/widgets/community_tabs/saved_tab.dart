import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';

import 'package:egy_akin/features/community/presentation/widgets/community_chrome_scope.dart';

import '../../../../../exports.dart';
import '../../../../saved_posts/presentation/cubit/saved_posts_state.dart';

/// The Community "Saved" tab, on the phone and on the desktop.
class SavedTab extends StatefulWidget {
  const SavedTab({
    super.key,
    required this.homeDataModel,
    required this.currentDoctorModel,
  });

  final HomeModelResponse homeDataModel;
  final DoctorModel currentDoctorModel;

  @override
  State<SavedTab> createState() => _SavedTabState();
}

class _SavedTabState extends State<SavedTab> {
  late final SavedPostsCubit _cubit = resolveSavedPostsCubit();
  late final String _doctorId = widget.currentDoctorModel.id.toString();

  @override
  void initState() {
    super.initState();
    _cubit.ensureSavedPostsLoaded(_doctorId);
  }

  void _openPost(PostCommunityModel post) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.showSingleFeed,
      arguments: AppRoutesArgs.showSingleFeedRouteArgs(
        homeDataModel: widget.homeDataModel,
        currentDoctorModel: widget.currentDoctorModel,
        feed: post,
        isComeFromNotification: false,
        feedId: post.id.toString(),
        showPostFrom: ShowPostFromEnum.savedPosts.name,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final top = CommunityChromeScope.of(context);
    final phone = !context.isDesktopLayout;
    return ColoredBox(
      color: t.page,
      child: BlocBuilder<SavedPostsCubit, SavedPostsState>(
        bloc: _cubit,
        builder: (context, state) {
          final posts = state.maybeWhen(
            loaded: (response, _, __, ___, ____, _____, ______) =>
                response.data?.data ?? const <PostCommunityModel>[],
            orElse: () => null,
          );
          final error = state.maybeWhen(
            error: (message) => message,
            orElse: () => null,
          );
          final loading = state.maybeWhen(
            loading: () => true,
            orElse: () => posts == null && error == null,
          );

          return RefreshIndicator(
            color: t.primary,
            edgeOffset: top,
            onRefresh: () => _cubit.getSavedPosts(_doctorId),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: phone
                  ? EdgeInsets.fromLTRB(14.w, top + 10, 14.w, 100)
                  : const EdgeInsets.fromLTRB(0, 4, 0, 32),
              children: [
                Text(
                  context.tr(AppStrings.savedPosts),
                  style: AppText.cardTitle.copyWith(color: t.ink, fontSize: 18),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr(AppStrings.bookmarkPostsToRevisit),
                  style: AppText.secondary.copyWith(color: t.muted),
                ),
                const SizedBox(height: AppSpace.lg),
                if (loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child: SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      ),
                    ),
                  )
                else if (error != null)
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 28,
                    ),
                    child: AppEmptyState(
                      message: error,
                      actionLabel: context.tr(AppStrings.tryAgain),
                      onAction: () => _cubit.getSavedPosts(_doctorId),
                    ),
                  )
                else if (posts == null || posts.isEmpty)
                  const _SavedEmpty()
                else
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (var i = 0; i < posts.length; i++) ...[
                          if (i > 0) Divider(height: 1, color: t.divider),
                          _SavedPostRow(
                            post: posts[i],
                            onTap: () => _openPost(posts[i]),
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SavedEmpty extends StatelessWidget {
  const _SavedEmpty();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        children: [
          Icon(Icons.bookmark_border_rounded, size: 28, color: t.muted),
          const SizedBox(height: 10),
          Text(
            context.tr(AppStrings.noSavedPostsYet),
            textAlign: TextAlign.center,
            style: AppText.secondary.copyWith(color: t.muted),
          ),
        ],
      ),
    );
  }
}

class _SavedPostRow extends StatefulWidget {
  const _SavedPostRow({required this.post, required this.onTap});

  final PostCommunityModel post;
  final VoidCallback onTap;

  @override
  State<_SavedPostRow> createState() => _SavedPostRowState();
}

class _SavedPostRowState extends State<_SavedPostRow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final post = widget.post;
    final author = [
      post.doctor?.firstName?.trim() ?? '',
      post.doctor?.lastName?.trim() ?? '',
    ].where((p) => p.isNotEmpty).join(' ');
    final text = (post.content ?? '').trim().replaceAll(RegExp(r'\s+'), ' ');

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Material(
        color: _hover ? t.rowHover : Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppInitialsAvatar(
                  name: author.isEmpty ? '?' : author,
                  size: 40,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (author.isNotEmpty)
                        Text(
                          author,
                          style: AppText.table.copyWith(
                            color: t.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      if (text.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          text,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.secondary.copyWith(color: t.inkSoft),
                        ),
                      ],
                      const SizedBox(height: 6),
                      DefaultTextStyle.merge(
                        style: AppText.caption.copyWith(color: t.muted),
                        child: Row(
                          children: [
                            Icon(
                              Icons.favorite_border_rounded,
                              size: 14,
                              color: t.muted,
                            ),
                            const SizedBox(width: 4),
                            Text('${post.likesCount ?? 0}'),
                            const SizedBox(width: AppSpace.md),
                            Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 14,
                              color: t.muted,
                            ),
                            const SizedBox(width: 4),
                            Text('${post.commentsCount ?? 0}'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
