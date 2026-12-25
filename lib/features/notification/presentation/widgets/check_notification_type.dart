import 'package:egy_akin/features/doctor_info_view/presentation/widgets/desktop/desktop_achievements.dart';
import 'package:egy_akin/features/notification/presentation/widgets/notification_category.dart';
import 'package:egy_akin/features/notification/presentation/widgets/notification_tile.dart';
import 'package:egy_akin/features/v4_case_team/presentation/case_requests_page.dart';
import 'package:egy_akin/app/utilities/open_website.dart';
import 'package:egy_akin/features/home/presentation/widgets/home_actions.dart';
import 'package:egy_akin/features/home/presentation/widgets/start/syndicate_card_sheet.dart';
import 'package:egy_akin/features/v4_home/home_v4_navigation.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';
import 'package:egy_akin/features/v4_research/data/my_research_api.dart';

import '../../../../exports.dart';

/// One notice: its picture, its text and the page it opens. Opening it marks
/// it as read. A notice that leads nowhere has no arrow.
class CheckNotificationType extends StatelessWidget {
  final NotificationsModel notificationModel;
  final DoctorModel currentDoctorModel;
  final bool accountVerification;
  final String currentDoctorRole;
  final int currentDoctorPoints;
  final String isSyndicateCardRequired;
  final HomeModelResponse homeDataModel;
  final bool isDarkMode;

  /// Desktop rows: draws the divider above the row.
  final bool showDivider;

  const CheckNotificationType({
    super.key,
    required this.notificationModel,
    required this.currentDoctorModel,
    required this.accountVerification,
    required this.isSyndicateCardRequired,
    required this.currentDoctorRole,
    required this.currentDoctorPoints,
    required this.homeDataModel,
    required this.isDarkMode,
    this.showDivider = true,
  });

  /// The patient or doctor behind the row is gone (deleted, or no longer
  /// visible to this doctor): the server sends it as null.
  void _showUnavailable(BuildContext context) => customSnackBar(
        context: context,
        message: context.tr(AppStrings.notificationFileUnavailable),
      );

  Color get _accent =>
      isDarkMode ? AppColors.darkPrimary : AppColors.primary;

  void _openDoctorInfo(
    int doctorId, {
    int initialIndex = 0,
    bool isNavigateToTheButtonOfInformationTab = false,
  }) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.doctorInfoView,
      arguments: AppRoutesArgs.doctorInfoViewRouteArgs(
        doctorId: '$doctorId',
        initialIndex: initialIndex,
        currentDoctorModel: currentDoctorModel,
        isSyndicateCardRequired: isSyndicateCardRequired,
        accountVerification: accountVerification,
        currentDoctorRole: currentDoctorRole,
        currentDoctorPoints: currentDoctorPoints,
        homeDataModel: homeDataModel,
        isNavigateToTheButtonOfInformationTab:
            isNavigateToTheButtonOfInformationTab,
      ),
    );
  }

  void _openPatientFile(String patientId) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.patientSections,
      arguments: AppRoutesArgs.patientSectionsRouteArguments(
        patientId: patientId,
        currentDoctorRole: currentDoctorRole,
        currentDoctorPoints: currentDoctorPoints,
        currentDoctorModel: currentDoctorModel,
        homeDataModel: homeDataModel,
        isAllDataOpen: false,
      ),
    );
  }

  HomeV4Navigation get _v4 => HomeV4Navigation(
    homeCubit: sl<HomeCubit>(),
    doctor: currentDoctorModel,
    homeData: homeDataModel,
  );

  /// The doctor whose picture the row shows, if it shows one.
  (int? id, String? image, String? name)? get _doctor {
    final from = notificationModel.typeDoctor;
    final ofPatient = notificationModel.patient?.doctor;
    return switch (notificationModel.type) {
      AppStrings.newPatient => (
        ofPatient?.id,
        ofPatient?.image?.toString(),
        ofPatient?.firstName,
      ),
      AppStrings.outcome => null,
      _ when from != null => (from.id, from.image?.toString(), from.firstName),
      // A reminder from the app itself shows an icon, not a face.
      _ => null,
    };
  }

  IconData get _icon => switch (NotificationCategory.ofNotice(
    notificationModel,
  )) {
    NotificationCategory.patients
        when notificationModel.type == AppStrings.outcome ||
            notificationModel.opens == 'outcome' =>
      Icons.flag_rounded,
    NotificationCategory.patients => Icons.person_outline_rounded,
    NotificationCategory.consultations => Icons.forum_outlined,
    NotificationCategory.groups => Icons.groups_rounded,
    NotificationCategory.achievements => Icons.emoji_events_rounded,
    NotificationCategory.account => Icons.badge_outlined,
    _ => Icons.notifications_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final target = _target(context);
    final doctor = _doctor;
    final doctorId = doctor?.$1;
    final notices = context.read<NotificationCubit>();
    return NotificationTile(
      isDarkMode: isDarkMode,
      isRead: notificationModel.read ?? true,
      content: notificationModel.content ?? '',
      createdAt: notificationModel.createdAt?.toString(),
      avatar: doctor == null
          ? null
          : NotificationAvatar(
              imageUrl: doctor.$2,
              initial: doctor.$3,
              accent: _accent,
            ),
      fallbackIcon: _icon,
      onAvatarTap: doctorId == null ? null : () => _openDoctorInfo(doctorId),
      opensPage: target != null,
      onTap: () {
        unawaited(notices.readNotice(notificationModel));
        target?.call();
      },
      onDelete: notificationModel.id == null
          ? null
          : () => unawaited(_delete(context, notices)),
      tag: NotificationTypeTag.ofNotice(notificationModel),
      showDivider: showDivider,
    );
  }

  Future<void> _delete(BuildContext context, NotificationCubit notices) async {
    final error = await notices.deleteNotice(notificationModel);
    if (error == null || !context.mounted) return;
    customSnackBar(context: context, message: context.tr(error));
  }

  /// What pressing the row opens, or null when there is nothing to open.
  VoidCallback? _target(BuildContext context) {
    final patient = notificationModel.patient;
    final from = notificationModel.typeDoctor;
    void unavailable() => _showUnavailable(context);

    switch (notificationModel.opens) {
      case 'case_requests':
        return () => unawaited(openCaseRequests(context));
      case 'new_patient':
        return () => unawaited(_openNewPatient(context));
      case 'syndicate_card':
        return () => unawaited(showSyndicateCardSheet(from: context));
      case 'outcome':
        final id = patient?.id;
        return id == null
            ? unavailable
            : () => _v4.openPlace(AnswerPlace.outcome(id));
      case 'case_of_week':
        // Chosen on the control panel, which this notice's reader may open.
        return () => unawaited(
          openWebsite('${ApiEndPoint.baseUrl}/admin/case-of-week'),
        );
      case 'group_requests':
        return () => _openGroup(showMembers: true);
      case 'doctor_profile':
        final id = from?.id;
        return id == null ? unavailable : () => _openDoctorInfo(id);
      case 'consultations':
        return () => HomeActions.openReceivedConsultations(
          homeDataModel: homeDataModel,
          currentDoctorModel: currentDoctorModel,
        );
      // The study, the data requests, what waits for the committee or the
      // medical reviewer, and what a registry's lead asked for.
      case 'research_access' ||
          'research_review' ||
          'study' ||
          'question_review' ||
          'registry_question' ||
          'registry_query':
        return () {
          if (!_v4.openNotice(
            context,
            opens: notificationModel.opens,
            typeId: '${notificationModel.typeId}',
          )) {
            _v4.openMyResearch();
          }
        };
      case 'research':
        return PatientApiSwitch.useV4 ? () => _v4.openMyResearch() : null;
    }

    switch (notificationModel.type) {
      case AppStrings.newPatient:
        final id = patient?.id;
        return id == null ? unavailable : () => _openPatientFile(id);

      case 'Consultation':
        if (patient == null || notificationModel.typeId == null) {
          return unavailable;
        }
        return () {
          navigatorKey.currentState?.pushNamed(
            AppRoutes.consultation,
            arguments: AppRoutesArgs.consultationRouteArgs(
              homeDataModel: homeDataModel,
              currentDoctorModel: currentDoctorModel,
              initialTab: 1,
            ),
          );
          navigatorKey.currentState?.pushNamed(
            AppRoutes.consultationDetails,
            arguments: AppRoutesArgs.consultationDetailsRouteArgs(
              homeDataModel: homeDataModel,
              currentDoctorModel: currentDoctorModel,
              patientName: patient.name.toString(),
              consultationId: notificationModel.typeId.toString(),
              isReceivedConsultation: true,
              isOpen: notificationModel.isOpen ?? false,
            ),
          );
        };

      case 'Achievement':
        // Achievements have no patient: the doctor is in type_doctor.
        final id = from?.id;
        if (id == null) return unavailable;
        return id == currentDoctorModel.id
            ? () => _openMyAchievements(context)
            : () => _openDoctorInfo(id, initialIndex: 1);

      case AppStrings.comment:
        final id = patient?.id;
        if (id == null) return unavailable;
        return () => navigatorKey.currentState?.pushNamed(
          AppRoutes.comments,
          arguments: AppRoutesArgs.patientCommentsRouteArgs(
            patientId: id,
            currentDoctorModel: currentDoctorModel,
            verified: accountVerification,
            patientName: patient!.name.toString(),
            homeDataModel: homeDataModel,
            currentDoctorPoints: currentDoctorPoints,
            isSyndicateCardRequired: isSyndicateCardRequired,
            currentDoctorRole: currentDoctorRole,
          ),
        );

      case AppStrings.outcome:
        final outcomeStatus = patient?.sections?.outcomeStatus;
        final doctorId = from?.id;
        if (patient?.id == null || outcomeStatus == null || doctorId == null) {
          return unavailable;
        }
        return () => navigatorKey.currentState?.pushNamed(
          AppRoutes.outcome,
          arguments: AppRoutesArgs.outcomeRouteArgs(
            verified: accountVerification,
            outcomeStatus: outcomeStatus,
            patientName: patient!.name.toString(),
            patientId: patient.id.toString(),
            doctorId: doctorId.toString(),
            currentDoctorModel: currentDoctorModel,
            isSyndicateCardRequired: isSyndicateCardRequired,
            homeDataModel: homeDataModel,
            currentDoctorRole: currentDoctorRole,
            currentDoctorPoints: currentDoctorPoints,
          ),
        );

      case 'Syndicate Card':
        // For the administrator: the card to check is on the profile.
        final id = from?.id;
        return id == null
            ? unavailable
            : () => _openDoctorInfo(
                id,
                isNavigateToTheButtonOfInformationTab: true,
              );

      case 'Post':
      case 'GroupPost':
      case 'PostLike':
      case 'PostComment':
      case 'CommentLike':
        return () => navigatorKey.currentState?.pushNamed(
          AppRoutes.showSingleFeed,
          arguments: AppRoutesArgs.showSingleFeedRouteArgs(
            homeDataModel: homeDataModel,
            currentDoctorModel: currentDoctorModel,
            feed: const PostCommunityModel(),
            isComeFromNotification: true,
            feedId: notificationModel.typeId.toString(),
            showPostFrom: ShowPostFromEnum.notification.name,
          ),
        );

      case 'group_invitation':
      case 'group_invitation_accepted':
      case 'group_join_request':
      case 'group_join_approved':
        return _openGroup;

      case 'Other':
        // A reminder about a patient opens their file.
        final id = patient?.id;
        return notificationModel.typeId == null && id != null
            ? () => _openPatientFile(id)
            : null;

      default:
        return null;
    }
  }

  /// The card was just approved: the account on this device may not know yet.
  Future<void> _openNewPatient(BuildContext context) async {
    final home = sl<HomeCubit>();
    if (!isVerifiedUser(home.homeDataModel.isSyndicateCardRequired)) {
      await home.refreshAccountState();
    }
    if (!context.mounted) return;
    HomeActions.openAddPatient(
      context: context,
      homeCubit: home,
      currentDoctorModel: home.currentDoctorModel,
      homeData: home.homeDataModel,
    );
  }

  void _openGroup({bool showMembers = false}) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.groupDetailsInCommunity,
      arguments: AppRoutesArgs.groupDetailsInCommunityRouteArgs(
        currentDoctorModel: currentDoctorModel,
        homeDataModel: homeDataModel,
        groupId: notificationModel.typeId.toString(),
        showMembers: showMembers,
      ),
    );
  }

  void _openMyAchievements(BuildContext context) {
    final doctorId = currentDoctorModel.id.toString();
    if (context.isDesktopLayout) {
      openDesktopAchievements(doctorId: doctorId);
      return;
    }
    showCustomBottomSheet(
      context: context,
      builder: (context) => BlocProvider(
        create: (context) =>
            DoctorInfoViewCubit(sl(), sl(), sl(), sl(), sl(), sl()),
        child: AchievementsTab(
          isProfileFeature: true,
          currentDoctorId: doctorId,
        ),
      ),
    );
  }
}
