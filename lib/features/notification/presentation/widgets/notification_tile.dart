import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/notification/presentation/widgets/notification_category.dart';

import '../../../../exports.dart';

class NotificationTile extends StatelessWidget {
  final bool isDarkMode;
  final bool isRead;
  final String content;
  final String? createdAt;
  final Widget? avatar;
  final VoidCallback? onTap;
  final VoidCallback? onAvatarTap;
  final IconData? fallbackIcon;

  /// Pressing the row opens a page: only then it has an arrow.
  final bool opensPage;

  /// Takes the notice off the list.
  final VoidCallback? onDelete;

  /// Type tag.
  final NotificationTypeTag? tag;

  /// Draws the top divider of a desktop row.
  final bool showDivider;

  const NotificationTile({
    super.key,
    required this.isDarkMode,
    required this.isRead,
    required this.content,
    required this.createdAt,
    this.avatar,
    this.onTap,
    this.onAvatarTap,
    this.fallbackIcon,
    this.opensPage = true,
    this.onDelete,
    this.tag,
    this.showDivider = true,
  });

  Color get _accent => HomeDashboardColors.primary(isDarkMode);

  Color get _sheet => HomeDashboardColors.cardBg(isDarkMode);

  Color get _ink => HomeDashboardColors.title(isDarkMode);

  Color get _muted => HomeDashboardColors.subtitle(isDarkMode);

  @override
  Widget build(BuildContext context) {
    final timeLabel = createdAt == null
        ? ''
        : TimeAgoService.instance.formatTimeAgoFromString(
            createdAt.toString(),
            context,
          );

    if (context.isDesktopLayout) return _buildDesktop(context, timeLabel);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: HomeDashboardColors.border(isDarkMode).withOpacity(0.75),
            ),
            // Unread shows by the accent bar and dot; a left-anchored glow
            // sat on the wrong side in Arabic.
            color: _sheet,
            boxShadow: isDarkMode
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18.r),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    width: 3.5.w,
                    color: isRead ? Colors.transparent : _accent,
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsetsDirectional.fromSTEB(12.w, 12.h, 10.w, 12.h),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            button: true,
                            label: context.tr('Open profile'),
                            child: GestureDetector(
                            onTap: onAvatarTap,
                            child: Container(
                              width: 42.w,
                              height: 42.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: _accent.withOpacity(0.16),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: avatar ??
                                    ColoredBox(
                                      color: _accent.withOpacity(0.14),
                                      child: Icon(
                                        fallbackIcon ??
                                            Icons.notifications_rounded,
                                        size: 18.sp,
                                        color: _accent,
                                      ),
                                    ),
                              ),
                            ),
                          ),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  content,
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontWeight: isRead
                                        ? FontWeight.w500
                                        : FontWeight.w600,
                                    height: 1.4,
                                    letterSpacing: -0.1,
                                    color: _ink,
                                  ),
                                ),
                                SizedBox(height: 6.h),
                                Text(
                                  [
                                    if (tag != null) context.tr(tag!.label),
                                    if (timeLabel.isNotEmpty) timeLabel,
                                  ].join(' · '),
                                  style: TextStyle(
                                    fontSize: 10.5.sp,
                                    fontWeight: FontWeight.w600,
                                    color: _muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(width: 4.w),
                          Padding(
                            padding: EdgeInsets.only(top: 2.h),
                            child: Column(
                              children: [
                                if (!isRead)
                                  Container(
                                    key: const ValueKey(
                                      'notification-unread-dot',
                                    ),
                                    width: 8.r,
                                    height: 8.r,
                                    decoration: BoxDecoration(
                                      color: _accent,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: _accent.withOpacity(0.45),
                                          blurRadius: 5,
                                        ),
                                      ],
                                    ),
                                  )
                                else
                                  SizedBox(height: 8.r),
                                SizedBox(height: 14.h),
                                if (opensPage)
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    key: const ValueKey('notification-arrow'),
                                    size: 18.sp,
                                    color: _muted.withOpacity(0.65),
                                  )
                                else
                                  SizedBox(width: 18.sp),
                              ],
                            ),
                          ),
                          if (onDelete != null) _more(context, _muted),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}


extension on NotificationTile {
  /// The three dots of a row.
  Widget _more(BuildContext context, Color color) => SizedBox(
    width: 36,
    height: 36,
    child: PopupMenuButton<void>(
      key: const ValueKey('notification-more'),
      tooltip: context.tr(AppStrings.more),
      padding: EdgeInsets.zero,
      icon: Icon(Icons.more_vert_rounded, size: 20, color: color),
      itemBuilder: (context) => [
        PopupMenuItem<void>(
          key: const ValueKey('notification-delete'),
          onTap: onDelete,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.delete_outline_rounded, size: 20),
              const SizedBox(width: 10),
              Text(context.tr('Delete')),
            ],
          ),
        ),
      ],
    ),
  );

  /// Desktop row: unread dot, avatar, text, then time and type tag.
  Widget _buildDesktop(BuildContext context, String timeLabel) {
    final t = context.tokens;
    final tagLabel = tag == null ? null : context.tr(tag!.label);
    return Material(
      color: isRead ? Colors.transparent : t.primarySoft.withValues(alpha: 0.45),
      child: InkWell(
        onTap: onTap,
        hoverColor: t.rowHover,
        child: Container(
          padding: const EdgeInsetsDirectional.fromSTEB(10, 14, 18, 14),
          decoration: BoxDecoration(
            border: showDivider
                ? Border(top: BorderSide(color: t.divider))
                : null,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 10,
                child: isRead
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Container(
                          key: const ValueKey('notification-unread-dot'),
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: t.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
              ),
              const SizedBox(width: 8),
              MouseRegion(
                cursor: onAvatarTap == null
                    ? MouseCursor.defer
                    : SystemMouseCursors.click,
                child: Semantics(
                  button: true,
                  label: context.tr('Open profile'),
                  child: GestureDetector(
                  onTap: onAvatarTap,
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: ClipOval(
                      child: avatar ??
                          ColoredBox(
                            color: t.primarySoft,
                            child: Icon(
                              fallbackIcon ?? Icons.notifications_rounded,
                              size: 18,
                              color: t.primaryText,
                            ),
                          ),
                    ),
                  ),
                ),
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Text(
                    content,
                    style: AppText.table.copyWith(
                      color: t.ink,
                      fontWeight: isRead ? FontWeight.w400 : FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.lg),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (timeLabel.isNotEmpty)
                    Text(
                      timeLabel,
                      style: AppText.caption.copyWith(color: t.muted),
                    ),
                  if (tagLabel != null) ...[
                    const SizedBox(height: 6),
                    AppStatusPill(label: tagLabel, tone: tag!.tone),
                  ],
                ],
              ),
              const SizedBox(width: AppSpace.sm),
              SizedBox(
                width: 20,
                height: 36,
                child: opensPage
                    ? Icon(
                        Icons.chevron_right_rounded,
                        key: const ValueKey('notification-arrow'),
                        size: 18,
                        color: t.muted,
                      )
                    : null,
              ),
              if (onDelete != null) _more(context, t.muted),
            ],
          ),
        ),
      ),
    );
  }
}

class NotificationAvatar extends StatelessWidget {
  final String? imageUrl;
  final String? initial;
  final Color accent;

  const NotificationAvatar({
    super.key,
    required this.imageUrl,
    required this.initial,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return CustomCachedNetworkImage(
        imageUrl: imageUrl!,
        height: 42.w,
        width: 42.w,
      );
    }

    final letter = (initial == null || initial!.isEmpty)
        ? '@'
        : initial![0].toUpperCase();

    return ColoredBox(
      color: accent.withOpacity(0.16),
      child: Center(
        child: Text(
          letter,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: context.isDesktopLayout ? 14 : 14.sp,
            // Dark tiles: lift the letter so it reads on the tinted circle.
            color: Theme.of(context).brightness == Brightness.dark
                ? Color.lerp(accent, Colors.white, 0.55)
                : accent,
          ),
        ),
      ),
    );
  }
}
