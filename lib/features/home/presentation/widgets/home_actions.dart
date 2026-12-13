import 'package:egy_akin/app/shared/functions/blocked_dialog.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';

import '../../../../exports.dart';

/// Home actions shared by the phone home tab and the desktop sidebar, so both
/// run the same checks and open the same pages.
abstract final class HomeActions {
  static int parseHomeInt(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 0;
    return num.tryParse(raw.trim())?.toInt() ?? 0;
  }

  /// Opens Add patient after the syndicate card, permission, blocked and
  /// email-verification checks. [context] must be under the app navigator.
  static void openAddPatient({
    required BuildContext context,
    required HomeCubit homeCubit,
    required DoctorModel currentDoctorModel,
    required HomeModelResponse homeData,
  }) {
    if (!isVerifiedUser(homeData.isSyndicateCardRequired)) {
      return;
    }
    if (!PermissionHelper.canPermission(AppPermissions.addPatientInHome)) {
      return;
    }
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
      showCustomDialog(
        context: context,
        title: context.tr(AppStrings.emailVerification),
        description: context.tr(
          AppStrings.youMustVerifyYourEmailAddressToEnjoyAllFeatures,
        ),
        noColoredButtonOnTap: () => Navigator.of(context).pop(),
        coloredButtonText: context.tr(AppStrings.verify),
        noColoredButtonText: context.tr(AppStrings.cancel),
        coloredButtonOnTap: () {
          Navigator.of(context).pop();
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
      arguments: AppRoutesArgs.addPatientRouteArgs(
        currentDoctorModel: homeCubit.currentDoctorModel,
        currentDoctorRole: homeData.role.toString(),
        currentDoctorPoints: parseHomeInt(homeData.scoreValue),
        homeDataModel: homeData,
      ),
    );
  }

  /// Opens the notifications page and clears the unread badge.
  static void openNotifications(HomeCubit cubit) {
    if (cubit.isUnreadNotification ||
        (int.tryParse(cubit.homeDataModel.unreadCount ?? '0') ?? 0) > 0) {
      cubit.removeNotificationCount();
    }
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

  static void openGfrCalculator(HomeModelResponse homeDataModel) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.gfrCalculator,
      arguments: AppRoutesArgs.gfrCalculatorRouteArgs(
        homeDataModel: homeDataModel,
      ),
    );
  }

  static void openConsultations({
    required HomeModelResponse homeDataModel,
    required DoctorModel currentDoctorModel,
  }) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.consultation,
      arguments: AppRoutesArgs.consultationRouteArgs(
        homeDataModel: homeDataModel,
        currentDoctorModel: currentDoctorModel,
        initialTab: 0,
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
