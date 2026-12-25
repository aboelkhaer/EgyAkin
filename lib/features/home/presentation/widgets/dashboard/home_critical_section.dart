import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_look.dart';

import '../../../../../exports.dart';
import 'home_case_words.dart';
import 'home_dashboard_shared.dart';

/// "Critical alerts" on the phone Home, above everything else that waits:
/// the case and, in a few words, why.
class HomeCriticalSection extends StatelessWidget {
  const HomeCriticalSection({
    super.key,
    required this.isDark,
    required this.cases,
    required this.onOpen,
  });

  final bool isDark;
  final List<CriticalCaseModel> cases;
  final ValueChanged<CriticalCaseModel> onOpen;

  @override
  Widget build(BuildContext context) {
    if (cases.isEmpty) return const SizedBox.shrink();
    final look = HomeLook.of(context);
    return Column(
      key: const ValueKey('home-critical'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSectionHeader(
          title: context.tr('Critical alerts'),
          isDark: isDark,
          leadingIcon: Icons.warning_amber_rounded,
          badgeCount: cases.length,
        ),
        SizedBox(height: 10.h),
        for (final item in cases)
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                key: ValueKey('home-critical-${item.patientId}'),
                borderRadius: BorderRadius.circular(16.r),
                onTap: () => onOpen(item),
                child: Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: look.card().copyWith(
                    border: Border.all(color: look.danger),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 20.sp,
                        color: look.danger,
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            NLOwnText(
                              criticalCaseName(context, item),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w700,
                                color: look.title,
                              ),
                            ),
                            SizedBox(height: 3.h),
                            Text(
                              criticalCaseWords(context, item),
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                fontWeight: FontWeight.w600,
                                color: look.danger,
                              ),
                            ),
                          ],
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
      ],
    );
  }
}
