import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_look.dart';

import '../../../../exports.dart';

/// "3-month follow-up due" on Home (spec 1.1), built like "Add outcomes".
/// Shows only when the v4 home sends `follow_up_due`; v3 home is unchanged.
class HomeFollowUpDueSection extends StatelessWidget {
  const HomeFollowUpDueSection({
    super.key,
    required this.isDark,
    required this.patients,
    required this.onOpen,
    this.totalCount,
    this.onOpenWeeklyList,
  });

  final bool isDark;
  final List<PatientHomeDataModel> patients;
  final ValueChanged<PatientHomeDataModel> onOpen;

  /// `follow_up_due_count`: all due cases (the list holds at most 3).
  final int? totalCount;

  /// Opens the "My cases due" tool page.
  final VoidCallback? onOpenWeeklyList;

  static const _maxRows = 3;

  @override
  Widget build(BuildContext context) {
    if (patients.isEmpty) return const SizedBox.shrink();
    final look = HomeLook.of(context);
    return Column(
      key: const ValueKey('home-follow-up-due'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSectionHeader(
          title: context.tr('3-month follow-up due'),
          isDark: isDark,
          badgeCount: (totalCount ?? 0) > patients.length
              ? totalCount
              : patients.length,
        ),
        SizedBox(height: 10.h),
        for (final p in patients.take(_maxRows))
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16.r),
                onTap: () {
                  unawaited(
                    AppAnalytics.track('home_task_opened', {
                      'type': 'follow_up',
                    }),
                  );
                  onOpen(p);
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 10.h,
                  ),
                  decoration: look.card(),
                  child: Row(
                    children: [
                      Icon(
                        Icons.event_repeat_rounded,
                        size: 18.sp,
                        color: look.warning,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          _caseLabel(p),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            color: look.title,
                          ),
                        ),
                      ),
                      if (_dueLabel(context, p) case final due?)
                        Text(
                          due,
                          textDirection: TextDirection.ltr,
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w700,
                            color: look.warning,
                          ),
                        ),
                      Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.chevron_left_rounded
                            : Icons.chevron_right_rounded,
                        size: 18.sp,
                        color: look.subtitle,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (onOpenWeeklyList != null)
          TextButton.icon(
            key: const ValueKey('home-weekly-list'),
            onPressed: () {
              unawaited(
                AppAnalytics.track('home_task_opened', {'type': 'weekly_list'}),
              );
              onOpenWeeklyList!();
            },
            icon: Icon(Icons.list_alt_rounded, size: 16.sp),
            label: Text(context.tr('Open my weekly list')),
          ),
      ],
    );
  }

  static String _caseLabel(PatientHomeDataModel p) {
    final name = p.name?.trim();
    if (name != null && name.isNotEmpty) return name;
    return LocalizationService.instance
        .translate('Patient #{id}')
        .replaceAll('{id}', '${p.id ?? ''}');
  }

  static String? _dueLabel(BuildContext context, PatientHomeDataModel p) {
    final date = DateTime.tryParse(p.followUpDate ?? '');
    if (date == null) return null;
    return context.nlDates('d MMM').format(date);
  }
}
