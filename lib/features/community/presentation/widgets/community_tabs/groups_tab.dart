import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/all_groups_in_community/presentation/cubit/my_groups_cubit/my_groups_in_community_state.dart';
import 'package:egy_akin/features/community/presentation/widgets/community_chrome_scope.dart';
import 'package:egy_akin/features/community/presentation/widgets/desktop/desktop_groups_panel.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';

import '../../../../../exports.dart';

class GroupsTab extends StatefulWidget {
  final HomeModelResponse homeDataModel;
  final DoctorModel currentDoctorModel;

  const GroupsTab({
    super.key,
    required this.homeDataModel,
    required this.currentDoctorModel,
  });

  @override
  State<GroupsTab> createState() => _GroupsTabState();
}

class _GroupsTabState extends State<GroupsTab>
    with AutomaticKeepAliveClientMixin {
  late MyGroupsInCommunityCubit _myGroupsCubit;
  int? _boundUserId;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _boundUserId = widget.currentDoctorModel.id;
    _bindAndLoad(force: false);
  }

  @override
  void didUpdateWidget(covariant GroupsTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    final newId = widget.currentDoctorModel.id;
    if (newId != _boundUserId) {
      _boundUserId = newId;
      _bindAndLoad(force: true);
    }
  }

  void _bindAndLoad({required bool force}) {
    _myGroupsCubit = resolveMyGroupsInCommunityCubit();
    final alreadyLoaded = _myGroupsCubit.state.maybeWhen(
      loaded: (_, __, ___, ____) => true,
      orElse: () => false,
    );
    if (force || (!alreadyLoaded && _myGroupsCubit.callMyGroups == 0)) {
      _myGroupsCubit.callMyGroups = 1;
      _myGroupsCubit.getMyGroups();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return BlocProvider<MyGroupsInCommunityCubit>.value(
      value: _myGroupsCubit,
      child: _GroupsTabView(
        key: ValueKey('groups_view_${widget.currentDoctorModel.id}'),
        homeDataModel: widget.homeDataModel,
        currentDoctorModel: widget.currentDoctorModel,
      ),
    );
  }
}

class _GroupsTabView extends StatefulWidget {
  final HomeModelResponse homeDataModel;
  final DoctorModel currentDoctorModel;

  const _GroupsTabView({
    super.key,
    required this.homeDataModel,
    required this.currentDoctorModel,
  });

  @override
  State<_GroupsTabView> createState() => _GroupsTabViewState();
}

class _GroupsTabViewState extends State<_GroupsTabView> {
  static const _accents = <Color>[
    Color(0xFF2E8F5A),
    Color(0xFFC96A12),
    Color(0xFFD2566A),
    Color(0xFF3B78E0),
    Color(0xFFD23A4E),
    Color(0xFFD2566A),
  ];

  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final groupsCubit = context.read<GroupsCubit>();
      // Fresh singleton after account switch always has callGroupsTabTimes == 0.
      if (groupsCubit.callGroupsTabTimes == 0) {
        groupsCubit.getGroupsTab();
        groupsCubit.callGroupsTabTimes++;
      }
    });
  }

  Future<void> _refresh() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);
    try {
      await Future.wait([
        context.read<GroupsCubit>().getGroupsTab(showLoading: false),
        context
            .read<MyGroupsInCommunityCubit>()
            .getMyGroups(showLoading: false),
      ]);
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  void _openAllGroups({int initialTab = 0}) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.allGroupsInCommunity,
      arguments: AppRoutesArgs.allGroupsInCommunityRouteArgs(
        currentDoctorModel: widget.currentDoctorModel,
        homeDataModel: widget.homeDataModel,
        initialTab: initialTab,
      ),
    );
  }

  void _createGroup() {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.createGroupInCommunity,
      arguments: AppRoutesArgs.createGroupInCommunityRouteArgs(
        currentDoctorModel: widget.currentDoctorModel,
        homeDataModel: widget.homeDataModel,
        isCreateNewGroup: true,
        groupModel: null,
      ),
    );
  }

  void _openGroup(GroupModel group) {
    if (group.id == null) return;
    navigatorKey.currentState?.pushNamed(
      AppRoutes.groupDetailsInCommunity,
      arguments: AppRoutesArgs.groupDetailsInCommunityRouteArgs(
        currentDoctorModel: widget.currentDoctorModel,
        homeDataModel: widget.homeDataModel,
        groupId: group.id.toString(),
      ),
    );
  }

  Color _accentFor(GroupModel group) {
    return _accents[(group.id ?? 0).abs() % _accents.length];
  }

  bool _canJoin(GroupModel group) {
    final status = group.userStatus;
    return status != GroupInviteStatus.invited.name &&
        status != GroupInviteStatus.joined.name &&
        status != GroupInviteStatus.accepted.name &&
        status != GroupInviteStatus.pending.name;
  }

  void _onJoin(GroupModel group) {
    if (group.id == null || !_canJoin(group)) return;
    context.read<GroupsCubit>().joinGroup(group.id.toString());
  }

  @override
  Widget build(BuildContext context) {
    final chromeInset = CommunityChromeScope.of(context);
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final primary = HomeDashboardColors.primary(isDark);

        void onGroupsListen(BuildContext context, GroupsState state) {
          state.maybeWhen(
            orElse: () {},
            loaded: (_, __, dialogMessage, ___, ____) {
              if (dialogMessage.isNotEmpty) {
                customSnackBar(
                  context: context,
                  message: dialogMessage,
                );
              }
            },
            error: (message) {
              customSnackBar(context: context, message: message);
            },
          );
        }

        if (context.isDesktopLayout) {
          return ColoredBox(
            color: context.tokens.page,
            child: BlocListener<GroupsCubit, GroupsState>(
              listener: onGroupsListen,
              child: DesktopGroupsPanel(
                chromeInset: chromeInset,
                isRefreshing: _isRefreshing,
                onRefresh: _refresh,
                onCreate: _createGroup,
                onSeeYourGroups: _openAllGroups,
                onSeeDiscover: () => _openAllGroups(initialTab: 2),
                onOpenGroup: _openGroup,
                canJoin: _canJoin,
                onJoin: _onJoin,
                accentFor: _accentFor,
                myGroupsBuilder: (context) {
                  return BlocBuilder<MyGroupsInCommunityCubit,
                      MyGroupsInCommunityState>(
                    builder: (context, state) {
                      return state.maybeWhen(
                        orElse: () => const Padding(
                          padding: EdgeInsets.symmetric(vertical: 28),
                          child: Center(
                            child: SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.4),
                            ),
                          ),
                        ),
                        error: (_) => DesktopYourGroupsEmpty(
                          onBrowse: () => _openAllGroups(initialTab: 2),
                        ),
                        loaded: (response, _, __, ___) {
                          final groups = response.data?.data ?? [];
                          if (groups.isEmpty) {
                            return DesktopYourGroupsEmpty(
                              onBrowse: () => _openAllGroups(initialTab: 2),
                            );
                          }
                          return DesktopYourGroupsGrid(
                            groups: groups,
                            onOpen: _openGroup,
                          );
                        },
                      );
                    },
                  );
                },
                discoverBuilder: (context) {
                  return BlocBuilder<GroupsCubit, GroupsState>(
                    builder: (context, state) {
                      return state.maybeWhen(
                        orElse: () => const Padding(
                          padding: EdgeInsets.symmetric(vertical: 28),
                          child: Center(
                            child: SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.4),
                            ),
                          ),
                        ),
                        error: (_) => AppEmptyState(
                          message: context.tr(AppStrings.noDataAvailable),
                        ),
                        loaded: (response, _, __, ___, ____) {
                          final groups = response.data?.latestGroups ?? [];
                          return DesktopDiscoverGroupsList(
                            groups: groups,
                            accentFor: _accentFor,
                            canJoin: _canJoin,
                            onOpen: _openGroup,
                            onJoin: _onJoin,
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          );
        }

        return ColoredBox(
          color: HomeDashboardColors.scaffold(isDark),
          child: RefreshIndicator(
            color: primary,
            edgeOffset: chromeInset,
            onRefresh: _refresh,
            child: BlocListener<GroupsCubit, GroupsState>(
              listener: onGroupsListen,
              child: CenteredScrollPadding(
                maxWidth: ContentWidth.feed,
                builder: (context, gutter) => ListView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: EdgeInsets.fromLTRB(
                      gutter, chromeInset + 8.h, gutter, 110.h),
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        child: TextButton.icon(
                          key: const ValueKey('groups-tab-create'),
                          onPressed: _createGroup,
                          style: TextButton.styleFrom(foregroundColor: primary),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: Text(context.tr(AppStrings.createGroup)),
                        ),
                      ),
                    ),
                    _SectionHeader(
                      title: context.tr(AppStrings.yourGroups),
                      isDark: isDark,
                      primary: primary,
                      onSeeAll: _openAllGroups,
                    ),
                    SizedBox(height: 12.h),
                    if (_isRefreshing)
                      _YourGroupsLoading(isDark: isDark)
                    else
                      BlocBuilder<MyGroupsInCommunityCubit,
                          MyGroupsInCommunityState>(
                        builder: (context, state) {
                          return state.maybeWhen(
                            orElse: () => _YourGroupsLoading(isDark: isDark),
                            error: (_) => _YourGroupsEmpty(isDark: isDark),
                            loaded: (response, _, __, ___) {
                              final groups = response.data?.data ?? [];
                              if (groups.isEmpty) {
                                return _YourGroupsEmpty(isDark: isDark);
                              }
                              return SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                physics: const BouncingScrollPhysics(),
                                padding: EdgeInsets.symmetric(horizontal: 16.w),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    for (var i = 0; i < groups.length; i++) ...[
                                      if (i > 0) SizedBox(width: 12.w),
                                      _YourGroupCard(
                                        key: ValueKey(
                                          'your-group-${groups[i].id}',
                                        ),
                                        group: groups[i],
                                        isDark: isDark,
                                        primary: primary,
                                        onTap: () => _openGroup(groups[i]),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      ),
                    SizedBox(height: 22.h),
                    _SectionHeader(
                      title: context.tr(AppStrings.discoverGroups),
                      isDark: isDark,
                      primary: primary,
                      onSeeAll: () => _openAllGroups(initialTab: 2),
                    ),
                    SizedBox(height: 12.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: _isRefreshing
                          ? _DiscoverLoading(isDark: isDark)
                          : BlocBuilder<GroupsCubit, GroupsState>(
                              builder: (context, state) {
                                return state.maybeWhen(
                                  orElse: () =>
                                      _DiscoverLoading(isDark: isDark),
                                  error: (_) => _DiscoverEmpty(isDark: isDark),
                                  loaded: (response, _, __, ___, ____) {
                                    final groups =
                                        response.data?.latestGroups ?? [];
                                    if (groups.isEmpty) {
                                      return _DiscoverEmpty(isDark: isDark);
                                    }
                                    return Column(
                                      children: [
                                        for (var i = 0;
                                            i < groups.length;
                                            i++) ...[
                                          if (i > 0) SizedBox(height: 10.h),
                                          _DiscoverGroupRow(
                                            key: ValueKey(
                                              'discover-group-${groups[i].id}',
                                            ),
                                            group: groups[i],
                                            isDark: isDark,
                                            primary: primary,
                                            accent: _accentFor(groups[i]),
                                            canJoin: _canJoin(groups[i]),
                                            onTap: () => _openGroup(groups[i]),
                                            onJoin: () => _onJoin(groups[i]),
                                          ),
                                        ],
                                      ],
                                    );
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final bool isDark;
  final Color primary;
  final VoidCallback onSeeAll;

  const _SectionHeader({
    required this.title,
    required this.isDark,
    required this.primary,
    required this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w700,
                color: HomeDashboardColors.title(isDark),
                letterSpacing: -0.1,
              ),
            ),
          ),
          GestureDetector(
            onTap: onSeeAll,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 2.w),
              child: Text(
                context.tr(AppStrings.seeAllLower),
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupAvatar extends StatelessWidget {
  final GroupModel group;
  final Color accent;
  final double size;
  final double radius;

  const _GroupAvatar({
    required this.group,
    required this.accent,
    required this.size,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = group.groupImage;
    final hasImage = imageUrl != null && imageUrl.trim().isNotEmpty;
    final cacheSize =
        (size * MediaQuery.devicePixelRatioOf(context)).round().clamp(48, 256);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent.withOpacity(0.14),
        borderRadius: BorderRadius.circular(radius),
      ),
      clipBehavior: Clip.antiAlias,
      child: hasImage
          ? CachedNetworkImage(
              imageUrl: imageUrl,
              width: size,
              height: size,
              fit: BoxFit.cover,
              fadeInDuration: Duration.zero,
              fadeOutDuration: Duration.zero,
              // Impeller: avoid mipmaps on tiny/odd remote group images.
              filterQuality: FilterQuality.low,
              memCacheWidth: cacheSize,
              memCacheHeight: cacheSize,
              placeholder: (_, __) => ColoredBox(
                color: accent.withOpacity(0.14),
              ),
              errorWidget: (_, __, ___) => Icon(
                Icons.groups_rounded,
                size: size * 0.42,
                color: accent,
              ),
            )
          : Icon(
              Icons.groups_rounded,
              size: size * 0.42,
              color: accent,
            ),
    );
  }
}

class _YourGroupCard extends StatelessWidget {
  final GroupModel group;
  final bool isDark;
  final Color primary;
  final VoidCallback onTap;

  const _YourGroupCard({
    super.key,
    required this.group,
    required this.isDark,
    required this.primary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? const Color(0xFF342E31) : Colors.white;
    final muted = HomeDashboardColors.subtitle(isDark);
    final titleStyle = TextStyle(
      fontSize: 12.sp,
      fontWeight: FontWeight.w700,
      color: HomeDashboardColors.title(isDark),
      height: 1.2,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Ink(
          width: 138.w,
          padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 12.h),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.06)
                  : const Color(0xFFE4DCCD),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _GroupAvatar(
                group: group,
                accent: primary,
                size: 40.r,
                radius: 12.r,
              ),
              SizedBox(height: 8.h),
              Text(
                group.name ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: titleStyle,
              ),
              SizedBox(height: 6.h),
              Row(
                children: [
                  Icon(
                    Icons.people_alt_outlined,
                    size: 11.sp,
                    color: muted,
                  ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Text(
                      context
                                .tr('{count} members')
                                .replaceAll('{count}', '${group.memberCount ?? 0}'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w500,
                        color: muted,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DiscoverGroupRow extends StatelessWidget {
  final GroupModel group;
  final bool isDark;
  final Color primary;
  final Color accent;
  final bool canJoin;
  final VoidCallback onTap;
  final VoidCallback onJoin;

  const _DiscoverGroupRow({
    super.key,
    required this.group,
    required this.isDark,
    required this.primary,
    required this.accent,
    required this.canJoin,
    required this.onTap,
    required this.onJoin,
  });

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? const Color(0xFF342E31) : Colors.white;
    final muted = HomeDashboardColors.subtitle(isDark);
    final statusLabel =
        translateGroupStatus(
      group.userStatus.toString(),
      context,
      private: group.privacy == GroupStatus.private.name,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Ink(
          padding: EdgeInsetsDirectional.fromSTEB(12.w, 12.h, 10.w, 12.h),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.06)
                  : const Color(0xFFE4DCCD),
            ),
          ),
          child: Row(
            children: [
              _GroupAvatar(
                group: group,
                accent: accent,
                size: 46.r,
                radius: 14.r,
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontWeight: FontWeight.w700,
                        color: HomeDashboardColors.title(isDark),
                        height: 1.15,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Row(
                      children: [
                        Icon(
                          Icons.people_alt_outlined,
                          size: 11.sp,
                          color: muted,
                        ),
                        SizedBox(width: 3.w),
                        Flexible(
                          child: Text(
                            [
                              '${group.memberCount ?? 0}',
                              if ((group.description ?? '').trim().isNotEmpty)
                                group.description!.trim(),
                            ].join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w500,
                              color: muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: canJoin ? onJoin : null,
                  borderRadius: BorderRadius.circular(20.r),
                  child: Ink(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
                    decoration: BoxDecoration(
                      color: canJoin
                          ? primary
                          : (isDark
                              ? Colors.white.withOpacity(0.08)
                              : const Color(0xFFEFE9DE)),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          canJoin
                              ? Icons.person_add_alt_1_rounded
                              : Icons.check_rounded,
                          size: 12.sp,
                          color: canJoin
                              ? Colors.white
                              : HomeDashboardColors.subtitle(isDark),
                        ),
                        SizedBox(width: 3.w),
                        Text(
                          statusLabel,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            color: canJoin
                                ? Colors.white
                                : HomeDashboardColors.subtitle(isDark),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _YourGroupsLoading extends StatelessWidget {
  final bool isDark;

  const _YourGroupsLoading({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final cardBg = isDark ? const Color(0xFF342E31) : Colors.white;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) SizedBox(width: 12.w),
            Container(
              width: 138.w,
              padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 12.h),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(18.r),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withOpacity(0.06)
                      : const Color(0xFFE4DCCD),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ShimmerBox(
                    isDark: isDark,
                    width: 40.r,
                    height: 40.r,
                    radius: 12.r,
                  ),
                  SizedBox(height: 8.h),
                  _ShimmerBox(
                    isDark: isDark,
                    width: 90.w,
                    height: 12.h,
                    radius: 6.r,
                  ),
                  SizedBox(height: 6.h),
                  _ShimmerBox(
                    isDark: isDark,
                    width: 70.w,
                    height: 10.h,
                    radius: 5.r,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DiscoverLoading extends StatelessWidget {
  final bool isDark;

  const _DiscoverLoading({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var i = 0; i < 4; i++) ...[
          if (i > 0) SizedBox(height: 10.h),
          _ShimmerBox(
            isDark: isDark,
            width: double.infinity,
            height: 70.h,
            radius: 18.r,
          ),
        ],
      ],
    );
  }
}

class _YourGroupsEmpty extends StatelessWidget {
  final bool isDark;

  const _YourGroupsEmpty({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF342E31) : Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isDark
                ? Colors.white.withOpacity(0.06)
                : const Color(0xFFE4DCCD),
          ),
        ),
        child: Text(
          context.tr(AppStrings.joinGroupToSeeHere),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: HomeDashboardColors.subtitle(isDark),
          ),
        ),
      ),
    );
  }
}

class _DiscoverEmpty extends StatelessWidget {
  final bool isDark;

  const _DiscoverEmpty({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 18.h),
      child: Text(
        context.tr(AppStrings.noGroupsToDiscoverYet),
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.w600,
          color: HomeDashboardColors.subtitle(isDark),
        ),
      ),
    );
  }
}

class _ShimmerBox extends StatefulWidget {
  final bool isDark;
  final double width;
  final double height;
  final double radius;

  const _ShimmerBox({
    required this.isDark,
    required this.width,
    required this.height,
    required this.radius,
  });

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _t;

  @override
  void initState() {
    super.initState();
    // Color lerp pulse — avoids Shimmer's ShaderMask, which Impeller rejects
    // for tiny textures (mip_count / size (4,4) validation on refresh).
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
    _t = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = widget.isDark ? AppColors.darkSurface : Colors.grey[300]!;
    final highlight = widget.isDark ? AppColors.darkBorder : Colors.grey[100]!;

    return AnimatedBuilder(
      animation: _t,
      builder: (context, _) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: Color.lerp(base, highlight, _t.value),
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        );
      },
    );
  }
}
