import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_look.dart';

import '../../../../../exports.dart';
import '../week_range.dart';

class HomeWeekSummarySection extends StatelessWidget {
  final bool isDark;
  final WeekRecapModel summary;

  const HomeWeekSummarySection({
    super.key,
    required this.isDark,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    final outcomes = summary.outcomesSubmitted ?? 0;
    final newPatients = summary.patientsAdded ?? 0;
    final points = summary.pointsEarned ?? 0;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: HomeLook.of(context).card(color: HomeLook.of(context).tintedCardBg),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.show_chart_rounded,
                size: 14.sp,
                color: HomeLook.of(context).primary,
              ),
              SizedBox(width: 6.w),
              Text(
                context.tr(AppStrings.thisWeek),
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: HomeLook.of(context).title,
                ),
              ),
              const Spacer(),
              Text(
                weekRange(context, summary) ?? '',
                style: TextStyle(
                  fontSize: 10.sp,
                  color: HomeLook.of(context).subtitle,
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _WeekMetric(
                    isDark: isDark,
                    icon: Icons.check_circle_rounded,
                    iconColor: HomeLook.of(context).success,
                    value: '$outcomes',
                    label: context.tr(AppStrings.outcomes),
                  ),
                ),
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: HomeLook.of(context).border,
                ),
                Expanded(
                  child: _WeekMetric(
                    isDark: isDark,
                    icon: Icons.person_add_alt_1_rounded,
                    iconColor: HomeLook.of(context).primary,
                    value: '+$newPatients',
                    label: context.tr(AppStrings.newPatients),
                  ),
                ),
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: HomeLook.of(context).border,
                ),
                Expanded(
                  child: _WeekMetric(
                    isDark: isDark,
                    icon: Icons.emoji_events_rounded,
                    iconColor: HomeLook.of(context).warning,
                    value: '+$points',
                    label: context.tr(AppStrings.points),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeekMetric extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _WeekMetric({
    required this.isDark,
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14.sp, color: iconColor),
            SizedBox(width: 4.w),
            Text(
              value,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w800,
                height: 1.1,
                color: HomeLook.of(context).title,
              ),
            ),
          ],
        ),
        SizedBox(height: 2.h),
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
