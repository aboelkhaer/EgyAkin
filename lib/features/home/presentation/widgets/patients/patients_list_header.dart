import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';

import '../../../../../exports.dart';
import 'desktop/desktop_patients_list.dart' show DesktopFilterChipData;

/// The line over the phone's patients list: which patients these are, and
/// what can be done with them. The actions sit beside the title while both
/// fit; with a filter on, or with large text, they go under it, so the title
/// is never squeezed into a narrow column.
class PatientsListHeader extends StatelessWidget {
  const PatientsListHeader({
    super.key,
    required this.title,
    required this.isDark,
    required this.actions,
  });

  final String title;
  final bool isDark;
  final List<PatientsListAction> actions;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12.w,
      runSpacing: 2.h,
      children: [
        Text(
          title,
          key: const ValueKey('patients-list-title'),
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w700,
            color: HomeDashboardColors.title(isDark),
          ),
        ),
        Wrap(
          spacing: 12.w,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: actions,
        ),
      ],
    ),
  );
}

/// One of the header's actions: an icon and a word.
class PatientsListAction extends StatelessWidget {
  const PatientsListAction({
    super.key,
    required this.label,
    required this.onTap,
    required this.color,
    this.icon,
    this.busy = false,
  });

  final String label;

  /// Null while it can't be used.
  final VoidCallback? onTap;
  final Color color;
  final IconData? icon;

  /// A spinner in place of the icon.
  final bool busy;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 8.h),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (busy)
              SizedBox(
                width: 14.sp,
                height: 14.sp,
                child: CircularProgressIndicator(strokeWidth: 2, color: color),
              )
            else if (icon != null)
              Icon(icon, size: 16.sp, color: color),
            if (busy || icon != null) SizedBox(width: 4.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The filters on the phone's list, each with its own x, in one line that
/// moves sideways.
class PatientsFilterChips extends StatelessWidget {
  const PatientsFilterChips({super.key, required this.chips});

  final List<DesktopFilterChipData> chips;

  @override
  Widget build(BuildContext context) {
    if (chips.isEmpty) return const SizedBox.shrink();
    final t = context.tokens;
    return SizedBox(
      height: 40.h,
      child: ListView.separated(
        key: const ValueKey('patients-filter-chips'),
        scrollDirection: Axis.horizontal,
        itemCount: chips.length,
        separatorBuilder: (_, _) => SizedBox(width: 6.w),
        itemBuilder: (context, i) => Center(
          child: Semantics(
            button: true,
            label: '${context.tr('Remove')} ${chips[i].label}',
            child: Material(
              color: t.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              child: InkWell(
                onTap: chips[i].onRemove,
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 7.h,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: 240.w),
                        child: Text(
                          chips[i].label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            color: t.primaryText,
                          ),
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Icon(
                        Icons.close_rounded,
                        size: 14.sp,
                        color: t.primaryText,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
