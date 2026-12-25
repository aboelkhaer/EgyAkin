import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/features/home/presentation/web_start_page_opener.dart';
import 'package:egy_akin/app/shared/functions/signed_in_account.dart';
import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/routes/route_layout.dart';
import 'package:egy_akin/app/shared/functions/blocked_dialog.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/features/email_verification/presentation/widgets/verify_email_dialog.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/utils/gfr_start.dart';
import 'package:egy_akin/features/v4_home/home_v4_navigation.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';
import 'package:egy_akin/features/home/presentation/widgets/start/syndicate_card_sheet.dart';
import 'package:egy_akin/features/web_tools/presentation/web_tool_screen.dart';

import '../../../../exports.dart';

/// Home actions shared by the phone home tab and the desktop sidebar, so both
/// run the same checks and open the same pages.
abstract final class HomeActions {
  static int parseHomeInt(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 0;
    return num.tryParse(raw.trim())?.toInt() ?? 0;
  }

  /// False with a message when the account may not add patients, so the
  /// button never does nothing.
  static bool canAddPatientOrExplain(BuildContext context) {
    if (signedInIsLimited()) {
      customSnackBar(
        context: context,
        message: context.tr(
          'Your account is limited now, so you can\'t add patients. Contact us for help.',
        ),
      );
      return false;
    }
    if (PermissionHelper.canPermission(AppPermissions.addPatientInHome)) {
      return true;
    }
    customSnackBar(
      context: context,
      message: context.tr(
        'Your account can\'t add patients. Ask the EGYAKIN team for access.',
      ),
    );
    return false;
  }

  /// The "+" of the phone's Home and Patients pages: a new patient for an
  /// account that sees patients, a post for a community account.
  static void openAdd({
    required BuildContext context,
    required HomeCubit homeCubit,
    required DoctorModel currentDoctorModel,
    required HomeModelResponse homeData,
  }) {
    if (!homeCubit.hideClinicalTabs) {
      openAddPatient(
        context: context,
        homeCubit: homeCubit,
        currentDoctorModel: currentDoctorModel,
        homeData: homeData,
      );
      return;
    }
    if (PermissionHelper.canPermission(AppPermissions.addPostInHome)) {
      navigatorKey.currentState?.pushNamed(
        AppRoutes.createPostInCommunity,
        arguments: AppRoutesArgs.createPostInCommunityRouteArgs(
          currentDoctorModel: currentDoctorModel,
          homeDataModel: homeData,
        ),
      );
    }
  }

  /// Opens Add patient, or what stands before it: the syndicate card, the
  /// permission, a blocked account, the e-mail. [context] must be under the
  /// app navigator.
  static void openAddPatient({
    required BuildContext context,
    required HomeCubit homeCubit,
    required DoctorModel currentDoctorModel,
    required HomeModelResponse homeData,
    String? initialIdType,
    String? initialId,
  }) {
    if (!isVerifiedUser(homeData.isSyndicateCardRequired)) {
      unawaited(
        showSyndicateCardSheet(
          from: context,
          why: 'You can add patients after your syndicate card is approved.',
        ),
      );
      return;
    }
    if (!canAddPatientOrExplain(context)) return;
    if (homeData.isUserBlocked == true) {
      showBlockedDialog(
        context: context,
        onDismissed: () {
          homeCubit.signOut();
          navigatorKey.currentState?.pushReplacementNamed(AppRoutes.signIn);
        },
      );
      return;
    }
    if (homeData.verified != true) {
      showVerifyEmailDialog(
        context: context,
        onVerify: () {
          navigatorKey.currentState?.pushNamed(
            AppRoutes.emailVerification,
            arguments: AppRoutesArgs.emailVerificationRouteArgs(
              currentDoctorModel: currentDoctorModel,
            ),
          );
        },
      );
      return;
    }

    navigatorKey.currentState?.pushNamed(
      AppRoutes.addPatient,
      arguments: {
        ...AppRoutesArgs.addPatientRouteArgs(
          currentDoctorModel: homeCubit.currentDoctorModel,
          currentDoctorRole: homeData.role.toString(),
          currentDoctorPoints: parseHomeInt(homeData.scoreValue),
          homeDataModel: homeData,
        ),
        // v4 Find patient → "New patient with this ID".
        if (initialId != null) 'initialId': initialId,
        if (initialIdType != null) 'initialIdType': initialIdType,
      },
    );
  }

  /// Pops back to home (if needed) then pushes [routeName], so desktop
  /// Community / Chats / Notifications open as full screens without stacking.
  static void openDesktopFullscreen({
    required String routeName,
    required Object arguments,
  }) {
    final navigator = navigatorKey.currentState;
    if (navigator == null) return;
    final shell = DesktopShellController.instance;
    if (shell.topPageName == routeName) return;
    if (shell.homeIsTopPage) {
      shell.forgetClosedPages();
    } else {
      shell.rememberOpenPages();
      navigator.popUntil(
        (route) => RouteLayout.nameOf(route) == AppRoutes.home,
      );
    }
    navigator.pushNamed(routeName, arguments: arguments);
    shell.holdBack(reopen);
  }

  /// The pages that a menu item closed, when the doctor goes back to them.
  static void reopen(List<String> addresses) {
    final context = navigatorKey.currentContext;
    if (context == null) return;
    for (final (i, address) in addresses.indexed) {
      final next = addresses.elementAtOrNull(i + 1);
      if (next != null && opensUnder(next, address)) continue;
      openWebAddress(context, resolveHomeCubit(), Uri.parse(address));
    }
  }

  /// Whether opening [address] also opens [page] under it: the comments of
  /// "/patient/12/comments" the file, a study My research.
  static bool opensUnder(String address, String page) {
    final under = switch (address) {
      _ when address.startsWith('/study/') => WebAddress.myResearch,
      _ when address.startsWith('/registry/') => WebAddress.myRegistries,
      _ => address.substring(0, address.lastIndexOf('/')),
    };
    return page.split('?').first == under;
  }

  /// Closes the pages over Home.
  static void goHome() => navigatorKey.currentState?.popUntil(
    (route) => RouteLayout.nameOf(route) == AppRoutes.home || route.isFirst,
  );

  /// The doctor's own patients, from a page that has nothing to show.
  static void goToPatients(HomeCubit cubit) {
    goHome();
    cubit.jumpToPatientsTab();
  }

  /// Community, from a page that has nothing to show.
  static void goToCommunity(HomeCubit cubit) {
    goHome();
    if (DesktopShellController.instance.showSidebar) {
      openCommunity(cubit);
    } else {
      cubit.jumpToCommunityTab();
    }
  }

  /// Desktop: Community as its own full-screen route (no sidebar).
  static void openCommunity(HomeCubit cubit, {int initialTab = 0}) {
    openDesktopFullscreen(
      routeName: AppRoutes.community,
      arguments: AppRoutesArgs.communityRouteArgs(
        homeDataModel: cubit.homeDataModel,
        currentDoctorModel: cubit.currentDoctorModel,
        initialTab: initialTab,
      ),
    );
  }

  /// Desktop: Chats / inbox as its own full-screen route (no sidebar).
  static void openInbox(HomeCubit cubit) {
    openDesktopFullscreen(
      routeName: AppRoutes.inbox,
      arguments: AppRoutesArgs.inboxRouteArgs(
        homeDataModel: cubit.homeDataModel,
        currentDoctorModel: cubit.currentDoctorModel,
      ),
    );
  }

  /// Opens the notifications page.
  /// Phone / narrow layout: always a normal push (bottom nav unchanged).
  static void openNotifications(HomeCubit cubit) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.notification,
      arguments: AppRoutesArgs.notificationRouteArgs(
        currentDoctorModel: cubit.currentDoctorModel,
        accountVerification: cubit.accountVerification ?? false,
        isSyndicateCardRequired: cubit.isSyndicateCardRequired,
        currentDoctorRole: cubit.currentDoctorRole,
        currentDoctorPoints: cubit.doctorScore == null
            ? 0
            : int.tryParse(cubit.doctorScore!) ?? 0,
        homeDataModel: cubit.homeDataModel,
      ),
    );
  }

  /// Desktop sidebar: Notifications as a replaced full-content route.
  static void openDesktopNotifications(HomeCubit cubit) {
    openDesktopFullscreen(
      routeName: AppRoutes.notification,
      arguments: AppRoutesArgs.notificationRouteArgs(
        currentDoctorModel: cubit.currentDoctorModel,
        accountVerification: cubit.accountVerification ?? false,
        isSyndicateCardRequired: cubit.isSyndicateCardRequired,
        currentDoctorRole: cubit.currentDoctorRole,
        currentDoctorPoints: cubit.doctorScore == null
            ? 0
            : int.tryParse(cubit.doctorScore!) ?? 0,
        homeDataModel: cubit.homeDataModel,
      ),
    );
  }

  /// Desktop sidebar: Patients as a full-content route next to the shell
  /// (same as Community / Chats / Profile — not a home-tab jump).
  static void openDesktopPatients(HomeCubit cubit, {bool marked = false}) {
    if (cubit.hideClinicalTabs) return;
    cubit.markedTabSignal.value = marked;
    openDesktopFullscreen(
      routeName: AppRoutes.patients,
      arguments: AppRoutesArgs.patientsRouteArgs(
        currentDoctorModel: cubit.currentDoctorModel,
        homeDataModel: cubit.homeDataModel,
      ),
    );
  }

  /// Desktop sidebar: Profile as a replaced full-content route (same as
  /// Community / Chats / Notifications — not a home-tab jump).
  static void openDesktopProfile(HomeCubit cubit) {
    openDesktopFullscreen(
      routeName: AppRoutes.profile,
      arguments: AppRoutesArgs.profileRouteArgs(
        currentDoctorModel: cubit.currentDoctorModel,
        homeDataModel: cubit.homeDataModel,
        accountVerification: cubit.accountVerification ?? false,
        isSyndicateCardRequired: cubit.isSyndicateCardRequired,
        currentDoctorRole: cubit.currentDoctorRole,
        currentDoctorPoints: cubit.doctorScore == null
            ? 0
            : int.tryParse(cubit.doctorScore!) ?? 0,
      ),
    );
  }

  /// Received consultations list (the home "View all").
  static void openReceivedConsultations({
    required HomeModelResponse homeDataModel,
    required DoctorModel currentDoctorModel,
  }) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.consultation,
      arguments: AppRoutesArgs.consultationRouteArgs(
        homeDataModel: homeDataModel,
        currentDoctorModel: currentDoctorModel,
        initialTab: 1, // Received
      ),
    );
  }

  /// A received consultation, where the doctor replies.
  static void openConsultationDetails({
    required GetCurrentDoctorConsultationModelResponse consult,
    required HomeModelResponse homeDataModel,
    required DoctorModel currentDoctorModel,
  }) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.consultationDetails,
      arguments: AppRoutesArgs.consultationDetailsRouteArgs(
        homeDataModel: homeDataModel,
        currentDoctorModel: currentDoctorModel,
        patientName: consult.patientName?.toString() ?? '',
        consultationId: consult.id?.toString() ?? '',
        isReceivedConsultation: true,
        isOpen: consult.isOpen ?? false,
      ),
    );
  }

  /// Opens search with the same arguments as the home search bar.
  static void openSearch({
    required DoctorModel currentDoctorModel,
    required HomeModelResponse homeDataModel,
  }) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.search,
      arguments: AppRoutesArgs.searchRouteArgs(
        currentDoctorModel: currentDoctorModel,
        verified: homeDataModel.verified ?? false,
        isSyndicateCardRequired: homeDataModel.isSyndicateCardRequired ?? '',
        currentDoctorRole: homeDataModel.role.toString(),
        currentDoctorPoints: parseHomeInt(homeDataModel.scoreValue),
        homeDataModel: homeDataModel,
      ),
    );
  }

  static void openGfrCalculator(
    HomeModelResponse homeDataModel, {
    GfrStart? start,
  }) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.gfrCalculator,
      arguments: AppRoutesArgs.gfrCalculatorRouteArgs(
        homeDataModel: homeDataModel,
        start: start,
      ),
    );
  }

  /// The one door to the calculators: the list of all of them on v4, the GFR
  /// calculator alone before it.
  static void openCalculators({
    required HomeCubit homeCubit,
    required DoctorModel currentDoctorModel,
    required HomeModelResponse homeDataModel,
  }) {
    if (!PatientApiSwitch.useV4) return openGfrCalculator(homeDataModel);
    HomeV4Navigation(
      homeCubit: homeCubit,
      doctor: currentDoctorModel,
      homeData: homeDataModel,
    ).openCalculators();
  }

  /// Starts on Received while a consultation waits for the doctor's answer.
  static void openConsultations({
    required HomeModelResponse homeDataModel,
    required DoctorModel currentDoctorModel,
  }) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.consultation,
      arguments: AppRoutesArgs.consultationRouteArgs(
        homeDataModel: homeDataModel,
        currentDoctorModel: currentDoctorModel,
        initialTab: (homeDataModel.pendingConsultationCount ?? 0) > 0 ? 1 : 0,
      ),
    );
  }

  /// Analytics opens in a new browser tab on web and in the in-app web view
  /// on phones.
  static void openAnalytics({
    required BuildContext context,
    required DoctorModel currentDoctorModel,
    required bool isDark,
  }) {
    // v4: the signed-in page, as the other web tools (P6 site tools).
    if (PatientApiSwitch.useV4) {
      unawaited(
        openWebTool(
          navigatorKey.currentContext ?? context,
          tool: 'analytics',
          title: context.tr(AppStrings.analytics),
        ),
      );
      return;
    }
    final url =
        '${ApiEndPoint.baseUrl}/analytics?user_id=${currentDoctorModel.id}&dark=${isDark ? 'true' : 'false'}';
    if (kIsWeb) {
      openInNewTab(url);
      return;
    }
    navigatorKey.currentState?.pushNamed(
      AppRoutes.webview,
      arguments: AppRoutesArgs.webViewRouteArgs(
        url: url,
        title: context.tr(AppStrings.analytics),
      ),
    );
  }

  static void openMarkedPatients({
    required DoctorModel currentDoctorModel,
    required HomeModelResponse homeDataModel,
  }) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.profilePatients,
      arguments: AppRoutesArgs.profilePatientsRouteArgs(
        doctorId: currentDoctorModel.id.toString(),
        currentDoctorModel: currentDoctorModel,
        accountVerification: homeDataModel.verified ?? false,
        isSyndicateCardRequired: homeDataModel.isSyndicateCardRequired
            .toString(),
        doctorFirstName: currentDoctorModel.firstName.toString(),
        currentDoctorRole: homeDataModel.role.toString(),
        currentDoctorPoints: int.tryParse(homeDataModel.scoreValue ?? '') ?? 0,
        homeDataModel: homeDataModel,
        initialShowMarked: true,
      ),
    );
  }
}
