import 'package:egy_akin/app/shared/functions/signed_in_account.dart';
import 'package:egy_akin/app/shared/widgets/load_error_view.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/notification/presentation/widgets/desktop/desktop_notifications_view.dart';
import 'package:egy_akin/features/notification/presentation/widgets/notices_bar.dart';
import 'package:egy_akin/features/notification/presentation/widgets/notification_loading_shimmer.dart';

import '../../../../exports.dart';

class NotificationScreen extends StatefulWidget {
  final DoctorModel currentDoctorModel;
  final bool accountVerification;
  final String isSyndicateCardRequired;
  final String currentDoctorRole;
  final int currentDoctorPoints;
  final HomeModelResponse homeDataModel;
  final bool isEmbeddedInHomeTab;

  const NotificationScreen({
    super.key,
    required this.currentDoctorModel,
    required this.accountVerification,
    required this.isSyndicateCardRequired,
    required this.currentDoctorRole,
    required this.currentDoctorPoints,
    required this.homeDataModel,
    this.isEmbeddedInHomeTab = false,
  });

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen>
    with SingleTickerProviderStateMixin {
  late NotificationCubit _cubit;
  bool _showScrollTop = false;
  bool _animateRows = true;
  late final AnimationController _enterCtrl;
  late final Animation<double> _fadeIn;
  late final Animation<Offset> _slideIn;

  @override
  void initState() {
    super.initState();
    _cubit = NotificationCubit.get(context);
    _cubit.scrollController = ScrollController();
    _cubit.scrollController!.addListener(_onScroll);

    _enterCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    );
    _fadeIn = CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOutCubic);
    _slideIn = Tween<Offset>(
      begin: const Offset(0, 0.03),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOutCubic));
    _enterCtrl.forward();
  }

  @override
  void dispose() {
    _cubit.scrollController?.removeListener(_onScroll);
    _enterCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    final controller = _cubit.scrollController;
    if (controller == null || !controller.hasClients) return;

    final shouldShow = controller.offset > 180;
    if (shouldShow != _showScrollTop) {
      setState(() {
        _showScrollTop = shouldShow;
        // Rows that come back on screen do not move in a second time.
        _animateRows = false;
      });
    }

    if (_cubit.isLastPage || _cubit.moreFailed) return;

    final maxScroll = controller.position.maxScrollExtent;
    final currentScroll = controller.position.pixels;
    const threshold = 200.0;

    if (!_cubit.isLoadingMoreForScroll &&
        maxScroll - currentScroll <= threshold) {
      _cubit.loadMoreNotifications();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = NotificationCubit.get(context);

    if (context.isDesktopLayout) {
      return DesktopNotificationsView(
        currentDoctorModel: widget.currentDoctorModel,
        accountVerification: widget.accountVerification,
        isSyndicateCardRequired: widget.isSyndicateCardRequired,
        currentDoctorRole: widget.currentDoctorRole,
        currentDoctorPoints: widget.currentDoctorPoints,
        homeDataModel: widget.homeDataModel,
        scrollController: _cubit.scrollController,
        // Sidebar destination: no Back (pop would reveal the wrong Home tab).
        onBack: null,
      );
    }

    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final canvas = HomeDashboardColors.scaffold(isDark);
        final sheet = HomeDashboardColors.cardBg(isDark);
        final ink = HomeDashboardColors.title(isDark);
        final muted = HomeDashboardColors.subtitle(isDark);
        final accent = HomeDashboardColors.primary(isDark);
        final line = HomeDashboardColors.border(isDark).withOpacity(0.85);

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: isDark
              ? SystemUiOverlayStyle.light
                  .copyWith(statusBarColor: Colors.transparent)
              : SystemUiOverlayStyle.dark
                  .copyWith(statusBarColor: Colors.transparent),
          child: Scaffold(
            backgroundColor: canvas,
            body: Stack(
              children: [
                Positioned(
                  top: -90.h,
                  right: -50.w,
                  child: IgnorePointer(
                    child: Container(
                      width: 220.w,
                      height: 220.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            accent.withOpacity(isDark ? 0.28 : 0.16),
                            accent.withOpacity(0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Column(
                  children: [
                    FadeInDown(
                      duration: const Duration(milliseconds: 420),
                      from: 16,
                      child: MaxWidthBox(
                        maxWidth: ContentWidth.feed,
                        child: _NotificationHeader(
                          isDark: isDark,
                          canvas: canvas,
                          accent: accent,
                          ink: ink,
                          muted: muted,
                          showBack: !widget.isEmbeddedInHomeTab,
                          onBack: () => Navigator.of(context).maybePop(),
                          unreadBadge:
                              BlocBuilder<NotificationCubit, NotificationState>(
                            builder: (context, state) {
                              final unread = cubit.unreadCount;
                              return AnimatedSwitcher(
                                duration: const Duration(milliseconds: 280),
                                transitionBuilder: (child, animation) {
                                  return ScaleTransition(
                                    scale: animation,
                                    child: FadeTransition(
                                      opacity: animation,
                                      child: child,
                                    ),
                                  );
                                },
                                child: unread <= 0
                                    ? const SizedBox.shrink(
                                        key: ValueKey('none'))
                                    : Container(
                                        key: ValueKey('unread-$unread'),
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 9.w,
                                          vertical: 5.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: accent,
                                          borderRadius:
                                              BorderRadius.circular(999),
                                          boxShadow: [
                                            BoxShadow(
                                              color: accent.withOpacity(0.35),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Text(
                                          unread > 99
                                              ? context.tr(
                                                  AppStrings.unreadOverflow,
                                                )
                                              : '$unread ${context.tr(AppStrings.unread)}',
                                          style: TextStyle(
                                            fontSize: 10.sp,
                                            fontWeight: FontWeight.w800,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    MaxWidthBox(
                      maxWidth: ContentWidth.feed,
                      child: _FiltersBar(padding: 16.w),
                    ),
                    Expanded(
                      child: FadeTransition(
                        opacity: _fadeIn,
                        child: SlideTransition(
                          position: _slideIn,
                          child: RefreshIndicator(
                            onRefresh: () async {
                              animateToTopOfScreen(cubit.scrollController!);
                              await _cubit.getAllNotifications(
                                showLoading: false,
                              );
                              final error = _cubit.refreshError;
                              if (error == null || !context.mounted) return;
                              customSnackBar(
                                context: context,
                                message: context.tr(error),
                              );
                            },
                            color: accent,
                            child: CenteredScrollPadding(
                              maxWidth: ContentWidth.feed,
                              builder: (context, gutter) =>
                                  BlocConsumer<NotificationCubit,
                                      NotificationState>(
                                listener: syncUnreadNotices,
                                builder: (context, state) => CustomScrollView(
                                  controller: _cubit.scrollController,
                                  physics: const AlwaysScrollableScrollPhysics(
                                    parent: BouncingScrollPhysics(),
                                  ),
                                  slivers: [
                                    for (final sliver in _slivers(
                                      context,
                                      state,
                                      isDark: isDark,
                                      sheet: sheet,
                                      ink: ink,
                                      muted: muted,
                                      accent: accent,
                                      line: line,
                                    ))
                                      SliverPadding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 16.w + gutter,
                                        ),
                                        sliver: sliver,
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Positioned(
                  right: 16.w,
                  bottom: 20.h,
                  child: AnimatedScale(
                    scale: _showScrollTop ? 1 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: AnimatedOpacity(
                      opacity: _showScrollTop ? 1 : 0,
                      duration: const Duration(milliseconds: 180),
                      child: Material(
                        color: accent,
                        elevation: 4,
                        shadowColor: accent.withOpacity(0.35),
                        shape: const CircleBorder(),
                        child: Semantics(
                          button: true,
                          label: context.tr('Scroll to top'),
                          child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () {
                            animateToTopOfScreen(_cubit.scrollController!);
                          },
                          child: SizedBox(
                            width: 42.w,
                            height: 42.w,
                            child: Icon(
                              Icons.keyboard_arrow_up_rounded,
                              color: Colors.white,
                              size: 22.sp,
                            ),
                          ),
                        ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _slivers(
    BuildContext context,
    NotificationState state, {
    required bool isDark,
    required Color sheet,
    required Color ink,
    required Color muted,
    required Color accent,
    required Color line,
  }) {
    return state.maybeWhen(
      orElse: () => [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.only(top: 4.h, bottom: 52.h),
            child: NotificationLoadingShimmer(
              key: const ValueKey('loading'),
              isDark: isDark,
            ),
          ),
        ),
      ],
      error: (message) => [
        SliverFillRemaining(
          child: LoadErrorView(
            message: message,
            onRetry: _cubit.getAllNotifications,
          ),
        ),
      ],
      loaded: (data, isSeeMore) {
        final today = data.todayRecords ?? [];
        final recent = data.recentRecords?.data ?? [];

        if (today.isEmpty && recent.isEmpty) {
          return [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: 18.h, bottom: 52.h),
                child: FadeInUp(
                  from: 18,
                  duration: const Duration(milliseconds: 450),
                  child: _EmptyNotifications(
                    isDark: isDark,
                    ink: ink,
                    muted: muted,
                    accent: accent,
                    sheet: sheet,
                    line: line,
                  ),
                ),
              ),
            ),
          ];
        }

        List<Widget> group(String title, List<NotificationsModel> rows) => [
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.only(top: 4.h, bottom: 8.h),
                  child: _SectionHeader(
                    title: context.tr(title),
                    muted: muted,
                    line: line,
                  ),
                ),
              ),
              NotificationsView(
                notificationsModel: rows,
                currentDoctorModel: widget.currentDoctorModel,
                currentDoctorRole: widget.currentDoctorRole,
                currentDoctorPoints: widget.currentDoctorPoints,
                accountVerification: widget.accountVerification,
                isSyndicateCardRequired: widget.isSyndicateCardRequired,
                homeDataModel: widget.homeDataModel,
                isDarkMode: isDark,
                animateItems: _animateRows,
              ),
              SliverToBoxAdapter(child: SizedBox(height: 14.h)),
            ];

        return [
          if (today.isNotEmpty) ...group(AppStrings.todayUpper, today),
          if (recent.isNotEmpty) ...group(AppStrings.recentUpper, recent),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(bottom: 38.h),
              child: Center(
                child: isSeeMore
                    ? SizedBox(
                        width: 18.w,
                        height: 18.w,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: accent,
                        ),
                      )
                    : _cubit.moreFailed
                        ? TextButton.icon(
                            key: const ValueKey('notifications-more-failed'),
                            onPressed: _cubit.loadMoreNotifications,
                            icon: const Icon(Icons.refresh_rounded),
                            label: Text(
                              context.tr("Couldn't load. Try again."),
                            ),
                          )
                        : const SizedBox.shrink(),
              ),
            ),
          ),
        ];
      },
    );
  }
}

class _NotificationHeader extends StatelessWidget {
  final bool isDark;
  final Color canvas;
  final Color accent;
  final Color ink;
  final Color muted;
  final bool showBack;
  final VoidCallback onBack;
  final Widget unreadBadge;

  const _NotificationHeader({
    required this.isDark,
    required this.canvas,
    required this.accent,
    required this.ink,
    required this.muted,
    this.showBack = true,
    required this.onBack,
    required this.unreadBadge,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [
                  const Color(0xFF8E0E23),
                  const Color(0xFF342E31),
                  canvas,
                ]
              : [
                  accent.withOpacity(0.28),
                  accent.withOpacity(0.14),
                  canvas,
                ],
          stops: const [0.0, 0.55, 1.0],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(14.w, 4.h, 14.w, 10.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (showBack)
                    Material(
                      color: isDark ? const Color(0xFF3A3337) : Colors.white,
                      shape: const CircleBorder(),
                      child: Semantics(
                        button: true,
                        label: context.tr('Back'),
                        child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onBack,
                        child: Container(
                          width: 36.w,
                          height: 36.w,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isDark
                                  ? const Color(0xFF463E42)
                                  : const Color(0xFFEFE9DE),
                            ),
                          ),
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 16.sp,
                            color:
                                isDark ? Colors.white : const Color(0xFF16131A),
                          ),
                        ),
                      ),
                      ),
                    ),
                  if (showBack) SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.tr(AppStrings.inboxUpper),
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.3,
                            color: isDark ? AppColors.darkPrimaryText : accent,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          context.tr(AppStrings.notification),
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                            color: isDark ? Colors.white : ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                  unreadBadge,
                  NoticeSettingsButton(
                    color: isDark ? Colors.white : const Color(0xFF16131A),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              Text(
                context.tr(
                  signedInIsCommunityOnly()
                      ? AppStrings.stayOnTopOfCommunity
                      : AppStrings.stayOnTopOfActivity,
                ),
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white70 : const Color(0xFF5E5559),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The filters in one line that scrolls, then "Mark all as read".
class _FiltersBar extends StatelessWidget {
  const _FiltersBar({required this.padding});

  final double padding;

  @override
  Widget build(BuildContext context) {
    final pills = noticeFilterPills(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 44,
          child: ListView.separated(
            key: const ValueKey('notices-filters'),
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: padding, vertical: 5),
            itemCount: pills.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) => pills[i],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(padding, 6, padding, 0),
          child: const MarkAllReadButton(),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Color muted;
  final Color line;

  const _SectionHeader({
    required this.title,
    required this.muted,
    required this.line,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 10.sp,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
            color: muted,
          ),
        ),
        SizedBox(width: 8.w),
        Expanded(
          child: Container(height: 1, color: line),
        ),
      ],
    );
  }
}

class _EmptyNotifications extends StatelessWidget {
  final bool isDark;
  final Color ink;
  final Color muted;
  final Color accent;
  final Color sheet;
  final Color line;

  const _EmptyNotifications({
    required this.isDark,
    required this.ink,
    required this.muted,
    required this.accent,
    required this.sheet,
    required this.line,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 28.h),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 36.h),
      decoration: BoxDecoration(
        color: sheet,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: line),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      child: Column(
        children: [
          Container(
            width: 64.w,
            height: 64.w,
            decoration: BoxDecoration(
              color: accent.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              size: 30.sp,
              color: accent,
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            context.tr(noNoticesText(context)),
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w800,
              color: ink,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            context.tr(
              signedInIsCommunityOnly()
                  ? AppStrings.newCommunityActivityWillShowHere
                  : AppStrings.newActivityWillShowHere,
            ),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: muted,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
