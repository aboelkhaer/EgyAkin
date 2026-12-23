import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/notification/presentation/widgets/check_notification_type.dart';

/// The rows of one group, as a sliver: only the ones on screen are built.
class NotificationsView extends StatelessWidget {
  final List<NotificationsModel> notificationsModel;
  final DoctorModel currentDoctorModel;
  final bool accountVerification;
  final String isSyndicateCardRequired;
  final int currentDoctorPoints;
  final String currentDoctorRole;
  final HomeModelResponse homeDataModel;
  final bool isDarkMode;
  final bool animateItems;

  const NotificationsView({
    super.key,
    required this.notificationsModel,
    required this.currentDoctorModel,
    required this.accountVerification,
    required this.isSyndicateCardRequired,
    required this.currentDoctorRole,
    required this.currentDoctorPoints,
    required this.homeDataModel,
    required this.isDarkMode,
    this.animateItems = true,
  });

  @override
  Widget build(BuildContext context) {
    return SliverList.separated(
      itemCount: notificationsModel.length,
      separatorBuilder: (_, __) => SizedBox(height: 8.h),
      itemBuilder: (context, index) {
        final tile = CheckNotificationType(
          notificationModel: notificationsModel[index],
          currentDoctorModel: currentDoctorModel,
          accountVerification: accountVerification,
          currentDoctorRole: currentDoctorRole,
          currentDoctorPoints: currentDoctorPoints,
          isSyndicateCardRequired: isSyndicateCardRequired,
          homeDataModel: homeDataModel,
          isDarkMode: isDarkMode,
        );

        // Only the first screenful comes in with a movement.
        if (!animateItems || index >= 10) return tile;

        return FadeInUp(
          from: 14,
          duration: const Duration(milliseconds: 420),
          delay: Duration(milliseconds: 35 * index),
          child: tile,
        );
      },
    );
  }
}
