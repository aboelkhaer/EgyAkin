import 'package:egy_akin/app/constants/app_strings.dart';
import 'package:egy_akin/app/shared/widgets/desktop/app_status_pill.dart';

/// Groups the server's notification types for the desktop filter pills and
/// the type tag on each row. Filtering runs on the loaded list only.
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

  /// Pill label (a translation key), or `null` when this category has no
  /// pill of its own.
  String? get filterLabel => switch (this) {
    NotificationCategory.patients => AppStrings.patients,
    NotificationCategory.consultations => AppStrings.consultations,
    NotificationCategory.community => AppStrings.community,
    NotificationCategory.groups => AppStrings.groups,
    NotificationCategory.achievements => AppStrings.achievements,
    NotificationCategory.account || NotificationCategory.other => null,
  };
}

/// Short tag shown on a desktop notification row.
class NotificationTypeTag {
  const NotificationTypeTag(this.label, this.tone);

  /// Translation key.
  final String label;
  final AppStatusTone tone;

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
          AppStrings.post,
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
