import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';

import '../../../../exports.dart';

class SendConsultationHeader extends StatelessWidget {
  final bool isDark;
  final String title;
  final String subtitle;
  final int selectedCount;
  final VoidCallback onBack;

  const SendConsultationHeader({
    super.key,
    required this.isDark,
    required this.title,
    required this.subtitle,
    required this.selectedCount,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final primary = HomeDashboardColors.primary(isDark);
    final top = MediaQuery.paddingOf(context).top;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark
          ? SystemUiOverlayStyle.light
              .copyWith(statusBarColor: Colors.transparent)
          : SystemUiOverlayStyle.dark
              .copyWith(statusBarColor: Colors.transparent),
      child: Container(
        width: double.infinity,
        padding: EdgeInsetsDirectional.fromSTEB(12.w, top + 8.h, 16.w, 16.h),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              HomeDashboardColors.header(isDark),
              HomeDashboardColors.scaffold(isDark),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Material(
                  color: isDark ? const Color(0xFF3A3337) : Colors.white,
                  shape: const CircleBorder(),
                  child: Semantics(
                    button: true,
                    label: context.tr('Back'),
                    child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onBack,
                    child: Container(
                      width: 36.r,
                      height: 36.r,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark
                              ? const Color(0xFF463E42)
                              : HomeDashboardColors.border(isDark),
                        ),
                      ),
                      child: Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 16.sp,
                        color: HomeDashboardColors.title(isDark),
                      ),
                    ),
                  ),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: PageFromLine(
                    name: title,
                    color: HomeDashboardColors.subtitle(isDark),
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                        color: HomeDashboardColors.title(isDark),
                      ),
                    ),
                  ),
                ),
                if (selectedCount > 0)
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                    decoration: BoxDecoration(
                      color: primary.withOpacity(isDark ? 0.25 : 0.12),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text(
                      '$selectedCount ${context.tr(AppStrings.selectedLower)}',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w700,
                        color: primary,
                      ),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: EdgeInsetsDirectional.only(start: 48.w, end: 8.w),
              child: Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: HomeDashboardColors.subtitle(isDark),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
