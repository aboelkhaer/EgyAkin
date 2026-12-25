import 'package:egy_akin/app/shared/functions/feed_post_manage.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/chat/data/services/chat_block_service.dart';
import 'package:egy_akin/features/chat/presentation/widgets/show_block_user_dialog.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_message_item.dart';
import 'package:egy_akin/features/community/presentation/widgets/desktop/desktop_post_menu_button.dart';
import 'package:egy_akin/features/community_moderation/data/community_report_api.dart';
import 'package:egy_akin/features/community_moderation/presentation/report_sheet.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';

import '../../../exports.dart';

/// Menu values shared by the phone and desktop menus.
const String kReportMenuValue = 'Report';
const String kBlockMenuValue = 'Block';

/// The group's owner takes a member's post out of the group.
const String kRemoveFromGroupMenuValue = 'RemoveFromGroup';

/// Someone else's post, comment, message or profile: what Report and Block
/// act on.
class ModerationTarget {
  const ModerationTarget({
    required this.type,
    required this.id,
    this.authorId,
    this.authorName = '',
    this.onRemoveFromGroup,
  });

  final ReportItemType type;
  final int id;

  /// Null when the server sent no author; then only Report is offered.
  final int? authorId;
  final String authorName;

  /// Set only on a member's post, for the owner of its group.
  final VoidCallback? onRemoveFromGroup;

  ModerationTarget removableFromGroup(VoidCallback? onRemove) =>
      ModerationTarget(
        type: type,
        id: id,
        authorId: authorId,
        authorName: authorName,
        onRemoveFromGroup: onRemove,
      );

  bool get canBlock => (authorId ?? 0) > 0;

  /// Null for the doctor's own post.
  static ModerationTarget? ofPost(
    PostCommunityModel post,
    DoctorModel currentDoctor,
  ) => _of(ReportItemType.post, post.id, post.doctor, null, currentDoctor);

  /// Null for the doctor's own comment or reply.
  static ModerationTarget? ofComment(
    CommentModelInCommunity comment,
    DoctorModel currentDoctor,
  ) => _of(
    ReportItemType.comment,
    comment.id,
    comment.doctor,
    comment.doctorId,
    currentDoctor,
  );

  /// Null for the doctor's own message, and for one that is deleted, a
  /// system line, or not on the server yet.
  static ModerationTarget? ofMessage(ChatMessageItem message) {
    final id = int.tryParse(message.id);
    if (id == null ||
        id <= 0 ||
        message.isOutgoing ||
        message.isDeleted ||
        message.isSystem) {
      return null;
    }
    return ModerationTarget(
      type: ReportItemType.chatMessage,
      id: id,
      authorId: message.senderId,
      authorName: message.senderName,
    );
  }

  /// Another doctor's profile.
  static ModerationTarget? ofDoctor(int? id, String name) =>
      id == null || id <= 0
      ? null
      : ModerationTarget(
          type: ReportItemType.doctor,
          id: id,
          authorId: id,
          authorName: name,
        );

  static ModerationTarget? _of(
    ReportItemType type,
    int? id,
    DoctorModel? author,
    int? authorId,
    DoctorModel currentDoctor,
  ) {
    if (id == null || id <= 0) return null;
    final by = author?.id ?? authorId;
    if (by != null && by == currentFeedDoctorId(currentDoctor)) return null;
    return ModerationTarget(
      type: type,
      id: id,
      authorId: by,
      authorName: doctorDisplayName(author, fallback: ''),
    );
  }
}

/// "Report post", "Report message"…
String reportLabel(BuildContext context, ReportItemType type) => context.tr(
  switch (type) {
    ReportItemType.post => AppStrings.reportPost,
    ReportItemType.comment => AppStrings.reportComment,
    ReportItemType.chatMessage => AppStrings.reportMessage,
    ReportItemType.doctor => AppStrings.reportDoctor,
  },
);

/// Report and Block for a phone popup menu.
List<PopupMenuEntry<String>> moderationMenuItems(
  BuildContext context,
  ModerationTarget? target,
) {
  if (target == null) return const [];
  final themeState = context.read<ThemeBloc>().state;
  final isDark = themeState is ThemeLoaded && themeState.isDarkMode;

  PopupMenuItem<String> item(
    String value,
    IconData icon,
    String label, {
    Color? color,
  }) => PopupMenuItem<String>(
    value: value,
    child: Row(
      children: [
        Icon(
          icon,
          size: 18.sp,
          color: color ?? HomeDashboardColors.subtitle(isDark),
        ),
        SizedBox(width: 8.w),
        Flexible(
          child: Text(label, style: TextStyle(color: color)),
        ),
      ],
    ),
  );

  return [
    if (target.onRemoveFromGroup != null)
      item(
        kRemoveFromGroupMenuValue,
        Icons.playlist_remove_rounded,
        context.tr('Remove from the group'),
      ),
    item(kReportMenuValue, Icons.flag_outlined, reportLabel(context, target.type)),
    if (target.canBlock)
      item(
        kBlockMenuValue,
        Icons.block_rounded,
        context.tr(AppStrings.blockThisDoctor),
        color: HomeDashboardColors.danger,
      ),
  ];
}

/// Report and Block for a desktop menu.
List<AppMenuItem<String>> desktopModerationMenuItems(
  BuildContext context,
  ModerationTarget? target, {
  bool dividerBefore = false,
}) => [
  if (target != null) ...[
    if (target.onRemoveFromGroup != null)
      AppMenuItem(
        value: kRemoveFromGroupMenuValue,
        label: context.tr('Remove from the group'),
        icon: Icons.playlist_remove_rounded,
        dividerBefore: dividerBefore,
      ),
    AppMenuItem(
      value: kReportMenuValue,
      label: reportLabel(context, target.type),
      icon: Icons.flag_outlined,
      dividerBefore: dividerBefore && target.onRemoveFromGroup == null,
    ),
    if (target.canBlock)
      AppMenuItem(
        value: kBlockMenuValue,
        label: context.tr(AppStrings.blockThisDoctor),
        icon: Icons.block_rounded,
        destructive: true,
      ),
  ],
];

/// Runs [value] when it is Report or Block; other values are ignored.
Future<void> onModerationSelected(
  BuildContext context,
  String value,
  ModerationTarget? target,
) async {
  if (target == null) return;
  switch (value) {
    case kRemoveFromGroupMenuValue:
      target.onRemoveFromGroup?.call();
    case kReportMenuValue:
      final blockToo = await showReportSheet(context, target);
      if (!blockToo) return;
      // The list may have reloaded under the sheet and dropped the menu.
      final host = context.mounted ? context : navigatorKey.currentContext;
      if (host != null && host.mounted) await blockDoctor(host, target);
    case kBlockMenuValue:
      await blockDoctor(context, target);
  }
}

/// Asks, then blocks the author. Open lists drop the doctor's items through
/// [ChatBlockService.onBlocked].
Future<void> blockDoctor(BuildContext context, ModerationTarget target) async {
  final authorId = target.authorId;
  if (authorId == null || !sl.isRegistered<ChatBlockService>()) return;
  final confirmed = await showBlockUserDialog(
    context: context,
    displayName: target.authorName,
  );
  if (!confirmed) return;
  final result = await sl<ChatBlockService>().blockUser(authorId);
  if (!context.mounted) return;
  customSnackBar(
    context: context,
    message: context.tr(
      result.isRight() ? AppStrings.doctorBlocked : AppStrings.blockFailed,
    ),
  );
}

/// The ••• menu on a post the doctor can only report or block.
class PostModerationMenuButton extends StatelessWidget {
  const PostModerationMenuButton({super.key, required this.target, this.color});

  final ModerationTarget target;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    void onSelected(String value) =>
        onModerationSelected(context, value, target);
    if (context.isDesktopLayout) {
      return DesktopPostMenuButton(
        canManage: false,
        moderation: target,
        onSelected: onSelected,
      );
    }
    return PopupMenuButton<String>(
      // Over the home's bottom bar.
      useRootNavigator: true,
      icon: Icon(Icons.more_vert, color: color),
      onSelected: onSelected,
      itemBuilder: (context) => moderationMenuItems(context, target),
    );
  }
}
