import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/functions/signed_in_account.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/notification/presentation/widgets/notification_category.dart';
import 'package:egy_akin/features/v4_research/presentation/notification_settings_page.dart';

import '../../../../exports.dart';

/// The filter pills of the notices, the same on the phone and the desktop.
List<Widget> noticeFilterPills(BuildContext context) {
  final cubit = context.watch<NotificationCubit>();
  final unread = cubit.unreadCount;
  return [
    AppFilterPill(
      label: context.tr(AppStrings.all),
      selected: !cubit.unreadOnly && cubit.category == null,
      onTap: cubit.showOnly,
    ),
    AppFilterPill(
      key: const ValueKey('notices-unread'),
      label: unread > 0
          ? '${context.tr(AppStrings.markAsUnread)} $unread'
          : context.tr(AppStrings.markAsUnread),
      selected: cubit.unreadOnly,
      onTap: () => cubit.showOnly(unreadOnly: true),
    ),
    for (final c in NotificationCategory.shown(
      communityOnly: signedInIsCommunityOnly(),
    ))
      AppFilterPill(
        key: ValueKey('notices-${c.name}'),
        label: context.tr(c.filterLabel),
        selected: cubit.category == c,
        onTap: () => cubit.showOnly(category: c),
      ),
  ];
}

/// What an empty list says: nothing at all, or nothing under this filter.
String noNoticesText(BuildContext context) {
  final cubit = context.read<NotificationCubit>();
  if (cubit.unreadOnly) return 'No unread notifications.';
  return cubit.category == null
      ? AppStrings.youreAllCaughtUp
      : 'No notifications here yet.';
}

/// "Mark all as read", only while something is unread.
class MarkAllReadButton extends StatefulWidget {
  const MarkAllReadButton({super.key});

  @override
  State<MarkAllReadButton> createState() => _MarkAllReadButtonState();
}

class _MarkAllReadButtonState extends State<MarkAllReadButton> {
  bool _sending = false;

  Future<void> _send() async {
    setState(() => _sending = true);
    final error = await context.read<NotificationCubit>().markAllRead();
    if (!mounted) return;
    setState(() => _sending = false);
    if (error != null) {
      customSnackBar(context: context, message: context.tr(error));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (context.watch<NotificationCubit>().unreadCount == 0) {
      return const SizedBox.shrink();
    }
    return AppButton.tinted(
      key: const ValueKey('notices-mark-all'),
      label: context.tr('Mark all as read'),
      icon: Icons.done_all_rounded,
      size: AppButtonSize.small,
      isLoading: _sending,
      onPressed: _sending ? null : _send,
    );
  }
}

/// The gear that opens the choice of what EgyAkin sends.
class NoticeSettingsButton extends StatelessWidget {
  const NoticeSettingsButton({super.key, this.color, this.onPanel = false});

  final Color? color;

  /// Drawn as a button of the wine header.
  final bool onPanel;

  @override
  Widget build(BuildContext context) {
    final open = notificationSettingsOpener(context);
    if (open == null) return const SizedBox.shrink();
    if (onPanel) {
      return NLWineButton(
        iconKey: const ValueKey('notices-settings'),
        tooltip: context.tr('Notification settings'),
        onPressed: open,
        icon: Icons.settings_outlined,
      );
    }
    return IconButton(
      key: const ValueKey('notices-settings'),
      tooltip: context.tr('Notification settings'),
      onPressed: open,
      icon: Icon(Icons.settings_outlined, color: color),
    );
  }
}

/// The number on the bell and in the menu follows the list on screen.
void syncUnreadNotices(BuildContext context, NotificationState state) {
  state.maybeWhen(
    orElse: () {},
    loaded: (data, _) => context.read<HomeCubit>().setUnreadNotifications(
      int.tryParse(data.unreadCount ?? '') ?? 0,
    ),
  );
}
