import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/all_groups_in_community/presentation/widgets/all_groups_tab.dart';
import 'package:egy_akin/features/all_groups_in_community/presentation/widgets/groups_invitation_screen.dart';
import 'package:egy_akin/features/all_groups_in_community/presentation/widgets/my_groups_tab.dart';

import '../../../../exports.dart';

class AllGroupsInCommunityScreen extends StatefulWidget {
  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;
  final int initialTab;
  const AllGroupsInCommunityScreen({
    super.key,
    required this.currentDoctorModel,
    required this.homeDataModel,
    this.initialTab = 0,
  });

  @override
  State<AllGroupsInCommunityScreen> createState() =>
      _AllGroupsInCommunityScreenState();
}

class _AllGroupsInCommunityScreenState extends State<AllGroupsInCommunityScreen>
    with TickerProviderStateMixin {
  MyGroupsInCommunityCubit? _myGroupsCubit;
  AllGroupsInCommunityCubit? _allGroupsCubit;
  late final AnimationController _intro;
  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 640),
    );
    _headerFade = CurvedAnimation(
      parent: _intro,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
    );
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _intro,
        curve: const Interval(0.0, 0.7, curve: Curves.easeOutCubic),
      ),
    );
    _intro.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _myGroupsCubit = context.read<MyGroupsInCommunityCubit>();
      _allGroupsCubit = context.read<AllGroupsInCommunityCubit>();
      if (!_myGroupsCubit!.isClosed) {
        _myGroupsCubit!.scrollControllerForMyGroups = ScrollController();
        _myGroupsCubit!.scrollControllerForMyGroups!
            .addListener(_onScrollForMyGroups);
      }
      if (!_allGroupsCubit!.isClosed) {
        _allGroupsCubit!.scrollControllerForAllGroups = ScrollController();
        _allGroupsCubit!.scrollControllerForAllGroups!
            .addListener(_onScrollForAllGroups);
      }
    });
  }

  @override
  void dispose() {
    _intro.dispose();
    if (_myGroupsCubit != null && !_myGroupsCubit!.isClosed) {
      _myGroupsCubit!.scrollControllerForMyGroups!.dispose();
    }
    if (_allGroupsCubit != null && !_allGroupsCubit!.isClosed) {
      _allGroupsCubit!.scrollControllerForAllGroups!.dispose();
    }
    super.dispose();
  }

  void _onScrollForMyGroups() {
    if (context.read<MyGroupsInCommunityCubit>().isLastPageForMyGroups) {
      return;
    } else {
      final maxScroll = context
          .read<MyGroupsInCommunityCubit>()
          .scrollControllerForMyGroups!
          .position
          .maxScrollExtent;
      final currentScroll = context
          .read<MyGroupsInCommunityCubit>()
          .scrollControllerForMyGroups!
          .position
          .pixels;
      const threshold = 200.0;
      if (context
                  .read<MyGroupsInCommunityCubit>()
                  .isLoadingMoreForScrollForMyGroups ==
              false &&
          maxScroll - currentScroll <= threshold) {
        context
            .read<MyGroupsInCommunityCubit>()
            .isLoadingMoreForScrollForMyGroups = true;

        context.read<MyGroupsInCommunityCubit>().loadMoreGroups();
      }
    }
  }

  void _onScrollForAllGroups() {
    if (context.read<AllGroupsInCommunityCubit>().isLastPageForAllGroups) {
      return;
    } else {
      final maxScroll = context
          .read<AllGroupsInCommunityCubit>()
          .scrollControllerForAllGroups!
          .position
          .maxScrollExtent;
      final currentScroll = context
          .read<AllGroupsInCommunityCubit>()
          .scrollControllerForAllGroups!
          .position
          .pixels;
      const threshold = 200.0;
      if (context
                  .read<AllGroupsInCommunityCubit>()
                  .isLoadingMoreForScrollForAllGroups ==
              false &&
          maxScroll - currentScroll <= threshold) {
        context
            .read<AllGroupsInCommunityCubit>()
            .isLoadingMoreForScrollForAllGroups = true;

        context.read<AllGroupsInCommunityCubit>().loadMoreGroups();
      }
    }
  }

  void _openCreateGroup() {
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

  List<Widget> _tabViews() => [
        MyGroupsTab(
          currentDoctorModel: widget.currentDoctorModel,
          homeDataModel: widget.homeDataModel,
        ),
        GroupsInvitationScreen(
          currentDoctorModel: widget.currentDoctorModel,
          homeDataModel: widget.homeDataModel,
        ),
        AllGroupsTab(
          currentDoctorModel: widget.currentDoctorModel,
          homeDataModel: widget.homeDataModel,
        ),
      ];

  /// Desktop: page header with Create group, underline tabs, and the tab
  /// bodies (group grids) in a 1100px column.
  Widget _buildDesktop(BuildContext context) {
    final t = context.tokens;
    final labels = [
      context.tr(AppStrings.myGroups),
      context.tr('Invitations'),
      context.tr(AppStrings.allGroups),
    ];
    return Scaffold(
      backgroundColor: t.page,
      body: DefaultTabController(
        length: 3,
        initialIndex: widget.initialTab.clamp(0, 2).toInt(),
        child: Builder(
          builder: (context) {
            final controller = DefaultTabController.of(context);
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(28, 28, 28, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppPageHeader(
                        title: context.tr(AppStrings.groups),
                        actions: [
                          AppButton(
                            key: const ValueKey('groups-create'),
                            label: context.tr(AppStrings.createGroup),
                            icon: Icons.add_rounded,
                            onPressed: _openCreateGroup,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      AnimatedBuilder(
                        animation: controller,
                        builder: (context, _) => AppUnderlineTabs(
                          labels: labels,
                          selectedIndex: controller.index,
                          onChanged: controller.animateTo,
                        ),
                      ),
                      Expanded(child: TabBarView(children: _tabViews())),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (context.isDesktopLayout) return _buildDesktop(context);
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final c = isDark ? NewLookColors.dark : NewLookColors.light;
        final type = context.nlType;

        return Scaffold(
            backgroundColor: c.background,
            body: DefaultTabController(
              length: 3,
              initialIndex: widget.initialTab.clamp(0, 2).toInt(),
              child: Column(
                children: [
                  FadeTransition(
                    opacity: _headerFade,
                    child: SlideTransition(
                      position: _headerSlide,
                      child: NLWineHeader(
                        title: context.tr(AppStrings.groups),
                        onBack: () => Navigator.maybePop(context),
                        actions: [
                          Hero(
                            tag: 'add_icon',
                            child: Material(
                              type: MaterialType.transparency,
                              child: NLWineButton(
                                icon: Icons.add_rounded,
                                tooltip: context.tr('Create group'),
                                onPressed: _openCreateGroup,
                              ),
                            ),
                          ),
                        ],
                        below: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: nlWineGlass(radius: 14),
                          child: TabBar(
                            indicator: BoxDecoration(
                              color: Colors.white.withValues(alpha: .16),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            indicatorSize: TabBarIndicatorSize.tab,
                            labelColor: c.panelText,
                            unselectedLabelColor: c.panelMuted,
                            labelPadding:
                                const EdgeInsets.symmetric(horizontal: 4),
                            labelStyle: type.label.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                            unselectedLabelStyle: type.label.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                            dividerColor: Colors.transparent,
                            splashBorderRadius: BorderRadius.circular(10),
                            tabs: [
                              Tab(height: 38, text: context.tr(AppStrings.myGroups)),
                              Tab(height: 38, text: context.tr('Invitations')),
                              Tab(height: 38, text: context.tr(AppStrings.allGroups)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: FadeInUp(
                      from: 12,
                      duration: const Duration(milliseconds: 480),
                      delay: const Duration(milliseconds: 90),
                      child: TabBarView(children: _tabViews()),
                    ),
                  ),
                ],
              ),
            ),
        );
      },
    );
  }
}
