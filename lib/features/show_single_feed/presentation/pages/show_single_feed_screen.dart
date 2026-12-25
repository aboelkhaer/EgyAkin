import 'dart:developer';
import 'dart:ui';

import 'package:egy_akin/app/shared/widgets/admin_only_badge.dart';
import 'package:egy_akin/app/shared/functions/feed_post_manage.dart';
import 'package:egy_akin/features/chat/data/services/chat_block_service.dart';
import 'package:egy_akin/features/community_moderation/presentation/community_moderation.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/show_single_feed/presentation/widgets/delete_feed_post_dialog.dart';
import 'package:egy_akin/features/show_single_feed/presentation/widgets/desktop/desktop_single_post.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';

import '../../../../exports.dart';

class ShowSingleFeedScreen extends StatefulWidget {
  final HomeModelResponse homeDataModel;
  final DoctorModel currentDoctorModel;
  final PostCommunityModel feed;
  final bool isComeFromNotification;
  final String? feedId;
  final String showPostFrom;

  const ShowSingleFeedScreen({
    super.key,
    required this.homeDataModel,
    required this.currentDoctorModel,
    required this.feed,
    this.isComeFromNotification = false,
    this.feedId,
    required this.showPostFrom,
  });

  @override
  State<ShowSingleFeedScreen> createState() => _ShowSingleFeedScreenState();
}

class _ShowSingleFeedScreenState extends State<ShowSingleFeedScreen> {
  late final ShowSingleFeedCubit _cubit;
  late final ScrollController _scrollController;

  PostCommunityModel? _currentFeed;
  StreamSubscription<int>? _blockedDoctors;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<ShowSingleFeedCubit>();
    _blockedDoctors = ChatBlockService.onBlocked.listen(_onDoctorBlocked);
    _currentFeed = widget.isComeFromNotification ? null : widget.feed;
    _cubit.showPostFrom = widget.showPostFrom;
    log(_cubit.showPostFrom);

    _scrollController = ScrollController()..addListener(_onScroll);
    _cubit.feedScrollController = _scrollController;

    if (widget.isComeFromNotification) {
      _loadFeedFromNotification();
    } else {
      if (_currentFeed != null) {
        _cubit.getCommentsInCommunity(
          _currentFeed!.id.toString(),
          _currentFeed!,
          widget.isComeFromNotification,
        );
      }
    }
  }

  Future<void> _loadFeedFromNotification() async {
    try {
      final newFeed =
          await _cubit.getPostByIdWhenComeFromNotification(widget.feedId!);
      if (!mounted) return;
      if (newFeed.id == null) return;
      setState(() => _currentFeed = newFeed);
      if (_currentFeed != null) {
        _cubit.getCommentsInCommunity(
          _currentFeed!.id.toString(),
          _currentFeed!,
          widget.isComeFromNotification,
        );
      }
    } catch (e) {
      debugPrint('Error loading feed from notification: $e');
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients ||
        _cubit.isLastPage ||
        _cubit.isLoadingMoreForScroll) {
      return;
    }

    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      final feed = _currentFeed;
      if (feed?.id != null) {
        _cubit.loadMoreComments(feed!.id.toString());
      }
    }
  }

  /// The post of a blocked doctor is no longer available: leave its page,
  /// also when it sits under the page the block came from.
  void _onDoctorBlocked(int doctorId) {
    if (!mounted) return;
    final author = (_currentFeed ?? widget.feed).doctor?.id;
    final route = ModalRoute.of(context);
    if (author != doctorId || route == null || route.isFirst) return;
    final navigator = Navigator.of(context);
    if (route.isCurrent) {
      navigator.pop();
    } else {
      navigator.removeRoute(route);
    }
  }

  ModerationTarget? _moderation(PostCommunityModel feed) =>
      ModerationTarget.ofPost(feed, widget.currentDoctorModel);

  @override
  void dispose() {
    _blockedDoctors?.cancel();
    if (identical(_cubit.feedScrollController, _scrollController)) {
      _cubit.feedScrollController = null;
    }
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _openDoctorProfile(PostCommunityModel feed) {
    final doctor = feed.doctor;
    if (doctor?.id == null) return;

    navigatorKey.currentState?.pushNamed(
      AppRoutes.doctorInfoView,
      arguments: AppRoutesArgs.doctorInfoViewRouteArgs(
        doctorId: doctor!.id.toString(),
        currentDoctorModel: widget.currentDoctorModel,
        currentDoctorPoints:
            int.tryParse(widget.homeDataModel.scoreValue ?? '') ?? 0,
        accountVerification: widget.homeDataModel.verified ?? false,
        initialIndex: 0,
        isSyndicateCardRequired:
            widget.homeDataModel.isSyndicateCardRequired?.toString() ?? '',
        currentDoctorRole: widget.homeDataModel.role?.toString() ?? '',
        homeDataModel: widget.homeDataModel,
        isNavigateToTheButtonOfInformationTab: false,
      ),
    );
  }

  bool _canManagePost(PostCommunityModel feed) {
    return canManageFeedPost(
      feed: feed,
      currentDoctor: widget.currentDoctorModel,
      homeData: widget.homeDataModel,
    );
  }

  void _onMenuSelected(String value, PostCommunityModel feed, bool isDark) {
    switch (value) {
      case kReportMenuValue:
      case kBlockMenuValue:
        onModerationSelected(context, value, _moderation(feed));
        break;
      case 'Edit':
        navigatorKey.currentState?.pushNamed(
          AppRoutes.createPostInCommunity,
          arguments: AppRoutesArgs.createPostInCommunityRouteArgs(
            currentDoctorModel: widget.currentDoctorModel,
            homeDataModel: widget.homeDataModel,
            feed: feed,
          ),
        );
        break;
      case 'Delete':
        _showDeleteDialog(feed);
        break;
    }
  }

  void _showDeleteDialog(PostCommunityModel feed) {
    showDeleteFeedPostDialog(
      context: context,
      post: feed,
      onConfirm: () {
        sl<CommunityCubit>().deletePost(
          feed.id.toString(),
          wasSaved: feed.isSaved,
          postContent: feed.content,
          animateInFeed: false,
        );
        navigatorKey.currentState?.pop();
      },
    );
  }

  List<PopupMenuEntry<String>> _buildMenuItems(PostCommunityModel feed) {
    final items = <PopupMenuEntry<String>>[];
    if (!_canManagePost(feed)) {
      return moderationMenuItems(context, _moderation(feed));
    }

    final showAdminBadge = showAdminOnlyBadgeOnFeedPost(
      feed: feed,
      currentDoctor: widget.currentDoctorModel,
      homeData: widget.homeDataModel,
    );

    items.add(
      PopupMenuItem(
        value: 'Edit',
        child: AdminOnlyBadge(
          showBadge: showAdminBadge,
          style: BadgeStyle.premium,
          fontSize: 8.sp,
          badgePadding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
          showIcon: false,
          glowEffect: true,
          pulseAnimation: true,
          badgeText: 'A',
          top: -5,
          right: -5,
          child: Row(
            children: [
              Icon(Icons.edit_outlined,
                  size: 18.sp, color: AppColors.description),
              SizedBox(width: 8.w),
              Text(context.tr(AppStrings.edit)),
            ],
          ),
        ),
      ),
    );
    items.add(
      PopupMenuItem(
        value: 'Delete',
        child: AdminOnlyBadge(
          showBadge: showAdminBadge,
          style: BadgeStyle.premium,
          fontSize: 8.sp,
          badgePadding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
          showIcon: false,
          glowEffect: true,
          pulseAnimation: true,
          badgeText: 'A',
          top: -5,
          right: -5,
          child: Row(
            children: [
              Icon(Icons.delete_outline,
                  size: 18.sp, color: AppColors.description),
              SizedBox(width: 8.w),
              Text(context.tr(AppStrings.delete)),
            ],
          ),
        ),
      ),
    );
    items.addAll(moderationMenuItems(context, _moderation(feed)));
    return items;
  }

  Widget _desktopPost(PostCommunityModel feed) {
    return DesktopSinglePost(
      feed: feed,
      homeDataModel: widget.homeDataModel,
      currentDoctorModel: widget.currentDoctorModel,
      commentsScrollController: _scrollController,
      composerKey: _cubit.composerKey,
      canManage: _canManagePost(feed),
      moderation: _moderation(feed),
      onMenuSelected: (value) => _onMenuSelected(value, feed, false),
      onOpenDoctor: () => _openDoctorProfile(feed),
    );
  }

  Widget _buildDesktop() {
    if (!widget.isComeFromNotification) return _desktopPost(widget.feed);
    return BlocBuilder<ShowSingleFeedCubit, ShowSingleFeedState>(
      bloc: _cubit,
      builder: (context, state) {
        final resolvedFeed = _currentFeed;
        if (resolvedFeed != null) return _desktopPost(resolvedFeed);
        return ColoredBox(
          color: context.tokens.page,
          child: state.maybeWhen(
            orElse: () => const Center(child: CircularProgressIndicator()),
            error: (_) => Center(
              child: AppEmptyState(
                message: context.tr(AppStrings.thisContentIsNoLongerAvailable),
                actionLabel: context.tr(AppStrings.back),
                onAction: () => Navigator.of(context).maybePop(),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (context.isDesktopLayout) return _buildDesktop();
    final feedToUse = _currentFeed ?? widget.feed;

    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final primary = HomeDashboardColors.primary(isDark);
        final scaffold = HomeDashboardColors.scaffold(isDark);

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value:
              isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
          child: Scaffold(
            backgroundColor: scaffold,
            resizeToAvoidBottomInset: false,
            body: Stack(
              children: [
                Positioned(
                  top: -50.h,
                  right: -40.w,
                  child: IgnorePointer(
                    child: ImageFiltered(
                      imageFilter: ImageFilter.blur(sigmaX: 36, sigmaY: 36),
                      child: Container(
                        width: 160.r,
                        height: 160.r,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: primary.withValues(alpha: isDark ? 0.16 : 0.1),
                        ),
                      ),
                    ),
                  ),
                ),
                if (widget.isComeFromNotification)
                  BlocBuilder<ShowSingleFeedCubit, ShowSingleFeedState>(
                    bloc: _cubit,
                    builder: (context, state) {
                      // Once the post is resolved, keep the feed UI mounted so
                      // comment loading doesn't flash a full-screen spinner.
                      final resolvedFeed = _currentFeed;
                      if (resolvedFeed != null) {
                        return _FeedScaffold(
                          isDark: isDark,
                          primary: primary,
                          scrollController: _scrollController,
                          feed: resolvedFeed,
                          homeDataModel: widget.homeDataModel,
                          currentDoctorModel: widget.currentDoctorModel,
                          menuItems: _buildMenuItems(resolvedFeed),
                          onBack: () => navigatorKey.currentState?.pop(),
                          onOpenDoctor: () => _openDoctorProfile(resolvedFeed),
                          onMenuSelected: (value) =>
                              _onMenuSelected(value, resolvedFeed, isDark),
                        );
                      }

                      return state.maybeWhen(
                        orElse: () => const Center(
                          child: CircularProgressIndicator(),
                        ),
                        error: (_) => _UnavailableBody(
                          isDark: isDark,
                          onBack: () => Navigator.pop(context),
                        ),
                      );
                    },
                  )
                else
                  _FeedScaffold(
                    isDark: isDark,
                    primary: primary,
                    scrollController: _scrollController,
                    feed: feedToUse,
                    homeDataModel: widget.homeDataModel,
                    currentDoctorModel: widget.currentDoctorModel,
                    menuItems: _buildMenuItems(feedToUse),
                    onBack: () => navigatorKey.currentState?.pop(),
                    onOpenDoctor: () => _openDoctorProfile(feedToUse),
                    onMenuSelected: (value) =>
                        _onMenuSelected(value, feedToUse, isDark),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _UnavailableBody extends StatelessWidget {
  final bool isDark;
  final VoidCallback onBack;

  const _UnavailableBody({required this.isDark, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Column(
      children: [
        SizedBox(height: top + 8.h),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: IconButton(tooltip: MaterialLocalizations.of(context).backButtonTooltip, 
            onPressed: onBack,
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 18.sp,
              color: HomeDashboardColors.title(isDark),
            ),
          ),
        ),
        Expanded(
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 32.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64.r,
                    height: 64.r,
                    decoration: BoxDecoration(
                      color: HomeDashboardColors.surfaceBg(isDark),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.hide_source_rounded,
                      size: 28.sp,
                      color: HomeDashboardColors.subtitle(isDark),
                    ),
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    context.tr(AppStrings.thisContentIsNoLongerAvailable),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: HomeDashboardColors.subtitle(isDark),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FeedScaffold extends StatefulWidget {
  final bool isDark;
  final Color primary;
  final ScrollController scrollController;
  final PostCommunityModel feed;
  final HomeModelResponse homeDataModel;
  final DoctorModel currentDoctorModel;
  final List<PopupMenuEntry<String>> menuItems;
  final VoidCallback onBack;
  final VoidCallback onOpenDoctor;
  final ValueChanged<String> onMenuSelected;

  const _FeedScaffold({
    required this.isDark,
    required this.primary,
    required this.scrollController,
    required this.feed,
    required this.homeDataModel,
    required this.currentDoctorModel,
    required this.menuItems,
    required this.onBack,
    required this.onOpenDoctor,
    required this.onMenuSelected,
  });

  @override
  State<_FeedScaffold> createState() => _FeedScaffoldState();
}

class _FeedScaffoldState extends State<_FeedScaffold>
    with SingleTickerProviderStateMixin {
  late final AnimationController _intro;
  late final Animation<double> _headerFade;
  late final Animation<Offset> _headerSlide;
  late final Animation<double> _cardFade;
  late final Animation<Offset> _cardSlide;
  late final Animation<double> _cardScale;
  late final Animation<double> _commentsFade;
  late final Animation<Offset> _commentsSlide;
  late final Animation<double> _composerFade;
  late final Animation<Offset> _composerSlide;

  @override
  void initState() {
    super.initState();
    _intro = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 560),
    );

    CurvedAnimation interval(double begin, double end) {
      return CurvedAnimation(
        parent: _intro,
        curve: Interval(begin, end, curve: Curves.easeOutCubic),
      );
    }

    final header = interval(0.0, 0.45);
    _headerFade = header;
    _headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.08),
      end: Offset.zero,
    ).animate(header);

    final card = interval(0.12, 0.62);
    _cardFade = card;
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(card);
    _cardScale = Tween<double>(begin: 0.97, end: 1).animate(card);

    final comments = interval(0.28, 0.78);
    _commentsFade = comments;
    _commentsSlide = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(comments);

    final composer = interval(0.4, 1.0);
    _composerFade = composer;
    _composerSlide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(composer);

    // Play alongside the Cupertino push — soft stagger, no layout thrash.
    _intro.forward();
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final safeBottom = MediaQuery.viewPaddingOf(context).bottom;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final bottomInset = keyboard > safeBottom ? keyboard : safeBottom;
    final cubit = context.watch<ShowSingleFeedCubit>();
    final replyBannerExtra = cubit.commentToReply != null ? 48.h : 0.0;
    final composerReserve = 120.h + replyBannerExtra;

    return ListenableBuilder(
      listenable: cubit.commentFocusNode,
      builder: (context, _) {
        final commentFocused = cubit.commentFocusNode.hasFocus;
        // Keep composer height in the scroll reserve while the keyboard is
        // closing after the comment field loses focus (avoids a layout jump).
        final otherFieldOwnsKeyboard = keyboard > safeBottom &&
            !commentFocused &&
            (FocusManager.instance.primaryFocus?.hasFocus ?? false);
        final scrollBottom = otherFieldOwnsKeyboard
            ? bottomInset + 12
            : composerReserve + bottomInset;

        return Stack(
          fit: StackFit.expand,
          children: [
            Column(
              children: [
                FadeTransition(
                  opacity: _headerFade,
                  child: SlideTransition(
                    position: _headerSlide,
                    child: _FeedHeader(
                      isDark: widget.isDark,
                      primary: widget.primary,
                      topInset: top,
                      feed: widget.feed,
                      menuItems: widget.menuItems,
                      onBack: widget.onBack,
                      onOpenDoctor: widget.onOpenDoctor,
                      onMenuSelected: widget.onMenuSelected,
                    ),
                  ),
                ),
                Expanded(
                  // onTap (not pointer-down) so Reply/Like still win the gesture.
                  child: GestureDetector(
                    onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                    behavior: HitTestBehavior.opaque,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      controller: widget.scrollController,
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: EdgeInsets.only(
                        top: cubit.replyAnchorTopPadding,
                        // One inset only — do not add padding.bottom + keyboard
                        // (padding.bottom collapses to 0 mid keyboard dismiss).
                        bottom: scrollBottom,
                      ),
                      child: Column(
                        children: [
                          SizedBox(height: 8.h),
                          FadeTransition(
                            opacity: _cardFade,
                            child: SlideTransition(
                              position: _cardSlide,
                              child: ScaleTransition(
                                scale: _cardScale,
                                alignment: Alignment.topCenter,
                                child: Padding(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 12.w),
                                  child: Container(
                                    width: double.infinity,
                                    decoration: HomeDashboardDecor.card(
                                      widget.isDark,
                                    ).copyWith(
                                      borderRadius: BorderRadius.circular(18.r),
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: FeedContentInCommunity(
                                      homeDataModel: widget.homeDataModel,
                                      currentDoctorModel:
                                          widget.currentDoctorModel,
                                      feed: widget.feed,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 12.h),
                          FadeTransition(
                            opacity: _commentsFade,
                            child: SlideTransition(
                              position: _commentsSlide,
                              child: CommentsInCommunity(
                                homeDataModel: widget.homeDataModel,
                                currentDoctorModel: widget.currentDoctorModel,
                                feed: widget.feed,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: FadeTransition(
                opacity: _composerFade,
                child: SlideTransition(
                  position: _composerSlide,
                  child: KeyedSubtree(
                    key: cubit.composerKey,
                    child: WriteCommentInCommunity(
                      accountVerification:
                          widget.homeDataModel.verified ?? false,
                      isSyndicateCardRequired:
                          widget.homeDataModel.isSyndicateCardRequired ??
                              'Required',
                      feed: widget.feed,
                      currentDoctorModel: widget.currentDoctorModel,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FeedHeader extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final double topInset;
  final PostCommunityModel feed;
  final List<PopupMenuEntry<String>> menuItems;
  final VoidCallback onBack;
  final VoidCallback onOpenDoctor;
  final ValueChanged<String> onMenuSelected;

  const _FeedHeader({
    required this.isDark,
    required this.primary,
    required this.topInset,
    required this.feed,
    required this.menuItems,
    required this.onBack,
    required this.onOpenDoctor,
    required this.onMenuSelected,
  });

  @override
  Widget build(BuildContext context) {
    final doctor = feed.doctor;
    final name = doctorDisplayName(doctor, fallback: context.tr('Unknown User'));
    final time = feed.createdAt == null
        ? ''
        : TimeAgoService.instance.formatTimeAgoFromString(
            feed.createdAt.toString(),
            context,
          );
    final verified = doctorIsVerified(doctor);

    return Container(
      width: double.infinity,
      padding: EdgeInsetsDirectional.fromSTEB(4.w, topInset + 4.h, 8.w, 12.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [
                  HomeDashboardColors.headerDark,
                  HomeDashboardColors.scaffold(isDark)
                ]
              : [
                  HomeDashboardColors.headerLight,
                  HomeDashboardColors.scaffold(isDark)
                ],
        ),
      ),
      child: Row(
        children: [
          IconButton(tooltip: MaterialLocalizations.of(context).backButtonTooltip, 
            onPressed: onBack,
            icon: Icon(
              Icons.arrow_back_ios_new_rounded,
              size: 18.sp,
              color: HomeDashboardColors.title(isDark),
            ),
          ),
          GestureDetector(
            onTap: onOpenDoctor,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: primary.withValues(alpha: isDark ? 0.2 : 0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: DoctorCircleAvatar(
                doctor: doctor,
                primary: primary,
                size: 42.r,
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: GestureDetector(
              onTap: onOpenDoctor,
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5.sp,
                            fontWeight: FontWeight.w800,
                            color: HomeDashboardColors.title(isDark),
                          ),
                        ),
                      ),
                      if (verified) ...[
                        SizedBox(width: 4.w),
                        const VerificationIcon(isPatientCard: false),
                      ],
                    ],
                  ),
                  if (time.isNotEmpty)
                    Text(
                      time,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w500,
                        color: HomeDashboardColors.subtitle(isDark),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (menuItems.isNotEmpty)
            PopupMenuButton<String>(
              icon: Icon(
                Icons.more_horiz_rounded,
                color: HomeDashboardColors.title(isDark),
              ),
              color: HomeDashboardColors.cardBg(isDark),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
              onSelected: onMenuSelected,
              itemBuilder: (_) => menuItems,
            ),
        ],
      ),
    );
  }
}
