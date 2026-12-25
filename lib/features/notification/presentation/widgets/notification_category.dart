import 'package:egy_akin/app/constants/app_strings.dart';
import 'package:egy_akin/app/shared/widgets/desktop/app_status_pill.dart';
import 'package:egy_akin/features/notification/data/models/get_all_notifications_model_response.dart';

/// The filters of the notices, named as the server names them. The server
/// says which one a notice falls under; its type tells it where it did not.
enum NotificationCategory {
  patients,
  consultations,
  community,
  groups,
  achievements,
  account,
  other;

  /// The category of a notification `type`, or `null` for types the app
  /// does not show.
  static NotificationCategory? of(String? type) {
    switch (type) {
      case AppStrings.newPatient:
      case AppStrings.comment:
      case AppStrings.outcome:
        return NotificationCategory.patients;
      case 'Consultation':
        return NotificationCategory.consultations;
      case 'Post':
      case 'GroupPost':
      case 'PostLike':
      case 'PostComment':
      case 'CommentLike':
        return NotificationCategory.community;
      case 'group_invitation':
      case 'group_invitation_accepted':
      case 'group_join_request':
      case 'group_join_approved':
      case 'group_join_declined':
      case 'group_member_removed':
        return NotificationCategory.groups;
      case 'Achievement':
        return NotificationCategory.achievements;
      case 'Syndicate Card':
        return NotificationCategory.account;
      case 'Other':
        return NotificationCategory.other;
      default:
        return null;
    }
  }

  static NotificationCategory ofNotice(NotificationsModel notice) =>
      NotificationCategory.values.asNameMap()[notice.category] ??
      of(notice.type) ??
      NotificationCategory.other;

  /// The filters an account sees. A community account gets no notice about
  /// patients or consultations.
  static List<NotificationCategory> shown({required bool communityOnly}) => [
    for (final c in NotificationCategory.values)
      if (!communityOnly ||
          !const {
            NotificationCategory.patients,
            NotificationCategory.consultations,
          }.contains(c))
        c,
  ];

  /// Pill label (a translation key).
  String get filterLabel => switch (this) {
    NotificationCategory.patients => AppStrings.patients,
    NotificationCategory.consultations => AppStrings.consultations,
    NotificationCategory.community => AppStrings.community,
    NotificationCategory.groups => AppStrings.groups,
    NotificationCategory.achievements => AppStrings.achievements,
    NotificationCategory.account => AppStrings.account,
    NotificationCategory.other => 'Other',
  };
}

/// Short tag shown on a notification row.
class NotificationTypeTag {
  const NotificationTypeTag(this.label, this.tone);

  /// Translation key.
  final String label;
  final AppStatusTone tone;

  /// Every notice has one: the tag of its type, else of its filter.
  static NotificationTypeTag ofNotice(NotificationsModel notice) {
    if (notice.opens == 'outcome') return of(AppStrings.outcome)!;
    final tag = of(notice.type);
    if (tag != null) return tag;
    final category = NotificationCategory.ofNotice(notice);
    return NotificationTypeTag(
      switch (category) {
        NotificationCategory.patients => AppStrings.patient,
        NotificationCategory.consultations => AppStrings.consultation,
        _ => category.filterLabel,
      },
      category == NotificationCategory.account
          ? AppStatusTone.success
          : AppStatusTone.neutral,
    );
  }

  static NotificationTypeTag? of(String? type) {
    switch (type) {
      case AppStrings.newPatient:
        return const NotificationTypeTag(
          AppStrings.patient,
          AppStatusTone.info,
        );
      case AppStrings.comment:
      case 'PostComment':
        return const NotificationTypeTag(
          AppStrings.comment,
          AppStatusTone.primary,
        );
      case AppStrings.outcome:
        return const NotificationTypeTag(
          AppStrings.outcome,
          AppStatusTone.primary,
        );
      case 'Consultation':
        return const NotificationTypeTag(
          AppStrings.consultation,
          AppStatusTone.warning,
        );
      case 'Post':
      case 'GroupPost':
        return const NotificationTypeTag(
          AppStrings.postTag,
          AppStatusTone.neutral,
        );
      case 'PostLike':
      case 'CommentLike':
        return const NotificationTypeTag(
          AppStrings.likeTag,
          AppStatusTone.neutral,
        );
      case 'Achievement':
        return const NotificationTypeTag(
          AppStrings.achievementTag,
          AppStatusTone.success,
        );
      case 'Syndicate Card':
        return const NotificationTypeTag(
          AppStrings.account,
          AppStatusTone.success,
        );
    }
    if (NotificationCategory.of(type) == NotificationCategory.groups) {
      return const NotificationTypeTag(
        AppStrings.chatTypeGroup,
        AppStatusTone.neutral,
      );
    }
    return null;
  }
}
