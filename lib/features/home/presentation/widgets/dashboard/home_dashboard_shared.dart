import 'package:egy_akin/app/constants/app_color.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'home_look.dart';

/// Dashboard colours shared by many screens. Since the new identity these
/// follow the new-look tokens (status colours are the light-mode ones).
class HomeDashboardColors {
  static const Color success = Color(0xFF2E8F5A);
  static const Color warning = Color(0xFFC96A12);
  static const Color danger = Color(0xFFD23A4E);
  static const Color info = Color(0xFF3B78E0);
  static const Color score = Color(0xFF2E8F5A);
  static const Color online = Color(0xFF2E8F5A);
  static const Color headerLight = Color(0xFFF5F6F8);
  static const Color headerDark = Color(0xFF2A2527);

  static Color cardBg(bool isDark) =>
      isDark ? AppColors.darkCardBG : Colors.white;

  static Color surfaceBg(bool isDark) =>
      isDark ? AppColors.darkSurface : const Color(0xFFE9EBF0);

  static Color border(bool isDark) =>
      isDark ? AppColors.darkBorder : const Color(0xFFE0E3E9);

  static Color title(bool isDark) =>
      isDark ? AppColors.darkTitle : const Color(0xFF16131A);

  static Color subtitle(bool isDark) =>
      isDark ? AppColors.darkDescription : const Color(0xFF6A6470);

  static Color primary(bool isDark) =>
      isDark ? AppColors.darkPrimary : AppColors.primary;

  static Color scaffold(bool isDark) =>
      isDark ? AppColors.darkScaffoldBG : const Color(0xFFF5F6F8);

  static Color header(bool isDark) => isDark ? headerDark : headerLight;
}

class HomeDashboardDecor {
  static BoxDecoration card(bool isDark, {Color? color}) {
    return BoxDecoration(
      color: color ?? HomeDashboardColors.cardBg(isDark),
      borderRadius: BorderRadius.circular(16.r),
      border: Border.all(
        color: HomeDashboardColors.border(isDark).withValues(alpha: 0.7),
      ),
      boxShadow: isDark
          ? null
          : [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.035),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
    );
  }
}

class HomeInitialsAvatar extends StatelessWidget {
  final String initials;
  final double radius;
  final Color? backgroundColor;
  final Color? textColor;
  final bool showOnlineDot;

  const HomeInitialsAvatar({
    super.key,
    required this.initials,
    this.radius = 18,
    this.backgroundColor,
    this.textColor,
    this.showOnlineDot = false,
  });

  @override
  Widget build(BuildContext context) {
    final nl = HomeLook.of(context).nl;
    final bg = backgroundColor ??
        nl?.segmentTrack ??
        AppColors.brand(context).withValues(alpha: 0.15);
    final fg = textColor ?? nl?.text ?? AppColors.brand(context);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: radius.r,
          backgroundColor: bg,
          child: Text(
            initials.toUpperCase(),
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w700,
              fontSize: (radius * 0.65).sp,
            ),
          ),
        ),
        if (showOnlineDot)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 8.r,
              height: 8.r,
              decoration: BoxDecoration(
                color: HomeLook.of(context).online,
                shape: BoxShape.circle,
                border: Border.all(
                  color: nl?.surface ?? Colors.white,
                  width: 1.2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class HomeSectionHeader extends StatelessWidget {
  final String title;
  final String? badgeText;
  final int? badgeCount;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? leadingIcon;
  final bool isDark;

  /// When true (and [onAction] is set), shows only a chevron — no label.
  final bool actionIconOnly;

  const HomeSectionHeader({
    super.key,
    required this.title,
    required this.isDark,
    this.badgeText,
    this.badgeCount,
    this.actionLabel,
    this.onAction,
    this.leadingIcon,
    this.actionIconOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final look = HomeLook.of(context);
    final primary = look.primary;
    final nl = look.nl;
    final showAction = onAction != null &&
        (actionIconOnly || (actionLabel != null && actionLabel!.isNotEmpty));

    final row = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // A long title wraps instead of pushing the action out.
        Expanded(
          child: Row(
            children: [
              if (leadingIcon != null) ...[
                if (nl != null)
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: look.primarySoft,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(leadingIcon, size: 16, color: primary),
                  )
                else
                  Icon(leadingIcon, size: 15.sp, color: primary),
                SizedBox(width: nl != null ? 9 : 6.w),
              ],
              Flexible(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: nl != null ? 15 : 13.sp,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                    letterSpacing: nl != null ? -.2 : null,
                    color: HomeLook.of(context).title,
                  ),
                ),
              ),
              if (badgeCount != null || badgeText != null) ...[
                SizedBox(width: 6.w),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: badgeText != null ? 8.w : 6.w,
                    vertical: 2.h,
                  ),
                  decoration: BoxDecoration(
                    color: nl != null
                        ? look.primarySoft
                        : primary.withValues(alpha: isDark ? 0.25 : 0.12),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    badgeText ?? '$badgeCount',
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                      color: primary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (showAction)
          actionIconOnly
              ? SizedBox(
                  width: 28.w,
                  height: 28.w,
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 22.sp,
                    color: primary,
                  ),
                )
              : GestureDetector(
                  onTap: onAction,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                  padding: nl != null
                      ? const EdgeInsetsDirectional.fromSTEB(10, 5, 5, 5)
                      : EdgeInsets.zero,
                  decoration: nl != null
                      ? BoxDecoration(
                          color: look.primarySoft,
                          borderRadius: BorderRadius.circular(99),
                        )
                      : null,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        actionLabel!,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          height: 1.2,
                          color: primary,
                        ),
                      ),
                      Icon(Icons.chevron_right, size: 15.sp, color: primary),
                    ],
                  ),
                  ),
                ),
      ],
    );

    // Icon-only headers (e.g. Resume drafts): tap anywhere on the row.
    if (showAction && actionIconOnly) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onAction,
          borderRadius: BorderRadius.circular(12.r),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 4.h),
            child: row,
          ),
        ),
      );
    }

    return row;
  }
}

class HomeUpdatedLabel extends StatelessWidget {
  final bool isDark;
  final String label;

  const HomeUpdatedLabel({
    super.key,
    required this.isDark,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Icon(
          Icons.sync_rounded,
          size: 12.sp,
          color: HomeLook.of(context).subtitle,
        ),
        SizedBox(width: 4.w),
        Text(
          label,
          style: TextStyle(
            fontSize: 10.sp,
            color: HomeLook.of(context).subtitle,
          ),
        ),
      ],
    );
  }
}

class DashboardEmptyState extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final IconData hintIcon;
  final String title;
  final String subtitle;
  final String? hint;
  final bool compact;

  const DashboardEmptyState({
    super.key,
    required this.isDark,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.hint,
    this.hintIcon = Icons.info_outline_rounded,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final primary = HomeLook.of(context).primary;
    final nl = HomeLook.of(context).nl;
    final cardBg =
        nl?.surface ?? (isDark ? const Color(0xFF342E31) : Colors.white);
    final border = nl?.hairline ??
        (isDark
            ? Colors.white.withValues(alpha: 0.06)
            : const Color(0xFFE0E3E9));
    final iconSize = compact ? 56.r : 88.r;
    final iconGlyph = compact ? 24.sp : 36.sp;

    final iconBadge = Container(
      width: iconSize,
      height: iconSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            HomeLook.of(context).soft(primary.withValues(alpha: isDark ? 0.28 : 0.16)),
            HomeLook.of(context).soft(primary.withValues(alpha: isDark ? 0.1 : 0.05)),
          ],
        ),
        border: Border.all(color: HomeLook.of(context).line(primary.withValues(alpha: 0.22))),
      ),
      child: Icon(icon, size: iconGlyph, color: primary),
    );

    if (compact) {
      return Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              iconBadge,
              SizedBox(width: 12.w),
              Flexible(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        color: HomeLook.of(context).title,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        height: 1.35,
                        color: HomeLook.of(context).subtitle,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            iconBadge,
            SizedBox(height: 18.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                color: HomeLook.of(context).title,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w500,
                height: 1.45,
                color: HomeLook.of(context).subtitle,
              ),
            ),
            if (hint != null && hint!.isNotEmpty) ...[
              SizedBox(height: 18.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(hintIcon, size: 14.sp, color: primary),
                    SizedBox(width: 6.w),
                    Flexible(
                      child: Text(
                        hint!,
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: HomeLook.of(context).subtitle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
