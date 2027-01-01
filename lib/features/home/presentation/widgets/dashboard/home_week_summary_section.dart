import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_look.dart';
import 'package:egy_akin/features/score_history/presentation/signed_points.dart';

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

    final look = HomeLook.of(context);
    final range = weekRange(context, summary) ?? '';
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: look.card(color: look.tintedCardBg),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: HomeSectionHeader(
                  title: context.tr(AppStrings.thisWeek),
                  leadingIcon: Icons.show_chart_rounded,
                  isDark: isDark,
                ),
              ),
              if (range.isNotEmpty) ...[
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 130),
                  child: Text(
                    range,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: look.subtitle),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Expanded(
                  child: _WeekMetric(
                    icon: Icons.check_circle_rounded,
                    iconColor: look.success,
                    value: '$outcomes',
                    label: context.tr(AppStrings.outcomes),
                  ),
                ),
                Expanded(
                  child: _WeekMetric(
                    icon: Icons.person_add_alt_1_rounded,
                    iconColor: look.primary,
                    value: '+$newPatients',
                    label: context.tr(AppStrings.newPatients),
                  ),
                ),
                Expanded(
                  child: _WeekMetric(
                    icon: Icons.emoji_events_rounded,
                    iconColor: look.warning,
                    value: signedPoints(points),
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
  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  const _WeekMetric({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final look = HomeLook.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      decoration: BoxDecoration(
        color: iconColor.withValues(alpha: look.isDark ? .1 : .06),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: iconColor),
                const SizedBox(width: 5),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                    color: look.title,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: look.subtitle),
          ),
        ],
      ),
    );
  }
}
