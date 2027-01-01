import 'package:egy_akin/app/constants/app_strings.dart';
import 'package:egy_akin/app/utilities/enums.dart';
import 'package:egy_akin/app/shared/safe_cubit.dart';
import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart' show Either;

import 'package:package_info_plus/package_info_plus.dart';

import 'package:carousel_slider/carousel_controller.dart';
import 'package:egy_akin/app/services/doctor_leftovers.dart';
import 'package:egy_akin/app/network/api_error_handler.dart';
import 'package:egy_akin/app/network/failure.dart';
import 'package:egy_akin/app/constants/local_storage_key.dart';
import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/routes/app_routes.dart';
import 'package:egy_akin/app/services/local_storage.dart';
import 'package:egy_akin/app/services/patient_version_at_start.dart';
import 'package:egy_akin/app/shared/functions/app_routes_args.dart';
import 'package:egy_akin/app/shared/functions/clear_network_images.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/features/home/presentation/widgets/home_actions.dart';
import 'package:egy_akin/app/shared/permissions/app_permissions.dart';
import 'package:egy_akin/app/shared/functions/app_update_message_utils.dart';
import 'package:egy_akin/app/shared/functions/local_profile_image_helper.dart';
import 'package:egy_akin/app/utilities/base_usecase.dart';
import 'package:egy_akin/app/utilities/custom_snack_bar.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'dart:convert';
import 'package:egy_akin/features/authentication/data/models/authentication_model_response.dart';
import 'package:egy_akin/features/home/data/models/home_model_response.dart';
import 'package:egy_akin/features/home/domain/usecases/get_home_usecase.dart';
import 'package:egy_akin/features/home/domain/usecases/get_role_permissions_usecase.dart';
import 'package:egy_akin/features/home/domain/usecases/get_user_me_usecase.dart';
import 'package:egy_akin/features/home/domain/usecases/upload_syndicate_card_usecase.dart';
import 'package:egy_akin/features/home/data/models/user_me_response.dart';
import 'package:egy_akin/features/home/presentation/cubit/home_state.dart';
import 'package:egy_akin/features/profile/domain/usecases/sign_out_usecase.dart';
import 'package:egy_akin/features/chat/data/services/chat_session_cleanup.dart';
import 'package:egy_akin/injection_container.dart';
import 'package:egy_akin/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:persistent_bottom_nav_bar/persistent_tab_view.dart';

class HomeCubit extends SafeCubit<HomeState> {
  HomeCubit(
    this._getHomeUsecase,
    this._uploadSyndicateCardUsecase,
    this._signOutUsecase,
    this._getRolePermissionsUsecase,
    this._getUserMeUsecase,
  ) : super(const HomeState.initial());
  static HomeCubit get(context) => BlocProvider.of(context);
  PersistentTabController tabsController =
      PersistentTabController(initialIndex: 0);
  CarouselSliderController carouselController = CarouselSliderController();
  // keepScrollOffset: false — HomeCubit is a singleton. After route rebuilds,
  // restoring the old offset puts the dashboard/skeleton mid-page.
  ScrollController homeTabScrollController =
      ScrollController(keepScrollOffset: false);

  /// Bumped whenever home reload shows the skeleton so the scroll view remounts at 0.
  int homeScrollEpoch = 0;

  void resetHomeTabScrollToTop() {
    final controller = homeTabScrollController;
    if (!controller.hasClients) return;
    for (final position in List<ScrollPosition>.from(controller.positions)) {
      if (position.pixels != 0) {
        position.jumpTo(0);
      }
    }
  }

  void prepareHomeTabScrollForReload() {
    homeScrollEpoch++;
    resetHomeTabScrollToTop();
  }

  /// `user_type == normal` → no Home / Patients tabs; Community is the root.
  /// Prefer local doctor type so loading UI matches before home API returns.
  bool get hideClinicalTabs {
    final type = (currentDoctorModel.userType ?? homeDataModel.userType ?? '')
        .trim()
        .toLowerCase();
    return type == 'normal';
  }

  bool get showClinicalTabs => !hideClinicalTabs;

  /// Clinical: Home(0) Patients(1) Community(2) Inbox(3) Profile(4)
  /// Normal:   Community(0) Inbox(1) Notifications(2) Profile(3)
  int get communityTabIndex => hideClinicalTabs ? 0 : 2;
  int get inboxTabIndex => hideClinicalTabs ? 1 : 3;
  int get notificationsTabIndex => hideClinicalTabs ? 2 : -1;
  int get profileTabIndex => hideClinicalTabs ? 3 : 4;
  int get patientsTabIndex => 1;
  int get homeTabIndex => 0;

  /// Maps legacy full-nav indices (routes still use 0..4 with Inbox at 3).
  int mapNavPage(int page) {
    if (showClinicalTabs) {
      switch (page) {
        case 0:
          return homeTabIndex;
        case 1:
          return patientsTabIndex;
        case 2:
          return communityTabIndex;
        case 3:
          return inboxTabIndex;
        case 4:
          return profileTabIndex;
        default:
          if (page < 0) return 0;
          return profileTabIndex;
      }
    }
    switch (page) {
      case 3:
        return inboxTabIndex;
      case 4:
        return profileTabIndex;
      case 1:
        return inboxTabIndex;
      case 0:
      case 2:
      default:
        return communityTabIndex;
    }
  }

  void jumpToCommunityTab() {
    jumpToTabSafe(communityTabIndex);
  }

  void jumpToProfileTab() {
    jumpToTabSafe(profileTabIndex);
  }

  void jumpToInboxTab() {
    jumpToTabSafe(inboxTabIndex);
  }

  void jumpToNotificationsTab() {
    if (!hideClinicalTabs) return;
    jumpToTabSafe(notificationsTabIndex);
  }

  void jumpToPatientsTab() {
    if (hideClinicalTabs) {
      jumpToCommunityTab();
      return;
    }
    // Desktop: same content-route pattern as Community / Profile.
    if (DesktopShellController.instance.showSidebar) {
      HomeActions.openDesktopPatients(this);
      return;
    }
    jumpToTabSafe(patientsTabIndex);
  }

  int get _maxTabIndex => hideClinicalTabs ? 3 : 4;

  /// Keeps PersistentTabController inside the active nav length (avoids
  /// RangeError when switching medical_statistics → normal).
  void jumpToTabSafe(int index) {
    if (isClosed) return;
    final safe = index.clamp(0, _maxTabIndex);
    if (tabsController.index != safe) {
      tabsController.jumpToTab(safe);
    }
    hideHomeHeader(safe);
  }

  /// Remaps a leftover full-nav index after the tab set changes.
  void clampTabIndexToCurrentNav({int? preferLegacyPage}) {
    if (isClosed) return;
    if (preferLegacyPage != null) {
      jumpToTabSafe(mapNavPage(preferLegacyPage));
      return;
    }
    if (tabsController.index > _maxTabIndex) {
      jumpToTabSafe(mapNavPage(tabsController.index));
    }
  }

  /// After profile save, sync local doctor into HomeCubit and land on Profile.
  /// When [emailChanged] is true, mark email as unverified so the profile
  /// banner shows the new address as not verified.
  /// When [userTypeChanged] is true, refresh home (nav + dashboard data).
  Future<void> applyProfileUpdateAndOpenProfile({
    bool emailChanged = false,
    bool userTypeChanged = false,
  }) async {
    // Capture nav mode before local doctor reload — user_type may flip
    // between normal (3 tabs) and medical_statistics (4 tabs).
    final wasHidingClinical = hideClinicalTabs;

    await getDoctorDataFromLocal(emitState: false);
    final type = currentDoctorModel.userType;
    if (type != null && type.isNotEmpty) {
      homeDataModel = homeDataModel.copyWith(userType: type);
    }
    if (emailChanged) {
      accountVerification = false;
      homeDataModel = homeDataModel.copyWith(verified: false);
      currentDoctorModel = currentDoctorModel.copyWith(emailVerifiedAt: null);
    }

    final nowHidingClinical = hideClinicalTabs;
    final targetProfile = profileTabIndex;
    // Expanding normal → clinical: clamp index before the bar gains tabs.
    // Shrinking clinical → normal: jump to profile on the new tab set.
    final expandingNav = wasHidingClinical && !nowHidingClinical;
    if (expandingNav) {
      const normalMaxIndex = 3;
      if (tabsController.index > normalMaxIndex) {
        tabsController.jumpToTab(normalMaxIndex);
      }
    } else {
      jumpToTabSafe(targetProfile);
    }

    if (isClosed) return;
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => HomeState.loaded(
        homeDataModel,
        currentDoctorModel,
        value.dotsPosition,
        tabsController.index.clamp(0, _maxTabIndex),
        value.isUploadingSyndicateCard,
        value.isUploadedSyndicateCard,
        '',
        checkUpdateMessageCounter,
        value.isUserBlocked,
        value.changesCounter + 1,
      ),
      loading: (_) => HomeState.loading(
        tabsController.index.clamp(0, _maxTabIndex),
      ),
    ));

    void finishAfterNavReady() {
      if (isClosed) return;
      if (expandingNav) {
        jumpToTabSafe(targetProfile);
      }
      if (userTypeChanged) {
        // Reload /user/me + /homeNew (skipped for normal) so Home/Patients
        // match the new user_type.
        getHome();
      }
    }

    if (expandingNav || userTypeChanged) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        finishAfterNavReady();
      });
    }
  }

  /// Bumped when home "Add outcomes → View all" should open Patients tab
  /// with My patients filtered: final submit Yes + outcome No.
  final ValueNotifier<int> withoutOutcomeFilterSignal = ValueNotifier(0);

  /// Bumped when home "Resume drafts → View all" should open Patients tab
  /// with My patients filtered: final submit No (unfinished / drafts).
  final ValueNotifier<int> draftsFilterSignal = ValueNotifier(0);

  /// The side menu asked for the Marked tab of Patients (true) or for the
  /// page itself (false); null once the page has seen it.
  final ValueNotifier<bool?> markedTabSignal = ValueNotifier(null);
  final GetHomeUsecase _getHomeUsecase;
  final UploadSyndicateCardUsecase _uploadSyndicateCardUsecase;
  final SignOutUsecase _signOutUsecase;
  final GetRolePermissionsUsecase _getRolePermissionsUsecase;
  final GetUserMeUsecase _getUserMeUsecase;
  DoctorModel currentDoctorModel = const DoctorModel();
  int dotsPosition = 0;

  /// After `/user/me` 401 sign-out, stop leftover [getHome] work / Community push.
  bool _endedByUnauth = false;

  /// Prevents Dio + cubit both running a full session clear / cubit reset.
  bool _signingOutUnauthInFlight = false;
  bool? accountVerification;
  String? doctorPatientCount;
  String? doctorScore;

  int _parseCount(String? raw) => int.tryParse((raw ?? '').trim()) ?? 0;

  /// Profile "Patients" tile: the doctor's own patients, the same number as
  /// on Home and the Patients page. Marked ones have their own count, and
  /// adding them counted a marked own patient twice.
  String get myPatientsCount =>
      _parseCount(doctorPatientCount ?? homeDataModel.doctorPatientCount)
          .toString();

  void adjustMarkedPatientsCount(int delta) {
    if (delta == 0) return;
    final current = _parseCount(homeDataModel.markedPatientsCount);
    final next = (current + delta).clamp(0, 1 << 30);
    homeDataModel = homeDataModel.copyWith(
      markedPatientsCount: next.toString(),
    );
    refreshScreenOnly();
  }

  void adjustSavedPostsCount(int delta) {
    if (delta == 0) return;
    final current = _parseCount(homeDataModel.savedPosts);
    final next = (current + delta).clamp(0, 1 << 30);
    homeDataModel = homeDataModel.copyWith(
      savedPosts: next.toString(),
    );
    refreshScreenOnly();
  }

  void adjustOwnPostsCount(int delta) {
    if (delta == 0) return;
    final current = _parseCount(homeDataModel.postsCount);
    final next = (current + delta).clamp(0, 1 << 30);
    homeDataModel = homeDataModel.copyWith(
      postsCount: next.toString(),
    );
    refreshScreenOnly();
  }

  bool isUnreadNotification = false;
  String isSyndicateCardRequired = '';
  String currentDoctorRole = '';
  String currentUserVersion = '';
  String currentUserBuildNumber = '';
  bool getCurrentUserVersion = false;

  HomeModelResponse homeDataModel = const HomeModelResponse(
    data: HomeDataModelResponse(
      allPatients: [],
      currentPatients: [],
      topDoctors: [],
      pendingSyndicateCard: [],
      posts: [],
    ),
  );

  final GlobalKey addPatientKey = GlobalKey();
  final GlobalKey topDoctorKey = GlobalKey();
  final GlobalKey yourPatientKey = GlobalKey();

  refreshScreenOnly() {
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => HomeState.loaded(
        homeDataModel,
        value.currentDoctorModel,
        value.dotsPosition,
        value.homeIndex,
        value.isUploadingSyndicateCard,
        value.isUploadedSyndicateCard,
        '',
        checkUpdateMessageCounter,
        value.isUserBlocked,
        value.changesCounter + 1,
      ),
    ));
  }

  removeDoctorInDoctorsActivation(String doctorId) async {
    if (homeDataModel.data == null ||
        homeDataModel.data!.pendingSyndicateCard == null) {
      debugPrint('No data or pendingSyndicateCard is null');
      return;
    }

    debugPrint(
        'Before removal: ${homeDataModel.data!.pendingSyndicateCard!.length}');
    debugPrint(
        'Doctors before removal: ${homeDataModel.data!.pendingSyndicateCard!.map((d) => d.id)}');

    // Filter out the doctor with the matching doctorId
    final updatedDoctorsActivation = homeDataModel.data!.pendingSyndicateCard!
        .where((doctor) => doctor.id.toString() != doctorId)
        .toList();

    debugPrint('After removal: ${updatedDoctorsActivation.length}');

    // Update homeDataModel with the new list of pendingSyndicateCard
    homeDataModel = homeDataModel.copyWith(
      data: homeDataModel.data!.copyWith(
        pendingSyndicateCard: updatedDoctorsActivation,
      ),
    );

    // Emit the updated state with the new homeDataModel
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) => HomeState.loaded(
          homeDataModel,
          value.currentDoctorModel,
          value.dotsPosition,
          tabsController.index,
          value.isUploadingSyndicateCard,
          value.isUploadedSyndicateCard,
          '',
          value.checkUpdateMessageCounter,
          value.isUserBlocked,
          value.changesCounter,
        ),
      ),
    );
  }

  bool shouldShowUpdateMessage = false;

  int checkUpdateMessageCounter = 0;

  getUpdateMessageStatusFromLocal() async {
    if (checkUpdateMessageCounter == 0) {
      shouldShowUpdateMessage =
          await AppUpdateMessageUtils.shouldShow(sl<AppPreferences>());
      checkUpdateMessageCounter++;
    }
  }

  /// Asked once Home has loaded: true one time, for a doctor who knew the
  /// app before this release. It counts as seen from then on, however it is
  /// closed.
  bool takeUpdateMessage() {
    if (!shouldShowUpdateMessage || hideClinicalTabs) return false;
    shouldShowUpdateMessage = false;
    unawaited(AppUpdateMessageUtils.markDismissed(sl<AppPreferences>()));
    return AppUpdateMessageUtils.isNewsFor(
      memberSince: homeDataModel.memberSince,
      patientCount: int.tryParse(homeDataModel.doctorPatientCount ?? ''),
    );
  }

  getDoctorDataFromLocal({bool emitState = true}) async {
    final localDoctor = await sl<AppPreferences>().getDoctorData();
    if (localDoctor == null) return;
    currentDoctorModel = localDoctor;
    unawaited(
      LocalProfileImageHelper.ensureCached(
        currentDoctorModel.image,
        userId: currentDoctorModel.id,
      ),
    );
    if (getCurrentUserVersion == false) {
      currentUserVersion = (await sl<AppPreferences>()
              .getString(AppLocalStrings.userAppVersion)) ??
          '';

      // Get build number from package info
      try {
        final packageInfo = await PackageInfo.fromPlatform();
        currentUserBuildNumber = packageInfo.buildNumber;
      } catch (e) {
        debugPrint('Failed to get build number: $e');
        currentUserBuildNumber = '';
      }

      getCurrentUserVersion = true;
    }

    if (!emitState || isClosed) return;

    // Safely emit state only if the Cubit is not closed
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => HomeState.loaded(
        value.homeData,
        currentDoctorModel,
        dotsPosition,
        value.homeIndex,
        value.isUploadingSyndicateCard,
        value.isUploadedSyndicateCard,
        '',
        checkUpdateMessageCounter,
        value.isUserBlocked,
        value.changesCounter + 1,
      ),
    ));
  }

  int changesCounter = 0;

  /// Bumped when a patient was added, deleted or left, so the open lists read
  /// themselves again.
  final ValueNotifier<int> patientsSignal = ValueNotifier(0);

  /// The doctor's patients are not what Home, the menu and the lists show.
  void patientsChanged() {
    if (isClosed) return;
    patientsSignal.value++;
    unawaited(getHome(showLoading: false));
  }

  /// Floating bottom nav slides away while Community feed is scrolling down.
  final ValueNotifier<bool> hideFloatingNavBar = ValueNotifier(false);

  void setHideFloatingNavBar(bool hide) {
    if (hideFloatingNavBar.value == hide) return;
    hideFloatingNavBar.value = hide;
  }

  /// Bumped when Community nav is tapped while already on Community so Feeds
  /// can scroll to top.
  final ValueNotifier<int> communityFeedsScrollToTopSignal = ValueNotifier(0);

  /// A tab of Community to show, from an address; null once it is shown.
  final ValueNotifier<int?> communityTabSignal = ValueNotifier(null);

  /// What the browser's address bar shows for the open tab of home.
  String get tabAddress {
    final index = tabsController.index;
    if (index == communityTabIndex) return AppRoutes.community;
    if (index == inboxTabIndex) return AppRoutes.inbox;
    if (index == notificationsTabIndex) return AppRoutes.notification;
    if (index == profileTabIndex) return AppRoutes.profile;
    if (index == patientsTabIndex) return AppRoutes.patients;
    return AppRoutes.home;
  }

  void requestCommunityFeedsScrollToTop() {
    communityFeedsScrollToTopSignal.value++;
  }

  hideHomeHeader(int tabIndex) {
    if (isClosed) return;
    // Leaving a tab should always restore the floating nav.
    setHideFloatingNavBar(false);
    final safeIndex = tabIndex.clamp(0, _maxTabIndex);
    if (tabIndex == 0) {
      resetHomeTabScrollToTop();
    }
    emit(state.maybeMap(
      orElse: () => state,
      loading: (value) => HomeState.loading(safeIndex),
      loaded: (value) => HomeState.loaded(
        value.homeData,
        value.currentDoctorModel,
        value.dotsPosition,
        safeIndex,
        value.isUploadingSyndicateCard,
        value.isUploadedSyndicateCard,
        '',
        checkUpdateMessageCounter,
        value.isUserBlocked,
        value.changesCounter,
      ),
    ));
  }

  /// Patients tab + My patients + pending-outcome filter API.
  void openMyPatientsWithoutOutcome() {
    if (hideClinicalTabs) return;
    jumpToPatientsTab();
    withoutOutcomeFilterSignal.value++;
  }

  /// Patients tab + My patients + drafts filter (final submit = No).
  void openMyPatientsDrafts() {
    if (hideClinicalTabs) return;
    jumpToPatientsTab();
    draftsFilterSignal.value++;
  }

  void changeDotsPositions() {
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) => HomeState.loaded(
          value.homeData,
          value.currentDoctorModel,
          dotsPosition, // Update dotsPosition
          tabsController.index,
          value.isUploadingSyndicateCard,
          value.isUploadedSyndicateCard,
          '',
          checkUpdateMessageCounter,
          false, value.changesCounter,
        ),
      ),
    );
  }

  DateTime? _homeReadAt;
  bool _homeWasRead = false;
  bool _accountWasRead = false;

  /// Why Home has nothing to show yet: it never loaded for this doctor. Null
  /// once it did; a later failure keeps the last numbers.
  String? homeProblem;

  /// The account was never read either, so nothing may be said about its
  /// e-mail or card.
  bool accountUnknown = false;

  void _forgetReads() {
    _homeWasRead = false;
    _accountWasRead = false;
    _homeReadAt = null;
    _accountReadAt = null;
    homeProblem = null;
    accountUnknown = false;
  }

  /// Back on Home from another page: what waits there may be done by now, so
  /// it is read again without the grey placeholders, once a minute at most.
  void refreshOnReturn() {
    final readAt = _homeReadAt;
    if (isClosed || readAt == null) return;
    if (DateTime.now().difference(readAt) < const Duration(minutes: 1)) return;
    _homeReadAt = DateTime.now();
    unawaited(getHome(showLoading: false));
  }

  Future<void> getHome({bool showLoading = true}) async {
    if (isClosed) return;

    dotsPosition = 0;

    // Resolve user_type before emitting loading so normal users never see
    // Home / Patients tabs during the skeleton state.
    await getDoctorDataFromLocal(emitState: false);

    final alreadyLoaded = state.maybeWhen(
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
    );

    // Skeleton on every fetch (first load + pull-to-refresh).
    if (!alreadyLoaded || showLoading) {
      prepareHomeTabScrollForReload();
      // Don't force Community on reload — only clamp out-of-range indices
      // (e.g. profile was 4 before switching to the 3-tab normal nav).
      clampTabIndexToCurrentNav();
      emit(HomeState.loading(tabsController.index.clamp(0, _maxTabIndex)));
    }

    unawaited(
      PatientVersionAtStart.askAgain().then((otherScreens) {
        if (otherScreens && !isClosed) refreshScreenOnly();
      }),
    );

    try {
      await getUpdateMessageStatusFromLocal();

      // Side by side with /user/me; its answer is still applied after it.
      // Normal users have no dashboard.
      final early = hideClinicalTabs
          ? null
          : _getHomeUsecase.execute(NoParams());
      // Dropped when the account turns out to be signed out or a normal user.
      early?.ignore();

      // Always refresh account state via /user/me (works for normal + clinical,
      // and still works when the account is blocked).
      final meOk = await _fetchAndApplyUserMe();
      _accountWasRead = _accountWasRead || meOk;
      accountUnknown = !_accountWasRead;
      if (isClosed || _endedByUnauth) return;

      // Normal users never open Home — skip the heavy /homeNew dashboard call.
      if (hideClinicalTabs) {
        if (meOk) {
          _emitLoaded(homeData: homeDataModel);
        } else if (alreadyLoaded) {
          _emitLoaded(
            homeData: homeDataModel,
            message: 'Could not refresh account',
          );
        } else {
          emit(const HomeState.error('Could not load account'));
        }
        return;
      }

      final result = await (early ?? _getHomeUsecase.execute(NoParams()));

      await result.fold<Future<void>>(
        (l) async {
          if (isClosed) return;
          if (!_homeWasRead) homeProblem = l.message;
          // Keep previous dashboard visible on refresh failure.
          // If /user/me already succeeded, still emit loaded for clinical shell.
          if (alreadyLoaded || meOk) {
            _emitLoaded(
              homeData: homeDataModel,
              message: l.message,
            );
          } else {
            emit(HomeState.error(l.message));
          }
        },
        (homeData) async {
          if (isClosed) return;
          _homeWasRead = true;
          dashboardReads++;
          homeProblem = null;

          final unreadRaw = homeData.unreadCount;
          isUnreadNotification =
              unreadRaw != null && (num.tryParse(unreadRaw)?.toInt() ?? 0) > 0;
          doctorPatientCount = homeData.doctorPatientCount?.toString();
          doctorScore = homeData.scoreValue?.toString();
          isSyndicateCardRequired =
              homeData.isSyndicateCardRequired?.toString() ??
                  isSyndicateCardRequired;
          currentDoctorRole = homeData.role?.toString() ?? currentDoctorRole;
          // Keep account fields from /user/me when home omits them; prefer home
          // for dashboard `data` and any non-null account overrides.
          // Never resurrect verified after a local email change cleared
          // emailVerifiedAt.
          final localEmailVerifiedAt =
              currentDoctorModel.emailVerifiedAt?.trim();
          final hasLocalEmailVerifiedAt =
              localEmailVerifiedAt != null && localEmailVerifiedAt.isNotEmpty;
          final mergedVerified = hasLocalEmailVerifiedAt
              ? (homeData.verified ?? homeDataModel.verified)
              : false;
          accountVerification = mergedVerified ?? accountVerification;
          homeDataModel = homeDataModel.copyWith(
            value: homeData.value ?? homeDataModel.value,
            verified: mergedVerified,
            unreadCount: homeData.unreadCount ?? homeDataModel.unreadCount,
            isSyndicateCardRequired: homeData.isSyndicateCardRequired ??
                homeDataModel.isSyndicateCardRequired,
            appUpdateMessage:
                homeData.appUpdateMessage ?? homeDataModel.appUpdateMessage,
            doctorPatientCount:
                homeData.doctorPatientCount ?? homeDataModel.doctorPatientCount,
            allPatientCount:
                homeData.allPatientCount ?? homeDataModel.allPatientCount,
            scoreValue: homeData.scoreValue ?? homeDataModel.scoreValue,
            role: homeData.role ?? homeDataModel.role,
            userType: homeData.userType ?? homeDataModel.userType,
            permissionsChanged:
                homeData.permissionsChanged ?? homeDataModel.permissionsChanged,
            isUserBlocked:
                homeData.isUserBlocked ?? homeDataModel.isUserBlocked,
            postsCount: homeData.postsCount ?? homeDataModel.postsCount,
            savedPosts: homeData.savedPosts ?? homeDataModel.savedPosts,
            markedPatientsCount: homeData.markedPatientsCount ??
                homeDataModel.markedPatientsCount,
            pendingOutcomeCount: homeData.pendingOutcomeCount ??
                homeDataModel.pendingOutcomeCount,
            draftCount: homeData.draftCount ?? homeDataModel.draftCount,
            researchInsights:
                homeData.researchInsights ?? homeDataModel.researchInsights,
            limited: homeData.limited ?? homeDataModel.limited,
            dataAssistant:
                homeData.dataAssistant ?? homeDataModel.dataAssistant,
            // What Home says now counts, also when it says nothing: an
            // alert that was dealt with must go.
            criticalCases: homeData.criticalCases,
            followUpDueCount: homeData.followUpDueCount,
            pendingConsultationCount: homeData.pendingConsultationCount,
            data: homeData.data ?? homeDataModel.data,
          );
          _homeReadAt = DateTime.now();

          if (homeData.userType != null && homeData.userType!.isNotEmpty) {
            final localDoctor = await sl<AppPreferences>().getDoctorData();
            if (localDoctor != null &&
                localDoctor.userType != homeData.userType) {
              final updatedDoctor =
                  localDoctor.copyWith(userType: homeData.userType);
              await sl<AppPreferences>().setDoctorData(updatedDoctor);
              currentDoctorModel = updatedDoctor;
            }
          }


          final permissionsJson =
              await sl<AppPreferences>().getString(AppLocalStrings.permissions);
          final hasNoPermissions =
              permissionsJson == null || permissionsJson.isEmpty;
          if (hasNoPermissions || homeData.permissionsChanged == true) {
            await _updatePermissions();
          }

          if (!isClosed) {
            _emitLoaded(homeData: homeDataModel);
          }
        },
      );
    } catch (e, st) {
      debugPrint('getHome failed: $e\n$st');
      if (isClosed) return;
      if (!_homeWasRead) homeProblem = AppStrings.defaultError;
      if (alreadyLoaded) {
        _emitLoaded(homeData: homeDataModel);
      } else {
        emit(const HomeState.error('Could not load account'));
      }
    }

    // Only redirect once when home cannot be accessed — not on every refresh.
    // Normal users already live on Community inside this shell — don't push.
    // Never push Community after an auth expiry (permissions are cleared, so
    // accessHome is false and this would open Community on top of Sign In).
    if (!alreadyLoaded && !hideClinicalTabs && !_endedByUnauth) {
      final token =
          await sl<AppPreferences>().getString(AppLocalStrings.keyToken);
      if (token == null || token.isEmpty) return;

      final hasAccessHome =
          await PermissionHelper.hasPermission(AppPermissions.accessHome);
      if (!hasAccessHome) {
        final context = navigatorKey.currentContext;
        final currentName =
            context != null ? ModalRoute.of(context)?.settings.name : null;
        if (currentName == AppRoutes.signIn) return;

        navigatorKey.currentState?.pushNamed(
          AppRoutes.community,
          arguments: AppRoutesArgs.communityRouteArgs(
            homeDataModel: homeDataModel,
            currentDoctorModel: currentDoctorModel,
            initialTab: 0,
          ),
        );
      }
    }
  }

  /// Lightweight account refresh — no home skeleton. Asks the server at once:
  /// something about the account was just changed.
  Future<void> refreshAccountState() async {
    if (isClosed) return;
    await getDoctorDataFromLocal(emitState: false);
    final ok = await _fetchAndApplyUserMe();
    if (isClosed || _endedByUnauth) return;
    if (ok) {
      _emitLoaded(homeData: homeDataModel);
    }
  }

  DateTime? _accountReadAt;
  bool _readingAccount = false;

  /// [refreshAccountState] for a return to the app or to the Home tab: once a
  /// minute at most, like [refreshOnReturn], and never two together.
  Future<void> refreshAccountOnReturn() async {
    final readAt = _accountReadAt;
    if (_readingAccount ||
        (readAt != null &&
            DateTime.now().difference(readAt) < const Duration(minutes: 1))) {
      return;
    }
    await refreshAccountState();
  }

  /// How many times the dashboard itself was read: what on Home reads its own
  /// data goes by this, not by every new number of the account.
  int dashboardReads = 0;

  /// Applies `/user/me` into [homeDataModel] / local doctor / permissions.
  /// Returns `true` on success.
  Future<bool> _fetchAndApplyUserMe() async {
    _readingAccount = true;
    final Either<Failure, UserMeResponse> result;
    try {
      result = await _getUserMeUsecase.execute(NoParams());
    } finally {
      _readingAccount = false;
    }
    return await result.fold<Future<bool>>(
      (l) async {
        debugPrint('getUserMe failed: ${l.message}');
        if (_isUnauthenticatedFailure(l)) {
          // Clears session + navigates once (Dio may also call this).
          await signOutForUnUnauthenticated(ended: true);
        }
        return false;
      },
      (me) async {
        if (isClosed) return false;
        _endedByUnauth = false;
        _accountReadAt = DateTime.now();
        await _applyUserMe(me);
        return true;
      },
    );
  }

  bool _isUnauthenticatedFailure(Failure failure) {
    if (failure.code == ResponseCode.unauthorized) return true;
    final message = failure.message.toLowerCase();
    return message.contains('authentication required') ||
        message.contains('unauthenticated') ||
        message.contains('unauthorized');
  }

  Future<void> _applyUserMe(UserMeResponse me) async {
    final unreadRaw = me.unreadCount;
    isUnreadNotification =
        unreadRaw != null && (num.tryParse(unreadRaw)?.toInt() ?? 0) > 0;
    doctorPatientCount =
        me.doctorPatientCount?.toString() ?? doctorPatientCount;
    doctorScore = me.scoreValue?.toString() ?? doctorScore;
    isSyndicateCardRequired =
        me.isSyndicateCardRequired?.toString() ?? isSyndicateCardRequired;
    currentDoctorRole = me.role?.toString() ?? currentDoctorRole;

    // Sync profile + user_type into local doctor storage.
    final localDoctor =
        await sl<AppPreferences>().getDoctorData() ?? currentDoctorModel;
    final profile = me.profile;

    // Prefer API `email_verified_at` when profile is present (null = unverified).
    // Do not fall back to a stale local timestamp after an email change.
    final resolvedEmailVerifiedAt =
        profile != null ? profile.emailVerifiedAt : localDoctor.emailVerifiedAt;
    final hasEmailVerifiedAt = resolvedEmailVerifiedAt != null &&
        resolvedEmailVerifiedAt.trim().isNotEmpty;
    final resolvedVerified =
        hasEmailVerifiedAt ? (me.verified ?? homeDataModel.verified) : false;
    accountVerification = resolvedVerified ?? accountVerification;

    homeDataModel = homeDataModel.copyWith(
      value: me.value ?? homeDataModel.value,
      verified: resolvedVerified,
      unreadCount: me.unreadCount ?? homeDataModel.unreadCount,
      isSyndicateCardRequired:
          me.isSyndicateCardRequired ?? homeDataModel.isSyndicateCardRequired,
      appUpdateMessage: me.appUpdateMessage ?? homeDataModel.appUpdateMessage,
      doctorPatientCount:
          me.doctorPatientCount ?? homeDataModel.doctorPatientCount,
      allPatientCount: me.allPatientCount ?? homeDataModel.allPatientCount,
      scoreValue: me.scoreValue ?? homeDataModel.scoreValue,
      role: me.role ?? homeDataModel.role,
      userType: me.userType ?? homeDataModel.userType,
      // Null once a new card is sent, so not kept from before.
      syndicateCardRejectionReason: me.syndicateCardRejectionReason,
      memberSince: me.memberSince ?? homeDataModel.memberSince,
      permissionsChanged:
          me.permissionsChanged ?? homeDataModel.permissionsChanged,
      isUserBlocked: me.isUserBlocked ?? homeDataModel.isUserBlocked,
      postsCount: me.postsCount ?? homeDataModel.postsCount,
      savedPosts: me.savedPostsCount ?? homeDataModel.savedPosts,
      markedPatientsCount:
          me.markedPatientCount ?? homeDataModel.markedPatientsCount,
    );

    DoctorModel updatedDoctor = localDoctor;
    if (profile != null) {
      updatedDoctor = localDoctor.copyWith(
        id: profile.id ?? localDoctor.id,
        firstName: profile.name ?? localDoctor.firstName,
        lastName: profile.lname ?? localDoctor.lastName,
        email: profile.email ?? localDoctor.email,
        image: profile.image ?? profile.avatar ?? localDoctor.image,
        age: profile.age ?? localDoctor.age,
        gender: profile.gender ?? localDoctor.gender,
        phone: profile.phone ?? localDoctor.phone,
        specialty: profile.specialty ?? localDoctor.specialty,
        workingplace: profile.workingplace ?? localDoctor.workingplace,
        job: profile.job ?? localDoctor.job,
        highestdegree: profile.highestdegree ?? localDoctor.highestdegree,
        registrationNumber:
            profile.registrationNumber ?? localDoctor.registrationNumber,
        syndicateCard: profile.syndicateCard ?? localDoctor.syndicateCard,
        emailVerifiedAt: resolvedEmailVerifiedAt,
        phoneVerifiedAt: profile.phoneVerifiedAt ?? localDoctor.phoneVerifiedAt,
        userType: me.userType ?? localDoctor.userType,
        isSyndicateCardRequired:
            me.isSyndicateCardRequired ?? localDoctor.isSyndicateCardRequired,
      );
    } else if (me.userType != null &&
        me.userType!.isNotEmpty &&
        me.userType != localDoctor.userType) {
      updatedDoctor = localDoctor.copyWith(userType: me.userType);
    }

    if (updatedDoctor != localDoctor ||
        updatedDoctor.userType != currentDoctorModel.userType) {
      await sl<AppPreferences>().setDoctorData(updatedDoctor);
      currentDoctorModel = updatedDoctor;
    } else {
      currentDoctorModel = updatedDoctor;
    }


    // Seed permissions from /user/me when local cache is empty.
    final permissionsJson =
        await sl<AppPreferences>().getString(AppLocalStrings.permissions);
    final hasNoPermissions = permissionsJson == null || permissionsJson.isEmpty;
    if (hasNoPermissions &&
        me.permissions != null &&
        me.permissions!.isNotEmpty) {
      await sl<AppPreferences>().setData(
        AppLocalStrings.permissions,
        jsonEncode(me.permissions!),
      );
      await PermissionHelper.refreshPermissions();
    }

    // Flag is reported but never cleared by /user/me — role-permissions clears it.
    if (hasNoPermissions || me.permissionsChanged == true) {
      await _updatePermissions();
    }

    // Nav length may change when user_type flips — keep controller in range.
    clampTabIndexToCurrentNav();
  }

  void _emitLoaded({
    required HomeModelResponse homeData,
    String message = '',
  }) {
    changesCounter += 1;
    resetHomeTabScrollToTop();
    emit(
      HomeState.loaded(
        homeData,
        currentDoctorModel,
        dotsPosition,
        tabsController.index,
        false,
        false,
        message,
        checkUpdateMessageCounter,
        homeData.isUserBlocked == true,
        changesCounter,
      ),
    );
  }

  /// Sends the picture of the syndicate card; answers what went wrong, or
  /// null when it arrived. The pages show it as waiting from then on.
  Future<String?> sendSyndicateCard(File picture) async {
    _emitCardState(uploading: true);
    final result = await _uploadSyndicateCardUsecase.execute(picture);
    if (isClosed) return null;
    return result.fold(
      (failure) {
        _emitCardState(uploading: false);
        return failure.message;
      },
      (_) async {
        // Kept here too: Profile and the pages opened later read it from it.
        homeDataModel = homeDataModel.copyWith(
          isSyndicateCardRequired: VerificationBySyndicateCard.Pending.name,
          syndicateCardRejectionReason: null,
        );
        isSyndicateCardRequired = homeDataModel.isSyndicateCardRequired!;
        _emitCardState(uploading: false);
        // Brings the address of the picture that was sent.
        unawaited(refreshAccountState());
        return null;
      },
    );
  }

  void _emitCardState({required bool uploading}) => emit(
    state.maybeMap(
      orElse: () => state,
      loaded: (value) => HomeState.loaded(
        homeDataModel,
        value.currentDoctorModel,
        value.dotsPosition,
        value.homeIndex,
        uploading,
        false,
        '',
        value.checkUpdateMessageCounter,
        value.isUserBlocked,
        value.changesCounter + 1,
      ),
    ),
  );

  /// [onPurpose] false: the session ended by itself, so answers the doctor had
  /// not saved stay on the device for them.
  Future<void> signOut({bool onPurpose = true}) async {
    final isBlockedAccount = state.maybeWhen(
      loaded: (
        homeData,
        _,
        __,
        ___,
        ____,
        _____,
        ______,
        _______,
        ________,
        _________,
      ) =>
          homeData.isUserBlocked == true,
      orElse: () => false,
    );

    // Blocked accounts often get 403 on /logout — skip the call and
    // clear the local session so sign-in does not keep firing auth errors.
    if (!isBlockedAccount) {
      await signOutOnServer(_signOutUsecase);
    }

    await _clearSignedInSession(onPurpose: onPurpose);

    _forgetReads();
    // Drop stale home payload (e.g. isUserBlocked: true) from this singleton
    // cubit so the next login does not reopen the blocked dialog.
    currentDoctorModel = const DoctorModel();
    homeDataModel = const HomeModelResponse(
      data: HomeDataModelResponse(
        allPatients: [],
        currentPatients: [],
        topDoctors: [],
        pendingSyndicateCard: [],
        posts: [],
      ),
    );
    accountVerification = null;
    isSyndicateCardRequired = '';
    currentDoctorRole = '';
    isUnreadNotification = false;
    emit(const HomeState.initial());

    navigatorKey.currentState?.pushNamedAndRemoveUntil(
      AppRoutes.signIn,
      (route) => false,
    );
  }

  Future<void> _clearSignedInSession({bool onPurpose = false}) async {
    if (onPurpose) {
      await DoctorLeftovers.clearDrafts();
      await DoctorLeftovers.clearPendingLinks();
    }
    await clearChatSessionOnSignOut();
    await sl<AppPreferences>().removeDoctorData();
    await sl<AppPreferences>().removeData(AppLocalStrings.permissions);
    PermissionHelper.clearCache();
    try {
      await LocalProfileImageHelper.clear();
    } catch (_) {}
    // Drop singleton community/groups caches so the next account never sees
    // the previous user's "Your groups" / discover lists.
    try {
      resetCommunitySessionCubits();
    } catch (e) {
      debugPrint('resetCommunitySessionCubits failed: $e');
    }
    unawaited(clearNetworkImages());
  }

  /// Clears this session and opens Sign in. [ended]: the server ended it
  /// while the doctor was using the app, so the sign-in screen says why.
  Future<void> signOutForUnUnauthenticated({bool ended = false}) async {
    if (_signingOutUnauthInFlight) return;
    _signingOutUnauthInFlight = true;
    _endedByUnauth = true;
    try {
      await _clearSignedInSession();
      _forgetReads();
      currentDoctorModel = const DoctorModel();
      homeDataModel = const HomeModelResponse(
        data: HomeDataModelResponse(
          allPatients: [],
          currentPatients: [],
          topDoctors: [],
          pendingSyndicateCard: [],
          posts: [],
        ),
      );
      accountVerification = null;
      isSyndicateCardRequired = '';
      currentDoctorRole = '';
      isUnreadNotification = false;
      emit(const HomeState.initial());

      // Single navigation entry — Dio interceptor must not also push Sign In.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final nav = navigatorKey.currentState;
        if (nav == null) return;
        final context = navigatorKey.currentContext;
        final currentName =
            context != null ? ModalRoute.of(context)?.settings.name : null;
        if (currentName == AppRoutes.signIn) return;
        nav.pushNamedAndRemoveUntil(AppRoutes.signIn, (route) => false);
      });
      if (ended) _sayThatSignInEnded();
    } finally {
      // Allow a later login's getHome / another expiry after re-auth.
      Future<void>.delayed(const Duration(seconds: 2), () {
        _signingOutUnauthInFlight = false;
      });
    }
  }

  void _sayThatSignInEnded() {
    // Over the sign-in screen, which opens on the next frame.
    Future<void>.delayed(const Duration(milliseconds: 600), () {
      final context = navigatorKey.currentContext;
      if (context == null || !context.mounted) return;
      customSnackBar(
        context: context,
        message: context.tr('Your sign-in has ended. Sign in again.'),
      );
    });
  }

  /// The number of unread notices, after the doctor opened some of them.
  void setUnreadNotifications(int count) {
    if (homeDataModel.unreadCount == '$count') return;
    isUnreadNotification = count > 0;
    homeDataModel = homeDataModel.copyWith(unreadCount: '$count');
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) => HomeState.loaded(
          homeDataModel,
          value.currentDoctorModel,
          value.dotsPosition,
          tabsController.index,
          value.isUploadingSyndicateCard,
          value.isUploadedSyndicateCard,
          '',
          checkUpdateMessageCounter,
          value.isUserBlocked,
          value.changesCounter,
        ),
      ),
    );
  }

  Future<void> _updatePermissions() async {
    final result = await _getRolePermissionsUsecase.execute(NoParams());

    await result.fold<Future<void>>(
      (l) async {
        debugPrint('Error updating permissions: ${l.message}');
      },
      (response) async {
        // Save permissions to local storage
        if (response.permissions != null && response.permissions!.isNotEmpty) {
          final permissionsJson = jsonEncode(response.permissions!);
          await sl<AppPreferences>()
              .setData(AppLocalStrings.permissions, permissionsJson);
          // Refresh permission cache
          await PermissionHelper.refreshPermissions();
          debugPrint('Permissions updated successfully');
        }
      },
    );
  }
}
