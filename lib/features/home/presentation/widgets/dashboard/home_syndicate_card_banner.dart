import 'package:egy_akin/features/profile/presentation/widgets/phone_profile_parts.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_look.dart';
import 'home_email_verification_banner.dart';
import '../../../../../exports.dart';

String resolvedUserType(
  HomeModelResponse? homeData, {
  DoctorModel? doctor,
}) {
  final homeType = (homeData?.userType ?? '').trim().toLowerCase();
  final doctorType = (doctor?.userType ?? '').trim().toLowerCase();
  // Prefer home payload — it is synced on profile save / getHome.
  if (homeType.isNotEmpty) return homeType;
  return doctorType;
}

bool isResearchMember(
  HomeModelResponse? homeData, {
  DoctorModel? doctor,
}) {
  return resolvedUserType(homeData, doctor: doctor) == 'medical_statistics';
}

bool isNormalMember(
  HomeModelResponse? homeData, {
  DoctorModel? doctor,
}) {
  return resolvedUserType(homeData, doctor: doctor) == 'normal';
}

/// Research member + email verified + syndicate card not verified yet.
bool needsSyndicateCardVerification({
  required DoctorModel doctor,
  required HomeModelResponse homeData,
}) {
  if (!isResearchMember(homeData, doctor: doctor)) return false;
  if (!isDoctorEmailVerified(doctor: doctor, homeData: homeData)) return false;
  if (isVerifiedUser(homeData.isSyndicateCardRequired)) return false;
  return true;
}

bool isSyndicateCardPending(HomeModelResponse homeData) {
  return homeData.isSyndicateCardRequired ==
      VerificationBySyndicateCard.Pending.name;
}

/// Profile status card for syndicate card verification (research members).
class ProfileSyndicateCardStatus extends StatelessWidget {
  final bool isDark;
  final bool isPending;
  final bool isUploading;
  final VoidCallback? onTap;

  /// Why the last card was not accepted.
  final String? refusal;

  const ProfileSyndicateCardStatus({
    super.key,
    required this.isDark,
    required this.isPending,
    required this.isUploading,
    required this.onTap,
    this.refusal,
  });

  @override
  Widget build(BuildContext context) {
    final accent = isPending
        ? const Color(0xFFC96A12)
        : const Color(0xFFEA580C);
    final cardBg = HomeLook.of(context).cardBg;
    final title = isPending
        ? context.tr(AppStrings.waitingForApproval)
        : context.tr(AppStrings.verifyYourSyndicateCard);
    final subtitle = isPending
        ? context.tr(AppStrings.pendingReview)
        : (refusal ?? '').trim().isNotEmpty
        ? '${context.tr('We could not approve the card you sent:')} ${refusal!.trim()}'
        : context.tr(AppStrings.tapToUploadSyndicateCard);

    if (HomeLook.of(context).nl case final c?) {
      return PhoneProfileNotice(
        icon: isPending ? Icons.hourglass_top_rounded : Icons.badge_outlined,
        tone: c.warning,
        title: title,
        subtitle: subtitle,
        badge: isPending ? context.tr(AppStrings.pendingReview) : null,
        busy: isUploading,
        onTap: isUploading ? null : onTap,
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isUploading ? null : onTap,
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
                child: isUploading
                    ? Padding(
                        padding: EdgeInsets.all(10.w),
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: accent,
                        ),
                      )
                    : Icon(
                        isPending
                            ? Icons.hourglass_top_rounded
                            : Icons.badge_outlined,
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
                      subtitle,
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
              if (isPending)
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
                    context.tr(AppStrings.pendingReview),
                    style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                )
              else
                Icon(
                  Icons.chevron_right_rounded,
                  color: accent,
                  size: 22.sp,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
