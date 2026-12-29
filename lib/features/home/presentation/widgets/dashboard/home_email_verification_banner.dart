import 'package:egy_akin/features/profile/presentation/widgets/phone_profile_parts.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_look.dart';
import '../../../../../exports.dart';

bool isDoctorEmailVerified({
  required DoctorModel doctor,
  HomeModelResponse? homeData,
}) {
  final verifiedAt = doctor.emailVerifiedAt?.trim();
  final hasVerifiedAt = verifiedAt != null && verifiedAt.isNotEmpty;
  // Require both the account flag and a local verified-at timestamp so a
  // stale `/user/me` `verified: true` cannot resurrect after an email change.
  return homeData?.verified == true && hasVerifiedAt;
}

/// Compact profile status card for email verification.
class ProfileEmailVerificationStatus extends StatelessWidget {
  final bool isDark;
  final bool isVerified;
  final String? email;
  final VoidCallback? onTap;

  const ProfileEmailVerificationStatus({
    super.key,
    required this.isDark,
    required this.isVerified,
    required this.email,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = isVerified
        ? HomeLook.of(context).success
        : const Color(0xFFC96A12);
    final cardBg = HomeLook.of(context).cardBg;
    final title = isVerified
        ? context.tr(AppStrings.emailVerified)
        : context.tr(AppStrings.emailNotVerified);
    final subtitle = isVerified
        ? context.tr(AppStrings.yourEmailIsVerified)
        : context.tr(AppStrings.tapToVerifyYourEmail);

    if (HomeLook.of(context).nl case final c?) {
      return PhoneProfileNotice(
        icon: isVerified
            ? Icons.verified_rounded
            : Icons.mark_email_unread_outlined,
        tone: isVerified ? c.success : c.warning,
        title: title,
        subtitle: email != null && email!.isNotEmpty
            ? '$subtitle\n$email'
            : subtitle,
        badge: isVerified ? context.tr(AppStrings.verified) : null,
        onTap: isVerified ? null : onTap,
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isVerified ? null : onTap,
        borderRadius: BorderRadius.circular(18.r),
        child: Ink(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18.r),
            border: Border.all(
              color: accent.withOpacity(isDark ? 0.35 : 0.28),
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ],
          ),
          child: Row(
            children: [
              Container(
                width: 42.w,
                height: 42.w,
                decoration: BoxDecoration(
                  color: accent.withOpacity(isDark ? 0.22 : 0.14),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  isVerified
                      ? Icons.verified_rounded
                      : Icons.mark_email_unread_outlined,
                  color: accent,
                  size: 22.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? HomeLook.of(context).title
                            : const Color(0xFF16131A),
                      ),
                    ),
                    SizedBox(height: 3.h),
                    Text(
                      email != null && email!.isNotEmpty
                          ? '$subtitle\n$email'
                          : subtitle,
                      style: TextStyle(
                        fontSize: 11.sp,
                        height: 1.3,
                        color: isDark
                            ? HomeLook.of(context).subtitle
                            : const Color(0xFF6A6470),
                      ),
                    ),
                  ],
                ),
              ),
              if (!isVerified)
                Icon(
                  Icons.chevron_right_rounded,
                  color: accent,
                  size: 22.sp,
                )
              else
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 8.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withOpacity(isDark ? 0.2 : 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    context.tr(AppStrings.verified),
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
