import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/functions/count_line.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/community/presentation/widgets/post_removal_animator.dart';
import 'package:egy_akin/features/community_search/presentation/cubit/community_search_state.dart';
import 'package:egy_akin/features/community_search/presentation/widgets/people_results.dart';
import 'package:egy_akin/features/community_search/presentation/widgets/search_motion.dart';

import '../../../../../exports.dart';

/// Desktop (≥ 900px) community search: full-bleed page, large field, feed
/// results. Phone keeps [CommunitySearchScreen]'s compact layout.
class DesktopCommunitySearchView extends StatefulWidget {
  const DesktopCommunitySearchView({
    super.key,
    required this.cubit,
    required this.currentDoctorModel,
    required this.homeDataModel,
    required this.scrollController,
    this.initialValueInSearch,
  });

  final CommunitySearchCubit cubit;
  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;
  final ScrollController scrollController;
  final String? initialValueInSearch;

  @override
  State<DesktopCommunitySearchView> createState() =>
      _DesktopCommunitySearchViewState();
}

class _DesktopCommunitySearchViewState
    extends State<DesktopCommunitySearchView> {
  late final TextEditingController _controller;
  final FocusNode _focus = FocusNode(debugLabel: 'desktop-community-search');

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialValueInSearch ?? widget.cubit.searchValue ?? '',
    );
    _controller.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onQuery(String value) {
    final cubit = widget.cubit;
    if (value.isNotEmpty) {
      cubit.currentPage = 1;
      cubit.isSearchContentEmpty = false;
      cubit.searchValue = value;
      cubit.getResponseOfSearchInCommunity();
    } else {
      cubit.isSearchContentEmpty = true;
      cubit.searchValue = value;
      cubit.resetPostsList();
    }
    setState(() {});
  }

  void _clear() {
    _controller.clear();
    _onQuery('');
    _focus.requestFocus();
  }

  void _applySuggestion(String term) {
    _controller.text = term;
    _controller.selection =
        TextSelection.collapsed(offset: term.length);
    _onQuery(term);
  }

  void _openCreatePost() {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.createPostInCommunity,
      arguments: AppRoutesArgs.createPostInCommunityRouteArgs(
        currentDoctorModel: widget.currentDoctorModel,
        homeDataModel: widget.homeDataModel,
      ),
    );
  }

  void _back() {
    final nav = navigatorKey.currentState;
    if (nav != null && nav.canPop()) nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final cubit = widget.cubit;

    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) cubit.clearSearchResults();
      },
      child: Material(
        color: t.page,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(
              controller: _controller,
              focusNode: _focus,
              searching: cubit.searching,
              hasQuery: _controller.text.trim().isNotEmpty,
              onChanged: _onQuery,
              onClear: _clear,
              onBack: _back,
              onCreatePost: _openCreatePost,
            ),
            Expanded(
              child: BlocConsumer<CommunitySearchCubit, CommunitySearchState>(
                bloc: cubit,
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
                      loaded: (_, __, ___, ____, _____) =>
                          isIdle ? SearchView.idle : SearchView.results,
                    ),
                    child: state.maybeWhen(
                    orElse: () {
                      if (widget.initialValueInSearch != null &&
                          (_controller.text.isNotEmpty ||
                              (cubit.searchValue?.isNotEmpty ?? false))) {
                        return const SizedBox.shrink();
                      }
                      return _IdlePanel(onSuggestion: _applySuggestion);
                    },
                    loading: () => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpace.xxl),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: ContentWidth.feed,
                          ),
                          child: const ShimmerLoadingFeeds(numberOfShimmer: 4),
                        ),
                      ),
                    ),
                    loaded: (
                      snackBarMessage,
                      dialogMessage,
                      response,
                      isSeeMore,
                      changeCounter,
                    ) {
                      if (isIdle) {
                        return _IdlePanel(onSuggestion: _applySuggestion);
                      }

                      final posts = response.data?.data;
                      final people = PeopleResults(
                        key: const ValueKey('search-people'),
                        people: cubit.people,
                        homeDataModel: widget.homeDataModel,
                        currentDoctorModel: widget.currentDoctorModel,
                      );
                      if (posts == null || posts.isEmpty) {
                        return _NoResults(
                          people: people,
                          query: cubit.shownQuery,
                          onClear: _clear,
                        );
                      }

                      return _ResultsFeed(
                        people: people,
                        cubit: cubit,
                        posts: posts,
                        scrollController: widget.scrollController,
                        homeDataModel: widget.homeDataModel,
                        currentDoctorModel: widget.currentDoctorModel,
                        highlightWord: cubit.shownQuery,
                        isLoadingMore: isSeeMore,
                      );
                    },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Header ─────────────────────────────────────────────────────────────────

class _Header extends StatelessWidget {
  const _Header({
    required this.controller,
    required this.focusNode,
    required this.searching,
    required this.hasQuery,
    required this.onChanged,
    required this.onClear,
    required this.onBack,
    required this.onCreatePost,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueListenable<bool> searching;
  final bool hasQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final VoidCallback onBack;
  final VoidCallback onCreatePost;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final muted = AppText.secondary.copyWith(color: t.muted);
    return Material(
      color: t.surface,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.divider)),
        ),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1040),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 12, 28, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      AppLink(
                        label: context.tr(AppStrings.community),
                        onTap: onBack,
                        style: AppText.secondary,
                      ),
                      Text(' / ', style: muted),
                      Text(context.tr(AppStrings.search), style: muted),
                      const Spacer(),
                      AppButton(
                        label: context.tr(AppStrings.newPost),
                        icon: Icons.add_rounded,
                        onPressed: onCreatePost,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _SearchField(
                    controller: controller,
                    focusNode: focusNode,
                    searching: searching,
                    hasQuery: hasQuery,
                    onChanged: onChanged,
                    onClear: onClear,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.focusNode,
    required this.searching,
    required this.hasQuery,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueListenable<bool> searching;
  final bool hasQuery;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.control),
      borderSide: BorderSide(color: t.inputBorder),
    );
    return SizedBox(
      height: 44,
      child: TextField(
        key: const ValueKey('desktop-community-search-field'),
        controller: controller,
        focusNode: focusNode,
        autofocus: true,
        textInputAction: TextInputAction.search,
        onChanged: onChanged,
        onSubmitted: onChanged,
        style: AppText.body.copyWith(color: t.ink),
        decoration: InputDecoration(
          hintText: context.tr(AppStrings.tryTopicDoctorNameOrKeyword),
          hintStyle: AppText.body.copyWith(color: t.muted),
          filled: true,
          fillColor: t.page,
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          prefixIcon: Padding(
            padding: const EdgeInsetsDirectional.only(start: 12, end: 8),
            child: SearchStatusIcon(
              searching: searching,
              color: t.muted,
              activeColor: t.primary,
            ),
          ),
          prefixIconConstraints: const BoxConstraints(minWidth: 0),
          suffixIcon: hasQuery
              ? Padding(
                  padding: const EdgeInsetsDirectional.only(end: 4),
                  child: AppIconButton(
                    icon: Icons.close_rounded,
                    tooltip: context.tr(AppStrings.clear),
                    onPressed: onClear,
                  ),
                )
              : null,
          border: border,
          enabledBorder: border,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.control),
            borderSide: BorderSide(color: t.primary, width: 1.5),
          ),
        ),
      ),
    );
  }
}

// ─── Idle / empty ───────────────────────────────────────────────────────────

class _IdlePanel extends StatelessWidget {
  const _IdlePanel({required this.onSuggestion});

  final ValueChanged<String> onSuggestion;

  static const _suggestions = [
    'CKD',
    'dialysis',
    'transplant',
    'hypertension',
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 48, 28, 48),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: t.primary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.travel_explore_rounded,
                  size: 34,
                  color: t.primary,
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              Text(
                context.tr(AppStrings.startTypingToSearchForPosts),
                textAlign: TextAlign.center,
                style: AppText.cardTitle.copyWith(color: t.ink, fontSize: 20),
              ),
              const SizedBox(height: AppSpace.sm),
              Text(
                context.tr(AppStrings.searchPostsAcrossCommunity),
                textAlign: TextAlign.center,
                style: AppText.secondary.copyWith(color: t.muted, height: 1.45),
              ),
              const SizedBox(height: AppSpace.xl),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpace.sm,
                runSpacing: AppSpace.sm,
                children: _suggestions
                    .map(
                      (term) => _SuggestionChip(
                        label: term,
                        onTap: () => onSuggestion(term),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(999),
        side: BorderSide(color: t.inputBorder),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.tag_rounded, size: 14, color: t.muted),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppText.table.copyWith(
                  color: t.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({
    required this.people,
    required this.query,
    required this.onClear,
  });

  final Widget people;

  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpace.xxl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: ContentWidth.feed),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              people,
              const SizedBox(height: AppSpace.lg),
              Icon(Icons.search_off_rounded, size: 40, color: t.muted),
              const SizedBox(height: AppSpace.md),
              Text(
                '${context.tr(AppStrings.noPostsFoundFor)} “$query”',
                textAlign: TextAlign.center,
                style: AppText.cardTitle.copyWith(color: t.ink, fontSize: 18),
              ),
              const SizedBox(height: AppSpace.sm),
              Text(
                context.tr(AppStrings.tryDifferentSearchTerms),
                textAlign: TextAlign.center,
                style: AppText.secondary.copyWith(color: t.muted),
              ),
              const SizedBox(height: AppSpace.lg),
              AppButton.secondary(
                label: context.tr(AppStrings.clear),
                icon: Icons.close_rounded,
                onPressed: onClear,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Results ────────────────────────────────────────────────────────────────

class _ResultsFeed extends StatelessWidget {
  const _ResultsFeed({
    required this.people,
    required this.cubit,
    required this.posts,
    required this.scrollController,
    required this.homeDataModel,
    required this.currentDoctorModel,
    required this.highlightWord,
    required this.isLoadingMore,
  });

  final Widget people;
  final CommunitySearchCubit cubit;
  final List<PostCommunityModel> posts;
  final ScrollController scrollController;
  final HomeModelResponse homeDataModel;
  final DoctorModel currentDoctorModel;
  final String? highlightWord;
  final bool isLoadingMore;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      children: [
        Align(
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: ContentWidth.feed),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(0, 10, 0, 6),
              child: Row(
                children: [
                  Text(
                    postsCountLine(context, posts.length),
                    style: AppText.caption.copyWith(
                      color: t.muted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  if (highlightWord != null && highlightWord!.isNotEmpty)
                    AppStatusPill(
                      label: '“$highlightWord”',
                      tone: AppStatusTone.primary,
                    ),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            // New results start from the top.
            key: ValueKey('found-$highlightWord'),
            controller: scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 40),
            itemCount: posts.length + 1 + (isLoadingMore ? 1 : 0),
            itemBuilder: (context, row) {
              if (row == 0) {
                return Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints:
                        const BoxConstraints(maxWidth: ContentWidth.feed),
                    child: people,
                  ),
                );
              }
              final index = row - 1;
              if (index >= posts.length) {
                return const NLMoreLoading();
              }

              final feed = posts[index];
              final postId = feed.id.toString();
              return Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints:
                      const BoxConstraints(maxWidth: ContentWidth.feed),
                  child: PostRemovalAnimator(
                    key: ValueKey('desktop_search_feed_$postId'),
                    animateOut: cubit.removingPostIds.contains(postId),
                    onExitComplete: () => cubit.finishRemovingPost(postId),
                    child: PostCard(
                      feed: feed,
                      homeDataModel: homeDataModel,
                      isCommunitySearch: true,
                      showPostFrom: ShowPostFromEnum.searchTab.name,
                      currentDoctorModel: currentDoctorModel,
                      highlightWord: highlightWord,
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
                        cubit.deletePost(feed.id.toString());
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
