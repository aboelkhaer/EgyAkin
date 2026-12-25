import 'package:egy_akin/features/doctor_info_view/presentation/widgets/desktop/desktop_achievements.dart';
import 'package:egy_akin/features/notification/presentation/widgets/notification_category.dart';
import 'package:egy_akin/features/notification/presentation/widgets/notification_tile.dart';
import 'package:egy_akin/features/v4_case_team/presentation/case_requests_page.dart';
import 'package:egy_akin/features/v4_home/home_v4_navigation.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';

import '../../../../exports.dart';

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

  void _openDoctorInfo({
    required String doctorId,
    required int initialIndex,
    required bool isNavigateToTheButtonOfInformationTab,
  }) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.doctorInfoView,
      arguments: AppRoutesArgs.doctorInfoViewRouteArgs(
        doctorId: doctorId,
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

  Widget _doctorAvatar({
    required String? imageUrl,
    required String? firstName,
  }) {
    return NotificationAvatar(
      imageUrl: imageUrl,
      initial: firstName,
      accent: _accent,
    );
  }

  Widget _tile({
    required VoidCallback? onTap,
    Widget? avatar,
    VoidCallback? onAvatarTap,
    IconData? fallbackIcon,
  }) {
    return NotificationTile(
      isDarkMode: isDarkMode,
      isRead: notificationModel.read ?? true,
      content: notificationModel.content ?? '',
      createdAt: notificationModel.createdAt?.toString(),
      avatar: avatar,
      onTap: onTap,
      onAvatarTap: onAvatarTap,
      fallbackIcon: fallbackIcon,
      tag: NotificationTypeTag.of(notificationModel.type),
      showDivider: showDivider,
    );
  }

  @override
  Widget build(BuildContext context) {
    switch (notificationModel.type) {
      case AppStrings.newPatient:
        final doctor = notificationModel.patient?.doctor;
        return _tile(
          avatar: _doctorAvatar(
            imageUrl: doctor?.image?.toString(),
            firstName: doctor?.firstName,
          ),
          onAvatarTap: doctor?.id == null
              ? null
              : () => _openDoctorInfo(
                    doctorId: doctor!.id.toString(),
                    initialIndex: 0,
                    isNavigateToTheButtonOfInformationTab: false,
                  ),
          onTap: () {
            final patientId = notificationModel.patient?.id;
            if (patientId == null) {
              _showUnavailable(context);
              return;
            }
            _openPatientFile(patientId);
            context.read<NotificationCubit>().getAllNotifications();
          },
        );

      case 'Consultation':
        final doctor = notificationModel.typeDoctor;
        return _tile(
          avatar: _doctorAvatar(
            imageUrl: doctor?.image?.toString(),
            firstName: doctor?.firstName,
          ),
          onAvatarTap: doctor?.id == null
              ? null
              : () => _openDoctorInfo(
                    doctorId: doctor!.id.toString(),
                    initialIndex: 0,
                    isNavigateToTheButtonOfInformationTab: false,
                  ),
          onTap: () {
            final patient = notificationModel.patient;
            if (patient == null || notificationModel.typeId == null) {
              _showUnavailable(context);
              return;
            }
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
          },
        );

      case 'Achievement':
        final doctor = notificationModel.typeDoctor;
        return _tile(
          fallbackIcon: Icons.emoji_events_rounded,
          avatar: _doctorAvatar(
            imageUrl: doctor?.image?.toString(),
            firstName: doctor?.firstName,
          ),
          onAvatarTap: doctor?.id == null
              ? null
              : () => _openDoctorInfo(
                    doctorId: doctor!.id.toString(),
                    initialIndex: 0,
                    isNavigateToTheButtonOfInformationTab: false,
                  ),
          onTap: () {
            // Achievements have no patient: the doctor is in type_doctor.
            if (doctor?.id == null) {
              _showUnavailable(context);
              return;
            }
            if (currentDoctorModel.id == doctor!.id) {
              if (context.isDesktopLayout) {
                openDesktopAchievements(
                  doctorId: currentDoctorModel.id.toString(),
                );
                return;
              }
              showCustomBottomSheet(
                context: context,
                builder: (context) {
                  return BlocProvider(
                    create: (context) => DoctorInfoViewCubit(
                      sl(),
                      sl(),
                      sl(),
                      sl(),
                      sl(),
                      sl(),
                    ),
                    child: AchievementsTab(
                      isProfileFeature: true,
                      currentDoctorId: currentDoctorModel.id.toString(),
                    ),
                  );
                },
              );
              return;
            }
            _openDoctorInfo(
              doctorId: doctor.id.toString(),
              initialIndex: 1,
              isNavigateToTheButtonOfInformationTab: false,
            );
          },
        );

      case AppStrings.comment:
        final doctor = notificationModel.typeDoctor;
        return _tile(
          avatar: _doctorAvatar(
            imageUrl: doctor?.image?.toString(),
            firstName: notificationModel.patient?.doctor?.firstName ??
                doctor?.firstName,
          ),
          onAvatarTap: doctor?.id == null
              ? null
              : () => _openDoctorInfo(
                    doctorId: doctor!.id.toString(),
                    initialIndex: 0,
                    isNavigateToTheButtonOfInformationTab: false,
                  ),
          onTap: () {
            final patient = notificationModel.patient;
            if (patient?.id == null) {
              _showUnavailable(context);
              return;
            }
            navigatorKey.currentState?.pushNamed(
              AppRoutes.comments,
              arguments: AppRoutesArgs.patientCommentsRouteArgs(
                patientId: patient!.id.toString(),
                currentDoctorModel: currentDoctorModel,
                verified: accountVerification,
                patientName: patient.name.toString(),
                homeDataModel: homeDataModel,
                currentDoctorPoints: currentDoctorPoints,
                isSyndicateCardRequired: isSyndicateCardRequired,
                currentDoctorRole: currentDoctorRole,
              ),
            );
          },
        );

      case AppStrings.outcome:
        return _tile(
          fallbackIcon: Icons.flag_rounded,
          onTap: () {
            final patient = notificationModel.patient;
            final outcomeStatus = patient?.sections?.outcomeStatus;
            final doctorId = notificationModel.typeDoctor?.id;
            if (patient?.id == null ||
                outcomeStatus == null ||
                doctorId == null) {
              _showUnavailable(context);
              return;
            }
            navigatorKey.currentState?.pushNamed(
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
          },
        );

      case 'Other':
        final typeDoctor = notificationModel.typeDoctor;
        final patientDoctor = notificationModel.patient?.doctor;
        final imageUrl =
            (typeDoctor?.image ?? patientDoctor?.image)?.toString();
        final firstName = typeDoctor?.firstName ?? patientDoctor?.firstName;
        return _tile(
          avatar: _doctorAvatar(
            imageUrl: imageUrl,
            firstName: firstName,
          ),
          onAvatarTap: typeDoctor?.id == null
              ? null
              : () => _openDoctorInfo(
                    doctorId: typeDoctor!.id.toString(),
                    initialIndex: 0,
                    isNavigateToTheButtonOfInformationTab: false,
                  ),
          // A row with a type_id is about the doctor's own data (a data
          // request or question), which My research shows. One without it,
          // about a patient, is a reminder of their file.
          onTap: () {
            if (notificationModel.opens == 'case_requests') {
              unawaited(openCaseRequests(context));
              return;
            }
            final patientId = notificationModel.patient?.id;
            if (notificationModel.typeId == null && patientId != null) {
              _openPatientFile(patientId);
              return;
            }
            if (notificationModel.typeId == null || !PatientApiSwitch.useV4) {
              return;
            }
            final v4 = HomeV4Navigation(
              homeCubit: sl<HomeCubit>(),
              doctor: currentDoctorModel,
              homeData: homeDataModel,
            );
            // The study, the data requests or what waits for the committee.
            if (!v4.openNotice(
              context,
              opens: notificationModel.opens,
              typeId: '${notificationModel.typeId}',
            )) {
              v4.openMyResearch();
            }
          },
        );

      case 'Syndicate Card':
        final doctor = notificationModel.typeDoctor;
        return _tile(
          avatar: _doctorAvatar(
            imageUrl: doctor?.image?.toString(),
            firstName: doctor?.firstName,
          ),
          onAvatarTap: doctor?.id == null
              ? null
              : () => _openDoctorInfo(
                    doctorId: doctor!.id.toString(),
                    initialIndex: 0,
                    isNavigateToTheButtonOfInformationTab: true,
                  ),
          onTap: () {
            if (doctor?.id == null) {
              _showUnavailable(context);
              return;
            }
            _openDoctorInfo(
              doctorId: doctor!.id.toString(),
              initialIndex: 0,
              isNavigateToTheButtonOfInformationTab: true,
            );
          },
        );

      case 'Post':
      case 'GroupPost':
      case 'PostLike':
      case 'PostComment':
      case 'CommentLike':
        final doctor = notificationModel.typeDoctor;
        return _tile(
          avatar: _doctorAvatar(
            imageUrl: doctor?.image?.toString(),
            firstName: doctor?.firstName,
          ),
          onAvatarTap: doctor?.id == null
              ? null
              : () => _openDoctorInfo(
                    doctorId: doctor!.id.toString(),
                    initialIndex: 0,
                    isNavigateToTheButtonOfInformationTab: true,
                  ),
          onTap: () {
            navigatorKey.currentState?.pushNamed(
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
          },
        );

      case 'group_invitation':
      case 'group_invitation_accepted':
      case 'group_join_request':
      case 'group_join_approved':
        final doctor = notificationModel.typeDoctor;
        return _tile(
          fallbackIcon: Icons.groups_rounded,
          avatar: _doctorAvatar(
            imageUrl: doctor?.image?.toString(),
            firstName: doctor?.firstName,
          ),
          onAvatarTap: doctor?.id == null
              ? null
              : () => _openDoctorInfo(
                    doctorId: doctor!.id.toString(),
                    initialIndex: 0,
                    isNavigateToTheButtonOfInformationTab: true,
                  ),
          onTap: () {
            navigatorKey.currentState?.pushNamed(
              AppRoutes.groupDetailsInCommunity,
              arguments: AppRoutesArgs.groupDetailsInCommunityRouteArgs(
                currentDoctorModel: currentDoctorModel,
                homeDataModel: homeDataModel,
                groupId: notificationModel.typeId.toString(),
              ),
            );
          },
        );

      case 'group_join_declined':
      case 'group_member_removed':
        final doctor = notificationModel.typeDoctor;
        return _tile(
          fallbackIcon: Icons.groups_rounded,
          avatar: _doctorAvatar(
            imageUrl: doctor?.image?.toString(),
            firstName: doctor?.firstName,
          ),
          onAvatarTap: doctor?.id == null
              ? null
              : () => _openDoctorInfo(
                    doctorId: doctor!.id.toString(),
                    initialIndex: 0,
                    isNavigateToTheButtonOfInformationTab: true,
                  ),
          onTap: () {},
        );

      default:
        return const SizedBox.shrink();
    }
  }
}
