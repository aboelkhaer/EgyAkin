import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/exports.dart';

class PatientCommentsLoadingList extends StatelessWidget {
  final bool isDark;
  final int count;

  const PatientCommentsLoadingList({
    super.key,
    required this.isDark,
    this.count = 5,
  });

  @override
  Widget build(BuildContext context) => NLSkeleton(
    kind: NLSkeletonKind.people,
    count: count,
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
    framed: false,
    isDark: isDark,
  );
}

class PatientCommentsEmptyState extends StatelessWidget {
  final bool isDark;

  const PatientCommentsEmptyState({
    super.key,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final primary = HomeDashboardColors.primary(isDark);

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 36.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72.r,
              height: 72.r,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: AppColors.brandGradientColors(context),
                ),
                borderRadius: BorderRadius.circular(22.r),
                boxShadow: [
                  BoxShadow(
                    color: primary.withOpacity(isDark ? 0.35 : 0.22),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(
                Icons.forum_rounded,
                size: 30.sp,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 18.h),
            Text(
              context.tr(AppStrings.startTheDiscussion),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17.sp,
                fontWeight: FontWeight.w800,
                color: HomeDashboardColors.title(isDark),
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              context.tr(AppStrings.shareClinicalNotesAndCollaborate),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.sp,
                height: 1.45,
                color: HomeDashboardColors.subtitle(isDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
