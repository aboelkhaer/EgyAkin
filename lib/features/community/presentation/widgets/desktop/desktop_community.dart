import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/app/shared/functions/count_line.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/all_groups_in_community/presentation/cubit/my_groups_cubit/my_groups_in_community_state.dart';
import 'package:egy_akin/features/community/presentation/cubit/trending_cubit/trending_state.dart';

/// "Community" title with the search field that opens community search.
class DesktopCommunityHeader extends StatelessWidget {
  const DesktopCommunityHeader({super.key, required this.onSearch});

  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(
      children: [
        Expanded(
          child: Text(
            context.tr(AppStrings.community),
            style: AppText.pageTitle.copyWith(color: t.ink),
          ),
        ),
        const SizedBox(width: AppSpace.lg),
        SizedBox(
          width: 340,
          child: Material(
            color: t.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.control),
              side: BorderSide(color: t.inputBorder),
            ),
            child: InkWell(
              onTap: onSearch,
              borderRadius: BorderRadius.circular(AppRadius.control),
              child: SizedBox(
                height: AppSize.control,
                child: Row(
                  children: [
                    const SizedBox(width: 12),
                    Icon(Icons.search_rounded, size: 18, color: t.muted),
                    const SizedBox(width: AppSpace.sm),
                    Expanded(
                      child: Text(
                        context.tr(AppStrings.searchPostsPeopleHashtags),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.table.copyWith(color: t.muted),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Desktop frame of the community page: header, underline tabs, the tab
/// content and, when there is room, the right column.
class DesktopCommunityLayout extends StatelessWidget {
  const DesktopCommunityLayout({
    super.key,
    required this.tabIndex,
    required this.onTab,
    required this.onSearch,
    required this.body,
    required this.side,
    this.onBack,
  });

  /// 0 Feed, 1 Trending, 2 Groups, 3 Saved.
  final int tabIndex;
  final ValueChanged<int> onTab;
  final VoidCallback onSearch;
  final Widget body;
  final Widget side;

  /// Shown as a breadcrumb back link when the page was pushed on its own.
  final VoidCallback? onBack;

  static const double feedWidth = ContentWidth.feed;
  static const double sideWidth = 300;

  /// Room at the end of the feed list for its scrollbar.
  static const double scrollbarGutter = 16;
  static const double _withSide = feedWidth + AppSpace.xl + sideWidth;

  /// Narrowest content area that still fits the feed and the right column.
  static const double sideBreakpoint = _withSide + 2 * AppSpace.xxl;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ColoredBox(
      color: t.page,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final showSide = constraints.maxWidth >= sideBreakpoint;
          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: (showSide ? _withSide : feedWidth) + 2 * AppSpace.xxl,
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpace.xxl,
                  AppSpace.xl,
                  AppSpace.xxl,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (onBack != null && !PageTrail.isShown(context)) ...[
                      AppLink(
                        label: context.tr(AppStrings.back),
                        icon: Icons.arrow_back_rounded,
                        onTap: onBack,
                      ),
                      const SizedBox(height: AppSpace.sm),
                    ],
                    DesktopCommunityHeader(onSearch: onSearch),
                    const SizedBox(height: AppSpace.lg),
                    AppUnderlineTabs(
                      labels: [
                        context.tr(AppStrings.feeds),
                        context.tr(AppStrings.trending),
                        context.tr(AppStrings.groups),
                        context.tr(AppStrings.saved),
                      ],
                      selectedIndex: tabIndex,
                      onChanged: onTab,
                    ),
                    const SizedBox(height: AppSpace.lg),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: body),
                          if (showSide) ...[
                            const SizedBox(width: AppSpace.xl),
                            SizedBox(width: sideWidth, child: side),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// New-post card at the top of the feed; opens the create-post page.
class DesktopCommunityComposer extends StatelessWidget {
  const DesktopCommunityComposer({
    super.key,
    required this.doctor,
    required this.onTap,
  });

  final DoctorModel doctor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final avatarDoctor = resolveDoctorForAvatar(doctor) ?? doctor;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: AppCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Row(
          children: [
            DoctorCircleAvatar(
              doctor: avatarDoctor,
              primary: t.primary,
              size: 40,
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Container(
                height: AppSize.control,
                alignment: AlignmentDirectional.centerStart,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: t.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppRadius.control),
                  border: Border.all(color: t.border),
                ),
                child: Text(
                  context.tr(AppStrings.shareUpdateWithCommunity),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.table.copyWith(color: t.muted),
                ),
              ),
            ),
            const SizedBox(width: AppSpace.md),
            AppButton(
              label: context.tr(AppStrings.post),
              icon: Icons.edit_outlined,
              onPressed: onTap,
            ),
          ],
        ),
      ),
    );
  }
}

/// Right column: trending hashtags, your groups and saved posts. Loads the
/// trends and your groups the same way their tabs do, once.
class DesktopCommunitySideColumn extends StatefulWidget {
  const DesktopCommunitySideColumn({
    super.key,
    required this.myGroups,
    required this.savedCount,
    required this.onOpenTrend,
    required this.onOpenGroup,
    required this.onBrowseGroups,
    required this.onOpenSaved,
    this.showTrending = true,
  });

  final MyGroupsInCommunityCubit myGroups;
  final String? savedCount;
  final ValueChanged<String> onOpenTrend;
  final ValueChanged<GroupModel> onOpenGroup;
  final VoidCallback onBrowseGroups;
  final VoidCallback onOpenSaved;

  /// Off beside the Trending page, which shows the same list whole.
  final bool showTrending;

  @override
  State<DesktopCommunitySideColumn> createState() =>
      _DesktopCommunitySideColumnState();
}

class _DesktopCommunitySideColumnState
    extends State<DesktopCommunitySideColumn> {
  static const int _shown = 5;

  @override
  void initState() {
    super.initState();
    final trending = context.read<TrendingCubit>();
    if (trending.callTrendsTabTimes == 0) {
      trending.callTrendsTabTimes = 1;
      trending.getTrendingPostsInCommunity();
    }
    final myGroups = widget.myGroups;
    final loaded = myGroups.state.maybeWhen(
      loaded: (_, __, ___, ____) => true,
      orElse: () => false,
    );
    if (!loaded && myGroups.callMyGroups == 0) {
      myGroups.callMyGroups = 1;
      myGroups.getMyGroups();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final muted = AppText.secondary.copyWith(color: t.muted);
    const loading = Padding(
      padding: EdgeInsets.all(AppSpace.lg),
      child: Center(
        child: SizedBox.square(
          dimension: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        if (widget.showTrending) ...[
        AppSectionCard(
          title: context.tr(AppStrings.trending),
          child: BlocBuilder<TrendingCubit, TrendingState>(
            builder: (context, state) => state.maybeWhen(
              orElse: () => loading,
              error: (_) => Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                child: Text(
                  context.tr('This could not be loaded.'),
                  style: muted,
                ),
              ),
              loaded: (_, __, response, ___) {
                final trends = (response.data ?? const <TrendModel>[])
                    .where((trend) => (trend.tag ?? '').trim().isNotEmpty)
                    .take(_shown)
                    .toList();
                if (trends.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                    child: Text(
                      context.tr('No hashtags yet'),
                      style: muted,
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final trend in trends)
                      _SideRow(
                        title: _hashtag(trend.tag),
                        trailing: '${trend.usageCount ?? 0}',
                        titleColor: t.primaryText,
                        onTap: () => widget.onOpenTrend(_hashtag(trend.tag)),
                      ),
                    const SizedBox(height: AppSpace.sm),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        ],
        AppSectionCard(
          title: context.tr(AppStrings.yourGroups),
          actionLabel: context.tr(AppStrings.browse),
          onAction: widget.onBrowseGroups,
          child:
              BlocBuilder<MyGroupsInCommunityCubit, MyGroupsInCommunityState>(
                bloc: widget.myGroups,
                builder: (context, state) => state.maybeWhen(
                  orElse: () => loading,
                  error: (_) => Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                    child: Text(
                      context.tr('This could not be loaded.'),
                      style: muted,
                    ),
                  ),
                  loaded: (response, _, __, ___) {
                    final groups = (response.data?.data ?? const <GroupModel>[])
                        .take(_shown)
                        .toList();
                    if (groups.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                        child: Text(
                          context.tr('No groups yet'),
                          style: muted,
                        ),
                      );
                    }
                    return Column(
                      children: [
                        for (final group in groups)
                          _SideRow(
                            title: group.name ?? '',
                            subtitle: group.memberCount == null
                                ? null
                                : membersCountLine(context, group.memberCount),
                            onTap: () => widget.onOpenGroup(group),
                          ),
                        const SizedBox(height: AppSpace.sm),
                      ],
                    );
                  },
                ),
              ),
        ),
        const SizedBox(height: AppSpace.lg),
        AppCard(
          onTap: widget.onOpenSaved,
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: t.primarySoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.bookmark_rounded,
                  size: 20,
                  color: t.primaryText,
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(AppStrings.savedPosts),
                      style: AppText.cardTitle.copyWith(
                        fontSize: 15,
                        color: t.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      ((widget.savedCount ?? '').isNotEmpty &&
                              widget.savedCount != 'null')
                          ? '${widget.savedCount} ${context.tr(AppStrings.saved)}'
                          : context.tr(AppStrings.bookmarkPostsToRevisit),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                  ],
                ),
              ),
              AppLink(
                label: context.tr(AppStrings.open),
                icon: Icons.arrow_forward_rounded,
                onTap: widget.onOpenSaved,
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _hashtag(String? raw) {
    final tag = (raw ?? '').trim();
    return tag.startsWith('#') ? tag : '#$tag';
  }
}

class _SideRow extends StatelessWidget {
  const _SideRow({
    required this.title,
    required this.onTap,
    this.subtitle,
    this.trailing,
    this.titleColor,
  });

  final String title;
  final String? subtitle;
  final String? trailing;
  final Color? titleColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NLOwnText(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.table.copyWith(
                      color: titleColor ?? t.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: AppText.caption.copyWith(color: t.muted),
                    ),
                ],
              ),
            ),
            if (trailing != null)
              Text(
                trailing!,
                style: AppText.secondary.copyWith(color: t.muted),
              ),
          ],
        ),
      ),
    );
  }
}
