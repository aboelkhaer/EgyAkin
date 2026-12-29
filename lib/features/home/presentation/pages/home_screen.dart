import 'package:egy_akin/features/chat/data/services/chat_drafts.dart';
import 'package:egy_akin/features/chat/data/services/chat_outbox.dart';
import 'package:egy_akin/features/v4_home/home_v4_navigation.dart';
import 'package:egy_akin/features/v4_centers/data/centers_api.dart';
import 'package:egy_akin/features/v4_centers/presentation/center_invite_question.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'dart:ui' show ImageFilter;

import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/shared/functions/blocked_dialog.dart';
import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/app/shared/functions/update_dialog.dart';
import 'package:egy_akin/features/home/presentation/web_start_page_opener.dart';
import 'package:egy_akin/app/services/app_screen_tracker.dart';
import 'package:egy_akin/app/services/pending_sign_outs.dart';
import 'package:egy_akin/app/services/push_token_sync.dart';
import 'package:egy_akin/app/services/deep_link_handler.dart';
import 'package:egy_akin/features/chat/data/services/chat_push_navigation.dart';
import 'package:egy_akin/features/chat/data/services/chat_realtime_service.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/home/presentation/widgets/patients/home_patients_tab.dart';
import 'package:egy_akin/features/home/presentation/widgets/patients/patients_collapsing_header.dart';
import 'package:egy_akin/features/home/presentation/widgets/patients/patients_header.dart';
import 'package:egy_akin/features/inbox/data/models/inbox_thread.dart';
import 'package:egy_akin/features/inbox/presentation/cubit/inbox_cubit.dart';
import 'package:egy_akin/features/inbox/presentation/cubit/inbox_state.dart';
import 'package:egy_akin/features/inbox/presentation/pages/inbox_screen.dart';
import 'package:egy_akin/features/v4_invites/data/consultation_invite_api.dart';
import 'package:egy_akin/features/v4_invites/data/consultation_invite_link.dart';
import 'package:egy_akin/features/v4_invites/data/doctor_invite_api.dart';
import 'package:egy_akin/features/v4_invites/data/doctor_invite_link.dart';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import '../../../../exports.dart';

class HomeScreen extends StatefulWidget {
  final int page;
  const HomeScreen({super.key, required this.page});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with WidgetsBindingObserver, RouteAware {
  HomeCubit? cubit;
  int _deepLinkRetryCount = 0;
  List<Widget>? _cachedTabScreens;
  bool? _cachedHideClinical;
  PersistentTabController? _observedTabs;
  bool _routeObserved = false;
  bool _tabsReady = false;

  void _observeTabs() {
    final tabs = cubit?.tabsController;
    if (tabs == null) return;
    if (!identical(tabs, _observedTabs)) {
      _observedTabs?.removeListener(_onTabChanged);
      _observedTabs = tabs..addListener(_onTabChanged);
    }
    _onTabChanged();
  }

  /// The Chats list listens to its top chats only while it is the tab on
  /// screen (live rows + typing / recording / sending).
  void _onTabChanged() {
    final homeCubit = cubit;
    if (homeCubit == null) return;
    final index = homeCubit.tabsController.index;
    final onInbox = index == homeCubit.inboxTabIndex;
    AppScreenTracker.setInboxTabSelected(onInbox);
    // Not while home opens the page that the browser was refreshed on.
    // Phones too: the page opened from this tab says where Back goes.
    if (_tabsReady && !WebStartPage.isSet) {
      WebAddress.update(context, homeCubit.tabAddress);
    }
    // The tab layout is known only once the local user type has loaded.
    if (_tabsReady) unawaited(AppAnalytics.tab(_tabName(homeCubit, index)));
    if (!sl.isRegistered<InboxCubit>()) return;
    sl<InboxCubit>().setChatsListVisible(onInbox);
  }

  /// The tab's name for analytics; the index alone depends on the user type.
  String _tabName(HomeCubit homeCubit, int index) {
    // Community, chats, notifications and profile move with the user type
    // (community is index 0 when the clinical tabs are hidden), so they are
    // matched before the fixed home and patients indexes.
    if (index == homeCubit.communityTabIndex) return 'community';
    if (index == homeCubit.inboxTabIndex) return 'chats';
    if (index == homeCubit.notificationsTabIndex) return 'notifications';
    if (index == homeCubit.profileTabIndex) return 'profile';
    if (index == homeCubit.patientsTabIndex) return 'patients';
    if (index == homeCubit.homeTabIndex) return 'home';
    return 'tab_$index';
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    cubit = context.read<HomeCubit>();
    if (!_routeObserved) {
      final route = ModalRoute.of(context);
      if (route != null) {
        appRouteObserver.subscribe(this, route);
        _routeObserved = true;
        AppScreenTracker.setHomeIsTopRoute(true);
      }
    }
  }

  @override
  void didPushNext() {
    AppScreenTracker.setHomeIsTopRoute(false);
  }

  @override
  void didPopNext() {
    AppScreenTracker.setHomeIsTopRoute(true);
    cubit?.refreshOnReturn();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    cubit = context.read<HomeCubit>();
    _observeTabs();
    DesktopShellController.instance.homeTabHandler = _onRailSelected;
    // Load local user_type first, then home — so loading nav is already correct.
    () async {
      await cubit!.getDoctorDataFromLocal(emitState: false);
      if (!mounted) return;
      _tabsReady = true;
      cubit!.tabsController.jumpToTab(cubit!.mapNavPage(widget.page));
      // Rebuild nav from local user_type before getHome emits loading.
      setState(() {});
      // User type decides which index is the Chats tab.
      _onTabChanged();
      // Enter presence:app as soon as we have a local user id — do not wait
      // for getHome(), or peers only see Online after a chat room opens.
      _ensureChatPresence();
      await cubit!.getHome();
      if (sl.isRegistered<PushTokenSync>()) {
        unawaited(sl<PushTokenSync>().sync());
      }
      if (sl.isRegistered<PendingSignOuts>()) {
        unawaited(sl<PendingSignOuts>().flush());
      }
      if (!mounted) return;
      _onTabChanged();
      // Refresh with profile fields from /home (name/image) if they changed.
      _ensureChatPresence();
    }();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_routeObserved) appRouteObserver.unsubscribe(this);
    final shell = DesktopShellController.instance;
    if (shell.homeTabHandler == _onRailSelected) shell.homeTabHandler = null;
    _observedTabs?.removeListener(_onTabChanged);
    AppScreenTracker.setInboxTabSelected(false);
    AppScreenTracker.setHomeIsTopRoute(true);
    if (sl.isRegistered<InboxCubit>()) {
      sl<InboxCubit>().setChatsListVisible(false);
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (sl.isRegistered<InboxCubit>()) {
      final inbox = sl<InboxCubit>();
      if (state == AppLifecycleState.resumed) {
        inbox.setAppInForeground(true);
      } else if (state == AppLifecycleState.inactive ||
          state == AppLifecycleState.paused ||
          state == AppLifecycleState.hidden ||
          state == AppLifecycleState.detached) {
        inbox.setAppInForeground(false);
      }
    }
    if (state == AppLifecycleState.resumed) {
      // Guide: refresh /user/me on resume (no polling / no full home reload).
      cubit?.refreshAccountState();
      // Force Online again immediately — do not wait for pull-to-refresh.
      _ensureChatPresence();
      _onAppForegroundedPresence();
      // Notification taps that queued while nav/session was not ready.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Future<void>.delayed(const Duration(milliseconds: 350), () {
          if (!mounted) return;
          // Second pass after UI settles (covers slow Ably wake).
          _onAppForegroundedPresence();
          final loaded = cubit?.state.maybeWhen(
                loaded: (
                  _,
                  __,
                  ___,
                  ____,
                  _____,
                  ______,
                  _______,
                  ________,
                  _________,
                  __________,
                ) =>
                    true,
                orElse: () => false,
              ) ??
              false;
          if (loaded) {
            ChatPushNavigation.markHomeShellReady();
            // An invitation opened from a mail while the app was in the back.
            unawaited(_checkPendingInviteConsultation());
          } else {
            ChatPushNavigation.flushPending();
          }
        });
      });
      return;
    }
    // Leave Online only after a real background — ChatRealtimeService debounces
    // pause/hidden (WhatsApp-style). Do NOT also leave here (double leave made
    // users flash Online then Offline while still in the app).
    if (state == AppLifecycleState.detached) {
      if (sl.isRegistered<ChatRealtimeService>()) {
        unawaited(sl<ChatRealtimeService>().onAppPaused());
      }
    }
  }

  /// After a sign-in and every time the app comes back: unsent chat messages
  /// go out and the drafts are ready for the chats list.
  void _sendWhatWaits() {
    if (!sl.isRegistered<ChatOutbox>()) return;
    unawaited(ChatDrafts.instance.ensureLoaded());
    unawaited(sl<ChatOutbox>().flush());
  }

  void _ensureChatPresence() {
    _sendWhatWaits();
    final homeCubit = cubit;
    if (homeCubit == null) return;
    final userId = homeCubit.currentDoctorModel.id ?? 0;
    if (userId == 0) {
      // Local doctor not loaded yet — still try prefs-based bootstrap.
      if (sl.isRegistered<ChatRealtimeService>()) {
        unawaited(
          sl<ChatRealtimeService>()
              .bootstrapFromLocalSession(forceReenter: true),
        );
      }
      return;
    }
    if (!sl.isRegistered<InboxCubit>()) return;
    final inbox = sl<InboxCubit>();
    inbox.initIfNeeded(currentUserId: userId);
    final displayName = doctorName(
      firstName: homeCubit.currentDoctorModel.firstName,
      lastName: homeCubit.currentDoctorModel.lastName,
      role: homeCubit.homeDataModel.isSyndicateCardRequired ?? '',
    );
    final imageUrl = homeCubit.currentDoctorModel.image;
    // Single Online path — do NOT also call bootstrap + onAppResumed here.
    // Triple enter/cancel storms made Online one-way for minutes.
    inbox.startLiveUpdates(
      currentUserId: userId,
      displayName: displayName,
      imageUrl: imageUrl,
    );
  }

  void _onAppForegroundedPresence() {
    _sendWhatWaits();
    final homeCubit = cubit;
    if (homeCubit == null) return;
    final userId = homeCubit.currentDoctorModel.id ?? 0;
    if (userId == 0) {
      if (sl.isRegistered<ChatRealtimeService>()) {
        unawaited(
          sl<ChatRealtimeService>()
              .bootstrapFromLocalSession(forceReenter: true),
        );
      }
      return;
    }
    if (!sl.isRegistered<InboxCubit>()) return;
    final displayName = doctorName(
      firstName: homeCubit.currentDoctorModel.firstName,
      lastName: homeCubit.currentDoctorModel.lastName,
      role: homeCubit.homeDataModel.isSyndicateCardRequired ?? '',
    );
    unawaited(
      sl<InboxCubit>().onAppForegrounded(
        currentUserId: userId,
        displayName: displayName,
        imageUrl: homeCubit.currentDoctorModel.image,
      ),
    );
  }

  void _clampTabForCurrentNav(HomeCubit homeCubit) {
    final maxIndex = homeCubit.hideClinicalTabs ? 3 : 4;
    if (homeCubit.tabsController.index <= maxIndex) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      homeCubit.clampTabIndexToCurrentNav();
    });
  }

  void _checkForPendingDeepLinks() {
    Future.delayed(const Duration(milliseconds: 500), () async {
      if (mounted) {
        final homeCubit = context.read<HomeCubit>();
        final hasHomeData = homeCubit.homeDataModel.data != null;
        final hasDoctorData = homeCubit.currentDoctorModel.id != null;

        if (hasHomeData && hasDoctorData) {
          final deepLinkHandler = DeepLinkHandler();
          deepLinkHandler.checkAndProcessPendingDeepLinks(context);
          // Cold-start chat push tap (app was killed).
          // Re-pull native/prefs payload in case FCM getInitialMessage was null.
          if (sl.isRegistered<NotificationServices>()) {
            await sl<NotificationServices>().recaptureColdStartIfNeeded();
          }
          ChatPushNavigation.markHomeShellReady();
          ChatPushNavigation.flushPendingWithRetries();
          _checkPendingInviteConsultation();
          unawaited(_acceptDoctorInvite());
          unawaited(_askCenterInvite());
        } else if (_deepLinkRetryCount < 5) {
          _deepLinkRetryCount++;
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) _checkForPendingDeepLinks();
          });
        } else {
          _deepLinkRetryCount = 0;
        }
      }
    });
  }

  Future<void> _askCenterInvite() async {
    if (!sl.isRegistered<CentersApi>()) return;
    await askToJoinCenter(context, sl<CentersApi>());
  }

  /// A colleague's invite opened before a first Google or Apple sign-in.
  Future<void> _acceptDoctorInvite() async {
    if (!sl.isRegistered<DoctorInviteApi>()) return;
    final thanks = await DoctorInviteLink.accept(sl<DoctorInviteApi>());
    if (thanks == null || !mounted) return;
    customSnackBar(context: context, message: thanks);
  }

  bool _openingInvite = false;

  Future<void> _checkPendingInviteConsultation() async {
    if (_openingInvite) return;
    _openingInvite = true;
    try {
      await _openInvitedConsultation();
    } finally {
      _openingInvite = false;
    }
  }

  /// The consultation of the invitation this account signed up with, or of an
  /// invitation link opened with an account that exists already.
  Future<void> _openInvitedConsultation() async {
    var raw = await sl<AppPreferences>().getString(
          AppLocalStrings.pendingInviteConsultationId,
        ) ??
        '';
    if (raw.isNotEmpty) {
      await sl<AppPreferences>()
          .removeData(AppLocalStrings.pendingInviteConsultationId);
      await DeepLinkHandler().clearPendingInviteToken();
    } else {
      if (!sl.isRegistered<ConsultationInviteApi>()) return;
      final result = await ConsultationInviteLink.accept(
        sl<ConsultationInviteApi>(),
      );
      if (result == null || !mounted) return;
      if (result.consultationId == null) {
        customSnackBar(
          context: context,
          message: result.message ?? 'This invitation is not valid any more.',
        );
        return;
      }
      raw = '${result.consultationId}';
      // An account without a checked card may answer from now on.
      unawaited(cubit?.refreshAccountState());
    }
    if (!mounted) return;

    final homeCubit = context.read<HomeCubit>();
    navigatorKey.currentState?.pushNamed(
      AppRoutes.consultationDetails,
      arguments: AppRoutesArgs.consultationDetailsRouteArgs(
        homeDataModel: homeCubit.homeDataModel,
        currentDoctorModel: homeCubit.currentDoctorModel,
        consultationId: raw,
        patientName: '',
        isReceivedConsultation: true,
        isOpen: true,
      ),
    );
  }

  String _doctorInitials() {
    return doctorInitials(cubit?.currentDoctorModel);
  }

  /// Side effects of opening a tab, shared by the bottom bar and the rail.
  void _onTabSelected(int value) {
    final homeCubit = cubit;
    if (homeCubit == null) return;
    homeCubit.hideHomeHeader(value);
    // The answer on the syndicate card may have come meanwhile.
    if (!homeCubit.hideClinicalTabs && value == homeCubit.homeTabIndex) {
      unawaited(homeCubit.refreshAccountState());
    }
    if (value == homeCubit.inboxTabIndex) {
      final userId = homeCubit.currentDoctorModel.id ?? 0;
      final inbox = context.read<InboxCubit>();
      inbox.initIfNeeded(currentUserId: userId);
      inbox.startLiveUpdates(
        currentUserId: userId,
        displayName: doctorName(
          firstName: homeCubit.currentDoctorModel.firstName,
          lastName: homeCubit.currentDoctorModel.lastName,
          role: homeCubit.homeDataModel.isSyndicateCardRequired ?? '',
        ),
        imageUrl: homeCubit.currentDoctorModel.image,
      );
    }
    if (homeCubit.hideClinicalTabs &&
        value == homeCubit.notificationsTabIndex) {
      final notifCubit = context.read<NotificationCubit>();
      // Avoid full reload on every tab open — use cache
      // unless there are unread items (or never loaded).
      final hasUnread = homeCubit.isUnreadNotification ||
          (int.tryParse(homeCubit.homeDataModel.unreadCount ?? '0') ?? 0) > 0;
      notifCubit.ensureNotificationsLoaded(force: hasUnread);
    }
  }

  void _onRailSelected(int index) {
    final homeCubit = cubit;
    if (homeCubit == null) return;
    if (index == homeCubit.tabsController.index &&
        index == homeCubit.communityTabIndex) {
      homeCubit.requestCommunityFeedsScrollToTop();
    }
    homeCubit.tabsController.jumpToTab(index);
    _onTabSelected(index);
  }

  void _openNews(HomeCubit homeCubit, WhatsNewPlace place) {
    final pages = HomeV4Navigation(
      homeCubit: homeCubit,
      doctor: homeCubit.currentDoctorModel,
      homeData: homeCubit.homeDataModel,
    );
    switch (place) {
      case WhatsNewPlace.patients:
        homeCubit.jumpToPatientsTab();
      case WhatsNewPlace.registries:
        pages.openMyRegistries();
      case WhatsNewPlace.research:
        pages.openMyResearch();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDarkMode = themeState is ThemeLoaded && themeState.isDarkMode;
        final headerColor = HomeDashboardColors.header(isDarkMode);

        return BlocBuilder<HomeCubit, HomeState>(
          builder: (context, homeState) {
            final homeCubit = cubit!;
            final hideClinical = homeCubit.hideClinicalTabs;
            final wide = context.isWideWindow;

            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle(
                // Transparent so Community (and home) gradients paint into the status bar.
                statusBarColor: Colors.transparent,
                statusBarIconBrightness:
                    isDarkMode ? Brightness.light : Brightness.dark,
                statusBarBrightness:
                    isDarkMode ? Brightness.dark : Brightness.light,
                systemStatusBarContrastEnforced: false,
              ),
              child: Scaffold(
                backgroundColor: HomeDashboardColors.scaffold(isDarkMode),
                resizeToAvoidBottomInset: false,
                body: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // From 900px the app shell draws the sidebar.
                    if (wide && !context.isDesktopLayout)
                      _HomeNavigationRail(
                        controller: homeCubit.tabsController,
                        // Narrow at every width that has it: the page needs
                        // the room, and from 900 the full menu is there.
                        extended: false,
                        isDarkMode: isDarkMode,
                        destinations: _railDestinations(
                          context,
                          isDarkMode,
                          hideClinical: hideClinical,
                        ),
                        onSelected: _onRailSelected,
                      ),
                    // Keyed so resizing across the breakpoint keeps tab state.
                    Expanded(
                      key: const ValueKey('home-content'),
                      // Tabs size from MediaQuery: give them the area
                      // beside the rail.
                      child: LayoutWidthMediaQuery(
                        child: Column(
                          children: [
                            BlocConsumer<HomeCubit, HomeState>(
                              listener: (context, state) {
                                state.maybeWhen(
                                  orElse: () {},
                                  loading: (_) {
                                    _clampTabForCurrentNav(homeCubit);
                                  },
                                  loaded: (
                                    homeData,
                                    currentDoctorModel,
                                    dotsPosition,
                                    homeIndex,
                                    isUploadingSyndicateCard,
                                    isUploadedSyndicateCard,
                                    message,
                                    checkUpdateMessageCounter,
                                    isUserBlocked,
                                    changesCounter,
                                  ) {
                                    _clampTabForCurrentNav(homeCubit);

                                    // It presents the patient file, which a
                                    // community account doesn't have.
                                    if (homeData.isUserBlocked != true &&
                                        homeCubit.takeUpdateMessage()) {
                                      showUpdateDialog(
                                        context: context,
                                        onOpen: (place) => _openNews(
                                          homeCubit,
                                          place,
                                        ),
                                      );
                                    }

                                    if (homeData.isUserBlocked == true) {
                                      showBlockedDialog(
                                        context: context,
                                        onDismissed: () {
                                          homeCubit.signOut();
                                        },
                                      );
                                    }

                                    // The page the browser was refreshed on.
                                    final start = homeData.isUserBlocked == true
                                        ? null
                                        : WebStartPage.take();
                                    if (start != null) {
                                      openWebStartPage(
                                          context, homeCubit, start);
                                    }

                                    // Mark ready immediately so cold-start push can
                                    // flush as soon as the home shell is up.
                                    ChatPushNavigation.markHomeShellReady(
                                        flush: false);
                                    Future.delayed(
                                        const Duration(milliseconds: 300), () {
                                      if (mounted) _checkForPendingDeepLinks();
                                    });
                                  },
                                );
                              },
                              builder: (context, state) {
                                int tabIndex(HomeState current) {
                                  return current.maybeWhen(
                                    loaded: (
                                      _,
                                      __,
                                      ___,
                                      homeIndex,
                                      ____,
                                      _____,
                                      ______,
                                      _______,
                                      ________,
                                      __________,
                                    ) =>
                                        homeIndex,
                                    loading: (index) => index,
                                    orElse: () =>
                                        homeCubit.tabsController.index,
                                  );
                                }

                                Widget header(int index) {
                                  if (hideClinical) {
                                    return const SizedBox.shrink();
                                  }
                                  if (index == homeCubit.profileTabIndex ||
                                      index == homeCubit.communityTabIndex ||
                                      index == homeCubit.inboxTabIndex) {
                                    return const SizedBox.shrink();
                                  }
                                  // The desktop home dashboard and patients
                                  // page draw their own header.
                                  if (context.isDesktopLayout &&
                                      (index == homeCubit.homeTabIndex ||
                                          index ==
                                              homeCubit.patientsTabIndex)) {
                                    return const SizedBox.shrink();
                                  }

                                  // Flat header on the page colour.
                                  final box = ColoredBox(
                                    color: headerColor,
                                    child: SafeArea(
                                      bottom: false,
                                      child: index ==
                                              homeCubit.patientsTabIndex
                                          ? PatientsCollapsingHeader(
                                              hidden:
                                                  homeCubit.hideFloatingNavBar,
                                              child: Container(
                                                width: double.infinity,
                                                padding: EdgeInsets.fromLTRB(
                                                    16.w, 6.h, 16.w, 10.h),
                                                child: MaxWidthBox(
                                                  maxWidth: ContentWidth.wide,
                                                  child: PatientsHeader(
                                                      cubit: homeCubit),
                                                ),
                                              ),
                                            )
                                          : Container(
                                        width: double.infinity,
                                        padding: EdgeInsets.fromLTRB(
                                            16.w, 6.h, 16.w, 10.h),
                                        // Lines up with the tab content below.
                                        child: MaxWidthBox(
                                                maxWidth:
                                                    MediaQuery.sizeOf(context)
                                                                .width >=
                                                            900
                                                        ? 1120
                                                        : ContentWidth.reading,
                                                child: HomeHeader(
                                                    cubit: homeCubit),
                                              ),
                                      ),
                                    ),
                                  );
                                  return NewLookTheme(
                                    isDark: isDarkMode,
                                    child: box,
                                  );
                                }

                                return state.maybeWhen(
                                  orElse: () => header(tabIndex(state)),
                                  loading: (index) => header(index),
                                  loaded: (
                                    homeData,
                                    currentDoctorModel,
                                    dotsPosition,
                                    homeIndex,
                                    isUploadingSyndicateCard,
                                    isUploadedSyndicateCar,
                                    message,
                                    checkUpdateMessageCounter,
                                    isUserBlocked,
                                    changesCounter,
                                  ) {
                                    return header(homeIndex);
                                  },
                                );
                              },
                            ),
                            Expanded(
                              child: ValueListenableBuilder<bool>(
                                valueListenable: homeCubit.hideFloatingNavBar,
                                builder: (context, hideNav, _) {
                                  return PersistentTabView(
                                    context,
                                    key: ValueKey(
                                      hideClinical
                                          ? 'nav_normal'
                                          : 'nav_clinical',
                                    ),
                                    controller: homeCubit.tabsController,
                                    items: wide
                                        ? _railOnlyNavBarItems(
                                            hideClinical: hideClinical,
                                          )
                                        : _navBarsItems(
                                            context,
                                            isDarkMode,
                                            hideClinical: hideClinical,
                                          ),
                                    screens: _screensFor(
                                      homeCubit,
                                      hideClinical: hideClinical,
                                    ),
                                    onItemSelected: _onTabSelected,
                                    // Keep safe-area padding OUT of the floating pill so
                                    // there is no empty gap under the icons.
                                    confineInSafeArea: false,
                                    backgroundColor: isDarkMode
                                        ? AppColors.darkCardBG
                                        : Colors.white,
                                    popAllScreensOnTapAnyTabs: true,
                                    handleAndroidBackButtonPress: true,
                                    resizeToAvoidBottomInset: false,
                                    stateManagement: true,
                                    hideNavigationBarWhenKeyboardShows: false,
                                    // Wide windows navigate with the side rail.
                                    hideNavigationBar: wide || hideNav,
                                    // Content extends under the floating pill (opacity < 1
                                    // on items). Keep margin fixed — only the bar slides.
                                    // The hidden bar slides down by its height
                                    // only, so on wide windows drop the margin,
                                    // shadow and border that would peek out.
                                    margin: wide
                                        ? EdgeInsets.zero
                                        : EdgeInsets.fromLTRB(
                                            14.w, 0, 14.w, 20.h),
                                    bottomScreenMargin: 0,
                                    padding: const NavBarPadding.symmetric(
                                      horizontal: 8,
                                      vertical: 6,
                                    ),
                                    decoration: NavBarDecoration(
                                      borderRadius: BorderRadius.circular(32.r),
                                      // Matches the page behind the bar:
                                      // Home is on the new look.
                                      colorBehindNavBar: homeCubit
                                                  .tabsController.index ==
                                              homeCubit.homeTabIndex
                                          ? (isDarkMode
                                                  ? NewLookColors.dark
                                                  : NewLookColors.light)
                                              .background
                                          : HomeDashboardColors.scaffold(
                                              isDarkMode),
                                      boxShadow: wide
                                          ? null
                                          : [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(
                                                    isDarkMode ? 0.35 : 0.1),
                                                blurRadius: 14,
                                                offset: const Offset(0, 4),
                                              ),
                                            ],
                                      border: wide
                                          ? null
                                          : Border.all(
                                              color: isDarkMode
                                                  ? AppColors.darkBorder
                                                      .withOpacity(0.6)
                                                  : const Color(0xFFE4DCCD),
                                            ),
                                    ),
                                    popAllScreensOnTapOfSelectedTab: true,
                                    itemAnimationProperties:
                                        const ItemAnimationProperties(
                                      duration: Duration(milliseconds: 200),
                                      curve: Curves.ease,
                                    ),
                                    screenTransitionAnimation:
                                        const ScreenTransitionAnimation(
                                      animateTabTransition: true,
                                      curve: Curves.ease,
                                      duration: Duration(milliseconds: 200),
                                    ),
                                    navBarStyle: NavBarStyle.style7,
                                    navBarHeight: 72,
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<Widget> _screensFor(
    HomeCubit cubit, {
    required bool hideClinical,
  }) {
    if (_cachedTabScreens == null || _cachedHideClinical != hideClinical) {
      _cachedHideClinical = hideClinical;
      _cachedTabScreens = _buildScreens(
        cubit,
        hideClinical: hideClinical,
      );
    }
    return _cachedTabScreens!;
  }

  List<Widget> _buildScreens(
    HomeCubit cubit, {
    required bool hideClinical,
  }) {
    final community = CommunityScreen(
      currentDoctorModel: cubit.currentDoctorModel,
      homeDataModel: cubit.homeDataModel,
      initialTab: 0,
      isEmbeddedInHomeTab: true,
    );
    final notifications = NotificationScreen(
      currentDoctorModel: cubit.currentDoctorModel,
      accountVerification: cubit.accountVerification ?? false,
      isSyndicateCardRequired: cubit.isSyndicateCardRequired,
      currentDoctorRole: cubit.currentDoctorRole,
      currentDoctorPoints:
          cubit.doctorScore == null ? 0 : int.tryParse(cubit.doctorScore!) ?? 0,
      homeDataModel: cubit.homeDataModel,
      isEmbeddedInHomeTab: true,
    );
    final profile = BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        return state.maybeWhen(
          orElse: () {
            return ProfileScreen(
              isSyndicateCardRequired: cubit.isSyndicateCardRequired,
              accountVerification: false,
              currentDoctorRole: cubit.currentDoctorRole,
              currentDoctorModel: cubit.currentDoctorModel,
              homeDataModel: cubit.homeDataModel,
              currentDoctorPoints:
                  wholeNumber(cubit.doctorScore),
            );
          },
          loaded: (
            homeData,
            currentDoctorModel,
            dotsPosition,
            homeIndex,
            isUploadingSyndicateCard,
            isUploadedSyndicateCard,
            message,
            checkUpdateMessageCounter,
            isUserBlocked,
            changesCounter,
          ) {
            return ProfileScreen(
              isSyndicateCardRequired: cubit.isSyndicateCardRequired,
              accountVerification: cubit.accountVerification ?? false,
              homeDataModel: homeData,
              currentDoctorModel: cubit.currentDoctorModel,
              currentDoctorPoints:
                  wholeNumber(cubit.doctorScore),
              currentDoctorRole: homeData.role.toString(),
            );
          },
        );
      },
    );

    final inbox = InboxScreen(
      currentDoctorModel: cubit.currentDoctorModel,
      homeDataModel: cubit.homeDataModel,
    );

    if (hideClinical) {
      // Community · Inbox · Notifications · Profile
      return [community, inbox, notifications, profile];
    }

    // Home · Patients · Community · Inbox · Profile
    return [
      HomeTab(cubit: cubit),
      HomePatientsTab(cubit: cubit),
      community,
      inbox,
      profile,
    ];
  }

  /// The bar leaves room only at the right of an icon, which in Arabic is the
  /// side away from its word.
  Widget _besideWord(BuildContext context, Widget icon) =>
      Directionality.of(context) == TextDirection.rtl
      ? Padding(padding: const EdgeInsets.only(left: 6), child: icon)
      : icon;

  Widget _badgeIcon({
    required IconData icon,
    required String count,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon, size: 22.sp),
        if (count != '0' && count.isNotEmpty)
          Positioned(
            right: -6,
            top: -4,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
              decoration: BoxDecoration(
                color: HomeDashboardColors.danger,
                borderRadius: BorderRadius.circular(8.r),
              ),
              constraints: BoxConstraints(minWidth: 14.r),
              child: Text(
                count,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
  }

  List<PersistentBottomNavBarItem> _navBarsItems(
    BuildContext context,
    bool isDarkMode, {
    required bool hideClinical,
  }) {
    final activeColor = isDarkMode ? AppColors.darkPrimary : AppColors.primary;
    final inactiveColor =
        isDarkMode ? AppColors.darkDescription : AppColors.description;
    final unread = cubit?.homeDataModel.unreadCount?.toString() ?? '0';
    final titleStyle = TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 11.sp,
    );

    final communityItem = PersistentBottomNavBarItem(
      icon: _besideWord(context, const _CommunityFeatureIcon(filled: true)),
      inactiveIcon: const _CommunityFeatureIcon(filled: false),
      title: context.tr(AppStrings.community),
      textStyle: TextStyle(
        fontWeight: FontWeight.w800,
        fontSize: 11.sp,
        letterSpacing: 0.2,
      ),
      activeColorPrimary: activeColor,
      inactiveColorPrimary: inactiveColor,
      activeColorSecondary: Colors.white,
      // <1 keeps screen padding fixed so hide/show doesn't resize content.
      opacity: 0.99,
      onSelectedTabPressWhenNoScreensPushed: () {
        cubit?.requestCommunityFeedsScrollToTop();
      },
    );
    final inboxItem = PersistentBottomNavBarItem(
      icon: _besideWord(
        context,
        const _InboxUnreadBadgeIcon(icon: Icons.forum_rounded),
      ),
      inactiveIcon: const _InboxUnreadBadgeIcon(
        icon: Icons.forum_outlined,
      ),
      title: context.tr(AppStrings.inbox),
      textStyle: titleStyle,
      activeColorPrimary: activeColor,
      inactiveColorPrimary: inactiveColor,
      activeColorSecondary: Colors.white,
      opacity: 0.99,
    );
    final notificationsItem = PersistentBottomNavBarItem(
      icon: _besideWord(
        context,
        _badgeIcon(icon: Icons.notifications_outlined, count: unread),
      ),
      inactiveIcon:
          _badgeIcon(icon: Icons.notifications_outlined, count: unread),
      title: context.tr(AppStrings.notification),
      textStyle: titleStyle,
      activeColorPrimary: activeColor,
      inactiveColorPrimary: inactiveColor,
      activeColorSecondary: Colors.white,
      opacity: 0.99,
    );
    final profileItem = PersistentBottomNavBarItem(
      // Selected style7 pill shows avatar + "Profile" (matches mockup).
      icon: _besideWord(
        context,
        CircleAvatar(
          radius: 11.r,
          backgroundColor: Colors.white.withOpacity(0.28),
          child: Text(
            _doctorInitials(),
            style: TextStyle(
              fontSize: 9.sp,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
      ),
      inactiveIcon: CircleAvatar(
        radius: 11.r,
        backgroundColor: inactiveColor.withOpacity(0.16),
        child: Text(
          _doctorInitials(),
          style: TextStyle(
            fontSize: 9.sp,
            fontWeight: FontWeight.w800,
            color: inactiveColor,
          ),
        ),
      ),
      title: context.tr(AppStrings.profile),
      textStyle: TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 11.sp,
      ),
      activeColorPrimary: activeColor,
      inactiveColorPrimary: inactiveColor,
      activeColorSecondary: Colors.white,
      opacity: 0.99,
    );

    if (hideClinical) {
      return [communityItem, inboxItem, notificationsItem, profileItem];
    }

    return [
      PersistentBottomNavBarItem(
        icon: _besideWord(context, Icon(Icons.home_rounded, size: 22.sp)),
        title: context.tr(AppStrings.home),
        textStyle: titleStyle,
        activeColorPrimary: activeColor,
        inactiveColorPrimary: inactiveColor,
        activeColorSecondary: Colors.white,
        opacity: 0.99,
      ),
      PersistentBottomNavBarItem(
        icon: _besideWord(context, Icon(Icons.groups_rounded, size: 22.sp)),
        title: context.tr(AppStrings.patients),
        textStyle: titleStyle,
        activeColorPrimary: activeColor,
        inactiveColorPrimary: inactiveColor,
        activeColorSecondary: Colors.white,
        opacity: 0.99,
      ),
      communityItem,
      inboxItem,
      profileItem,
    ];
  }

  /// Wide windows navigate with the rail, but [PersistentTabView] still needs
  /// one bar item per screen. A hidden bar first paints in place and then
  /// slides away, so on wide windows its items paint nothing.
  List<PersistentBottomNavBarItem> _railOnlyNavBarItems({
    required bool hideClinical,
  }) {
    return List.generate(
      hideClinical ? 4 : 5,
      (_) => PersistentBottomNavBarItem(
        icon: const SizedBox.shrink(),
        activeColorPrimary: Colors.transparent,
        inactiveColorPrimary: Colors.transparent,
        inactiveColorSecondary: Colors.transparent,
        // The bar background is painted at the item's opacity, and below 1
        // the bar blurs what is behind it unless given a no-op filter.
        opacity: 0,
        filter: ImageFilter.blur(),
      ),
    );
  }

  /// Same tabs, order and badges as [_navBarsItems], for the side rail.
  List<NavigationRailDestination> _railDestinations(
    BuildContext context,
    bool isDarkMode, {
    required bool hideClinical,
  }) {
    final activeColor = isDarkMode ? AppColors.darkPrimary : AppColors.primary;
    final inactiveColor =
        isDarkMode ? AppColors.darkDescription : AppColors.description;
    final unread = cubit?.homeDataModel.unreadCount?.toString() ?? '0';

    Widget avatar({required bool selected}) => CircleAvatar(
          radius: 12,
          backgroundColor:
              selected ? activeColor : inactiveColor.withOpacity(0.16),
          child: Text(
            _doctorInitials(),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: selected ? Colors.white : inactiveColor,
            ),
          ),
        );

    final community = NavigationRailDestination(
      icon: const _CommunityFeatureIcon(filled: false),
      selectedIcon: const _CommunityFeatureIcon(filled: true),
      label: Text(context.tr(AppStrings.community)),
    );
    final inbox = NavigationRailDestination(
      icon: const _InboxUnreadBadgeIcon(icon: Icons.forum_outlined),
      selectedIcon: const _InboxUnreadBadgeIcon(icon: Icons.forum_rounded),
      label: Text(context.tr(AppStrings.inbox)),
    );
    final profile = NavigationRailDestination(
      icon: avatar(selected: false),
      selectedIcon: avatar(selected: true),
      label: Text(context.tr(AppStrings.profile)),
    );

    if (hideClinical) {
      return [
        community,
        inbox,
        NavigationRailDestination(
          icon: _badgeIcon(icon: Icons.notifications_outlined, count: unread),
          selectedIcon:
              _badgeIcon(icon: Icons.notifications_rounded, count: unread),
          label: Text(context.tr(AppStrings.notification)),
        ),
        profile,
      ];
    }

    return [
      NavigationRailDestination(
        icon: const Icon(Icons.home_outlined),
        selectedIcon: const Icon(Icons.home_rounded),
        label: Text(context.tr(AppStrings.home)),
      ),
      NavigationRailDestination(
        icon: const Icon(Icons.groups_outlined),
        selectedIcon: const Icon(Icons.groups_rounded),
        label: Text(context.tr(AppStrings.patients)),
      ),
      community,
      inbox,
      profile,
    ];
  }
}

/// Tablet/desktop navigation: a compact rail, or a labelled sidebar when
/// [extended]. Drives the same [PersistentTabController] as the phone bar.
class _HomeNavigationRail extends StatelessWidget {
  final PersistentTabController controller;
  final List<NavigationRailDestination> destinations;
  final bool extended;
  final bool isDarkMode;
  final ValueChanged<int> onSelected;

  const _HomeNavigationRail({
    required this.controller,
    required this.destinations,
    required this.extended,
    required this.isDarkMode,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = isDarkMode ? AppColors.darkPrimary : AppColors.primary;
    final inactiveColor =
        isDarkMode ? AppColors.darkDescription : AppColors.description;
    final background = isDarkMode ? AppColors.darkCardBG : Colors.white;
    final border = isDarkMode ? AppColors.darkBorder : const Color(0xFFE4DCCD);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final sidebarWidth = extended ? 248.0 : 88.0;

    return SizedBox(
      width: sidebarWidth,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          border: BorderDirectional(end: BorderSide(color: border)),
          boxShadow: kIsWeb
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDarkMode ? 0.35 : 0.04),
                    blurRadius: 16,
                    offset: const Offset(2, 0),
                  ),
                ]
              : null,
        ),
        child: SafeArea(
          left: !isRtl,
          right: isRtl,
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final selected =
                  controller.index.clamp(0, destinations.length - 1);
              return NavigationRail(
                selectedIndex: selected,
                onDestinationSelected: onSelected,
                extended: extended,
                minWidth: 72,
                minExtendedWidth: 232,
                labelType: extended
                    ? NavigationRailLabelType.none
                    : NavigationRailLabelType.all,
                backgroundColor: Colors.transparent,
                indicatorColor: activeColor.withValues(alpha: 0.14),
                selectedIconTheme: IconThemeData(color: activeColor, size: 22),
                unselectedIconTheme:
                    IconThemeData(color: inactiveColor, size: 22),
                selectedLabelTextStyle: TextStyle(
                  color: activeColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
                unselectedLabelTextStyle: TextStyle(
                  color: inactiveColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
                groupAlignment: -0.9,
                leading: _RailBrand(extended: extended, isDarkMode: isDarkMode),
                destinations: destinations,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RailBrand extends StatelessWidget {
  final bool extended;
  final bool isDarkMode;

  const _RailBrand({required this.extended, required this.isDarkMode});

  @override
  Widget build(BuildContext context) {
    final logo = Image.asset(AppImages.appIcon, width: 36, height: 36);
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 8),
      child: extended
          ? SizedBox(
              width: 200,
              child: Row(
                children: [
                  const SizedBox(width: 8),
                  logo,
                  const SizedBox(width: 12),
                  Image.asset(
                    isDarkMode
                        ? AppImages.whiteEgyAkin
                        : AppImages.blackEgyAkin,
                    height: 14,
                  ),
                ],
              ),
            )
          : logo,
    );
  }
}

/// Hero Community tab icon — explore glyph with orbit glow + sparkle show.
class _CommunityFeatureIcon extends StatefulWidget {
  final bool filled;

  const _CommunityFeatureIcon({required this.filled});

  @override
  State<_CommunityFeatureIcon> createState() => _CommunityFeatureIconState();
}

class _CommunityFeatureIconState extends State<_CommunityFeatureIcon>
    with TickerProviderStateMixin {
  late final AnimationController _pulse;
  late final AnimationController _spin;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _spin = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat();
  }

  @override
  void dispose() {
    _pulse.dispose();
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = IconTheme.of(context).color ?? Colors.white;
    // Keep layout footprint identical to other nav icons (avoids style7 overflow).
    final size = 22.sp;

    return AnimatedBuilder(
      animation: Listenable.merge([_pulse, _spin]),
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_pulse.value);
        final spin = _spin.value;
        final glow = (widget.filled ? 0.32 : 0.16) + (t * 0.18);
        final iconScale = 0.94 + (t * 0.08);

        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // Expanding ripple
              Positioned(
                left: -6 - (t * 3),
                right: -6 - (t * 3),
                top: -6 - (t * 3),
                bottom: -6 - (t * 3),
                child: Opacity(
                  opacity: (1 - t) * 0.45,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: color.withOpacity(0.35),
                        width: 1.2,
                      ),
                    ),
                  ),
                ),
              ),
              // Soft bloom
              Positioned(
                left: -5,
                right: -5,
                top: -5,
                bottom: -5,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(glow * 0.7),
                        blurRadius: 10 + (t * 6),
                        spreadRadius: 1,
                      ),
                      BoxShadow(
                        color: color.withOpacity(glow * 0.35),
                        blurRadius: 16 + (t * 4),
                        spreadRadius: 0,
                      ),
                    ],
                  ),
                ),
              ),
              // Rotating sweep ring
              Positioned(
                left: -3,
                right: -3,
                top: -3,
                bottom: -3,
                child: Transform.rotate(
                  angle: spin * 6.28318530718,
                  child: CustomPaint(
                    painter: _CommunityOrbitPainter(
                      color: color,
                      intensity: 0.55 + (t * 0.35),
                    ),
                  ),
                ),
              ),
              // Core fill
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        color.withOpacity(glow * 0.95),
                        color.withOpacity(glow * 0.25),
                        Colors.transparent,
                      ],
                      stops: const [0.25, 0.65, 1],
                    ),
                  ),
                ),
              ),
              Transform.scale(
                scale: iconScale,
                child: Icon(
                  widget.filled
                      ? Icons.explore_rounded
                      : Icons.explore_outlined,
                  size: size * 0.86,
                  color: color,
                ),
              ),
              // Orbiting spark
              Transform.rotate(
                angle: spin * 6.28318530718,
                child: Align(
                  alignment: const Alignment(1.35, -0.15),
                  child: Opacity(
                    opacity: 0.75 + (t * 0.25),
                    child: Icon(
                      Icons.auto_awesome,
                      size: 9.sp,
                      color: color,
                    ),
                  ),
                ),
              ),
              // Corner spark burst
              Positioned(
                right: -5,
                top: -5,
                child: Opacity(
                  opacity: 0.5 + (t * 0.5),
                  child: Transform.scale(
                    scale: 0.8 + (t * 0.35),
                    child: Icon(
                      Icons.auto_awesome,
                      size: 11.sp,
                      color: color,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: -3,
                bottom: 0,
                child: Opacity(
                  opacity: 0.35 + ((1 - t) * 0.55),
                  child: Transform.scale(
                    scale: 0.75 + ((1 - t) * 0.3),
                    child: Icon(
                      Icons.star_rounded,
                      size: 7.5.sp,
                      color: color,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CommunityOrbitPainter extends CustomPainter {
  final Color color;
  final double intensity;

  _CommunityOrbitPainter({
    required this.color,
    required this.intensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.shortestSide / 2) - 0.8;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: [
          color.withOpacity(0),
          color.withOpacity(intensity),
          color.withOpacity(intensity * 0.15),
          color.withOpacity(0),
        ],
        stops: const [0.0, 0.18, 0.42, 0.7],
      ).createShader(rect);

    canvas.drawArc(rect, 0, 6.28318530718, false, paint);
  }

  @override
  bool shouldRepaint(covariant _CommunityOrbitPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.intensity != intensity;
  }
}

/// Rebuilds only the inbox nav badge when unread count changes — not the
/// entire [PersistentTabView] on every inbox typing/presence emit.
class _InboxUnreadBadgeIcon extends StatelessWidget {
  final IconData icon;

  const _InboxUnreadBadgeIcon({required this.icon});

  static int _unreadOf(InboxState state) {
    return state.maybeWhen(
      loaded: (threads, _, __, ___, ____, _____, ______, _______) =>
          unreadChats(threads),
      orElse: () => 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<InboxCubit, InboxState>(
      buildWhen: (prev, next) => _unreadOf(prev) != _unreadOf(next),
      builder: (context, state) {
        final n = _unreadOf(state);
        final count = n <= 0 ? '0' : (n > 99 ? '99+' : '$n');
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(icon, size: 22.sp),
            if (count != '0')
              Positioned(
                right: -6,
                top: -4,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    color: HomeDashboardColors.danger,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  constraints: BoxConstraints(minWidth: 14.r),
                  child: Text(
                    count,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w700,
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
