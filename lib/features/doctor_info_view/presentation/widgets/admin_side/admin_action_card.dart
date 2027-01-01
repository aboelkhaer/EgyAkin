import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';

import '../../../../../exports.dart';

/// Draws the admin tools below it in the look of the doctor's profile.
class AdminToolsLook extends InheritedWidget {
  const AdminToolsLook({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AdminToolsLook>() != null;

  @override
  bool updateShouldNotify(AdminToolsLook oldWidget) => false;
}

/// Says why [change] was not made, when the server refused or did not answer.
Future<void> showAdminProblem(
  BuildContext context,
  Future<String?> change,
) async {
  final problem = await change;
  if (problem == null || !context.mounted) return;
  customSnackBar(context: context, message: problem);
}

class AdminActionCard extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final bool value;

  /// Null while a change is on its way to the server.
  final ValueChanged<bool>? onChanged;
  final Widget? footer;

  const AdminActionCard({
    super.key,
    required this.isDark,
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    if (AdminToolsLook.of(context)) return _look(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsetsDirectional.fromSTEB(12.w, 12.h, 8.w, 12.h),
      decoration: HomeDashboardDecor.card(isDark).copyWith(
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36.r,
                height: 36.r,
                decoration: BoxDecoration(
                  color: accent.withOpacity(isDark ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(11.r),
                ),
                child: Icon(icon, size: 18.sp, color: accent),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.replaceAll(':', ''),
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w800,
                        color: HomeDashboardColors.title(isDark),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        color: HomeDashboardColors.subtitle(isDark),
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: value,
                onChanged: onChanged,
                activeColor: HomeDashboardColors.primary(isDark),
              ),
            ],
          ),
          if (footer != null) ...[
            SizedBox(height: 10.h),
            footer!,
          ],
        ],
      ),
    );
  }

  Widget _look(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Container(
      width: double.infinity,
      padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 8, 10),
      decoration: BoxDecoration(
        color: c.isDark ? c.text.withValues(alpha: .06) : c.background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: c.isDark ? .2 : .12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title.replaceAll(':', ''),
                      style: type.label.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: type.small.copyWith(
                        fontSize: 12.5,
                        color: c.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: value,
                onChanged: onChanged,
                activeTrackColor: c.primary,
                inactiveTrackColor: c.segmentTrack,
                inactiveThumbColor: c.muted,
                trackOutlineColor: WidgetStatePropertyAll(
                  value ? Colors.transparent : c.border,
                ),
              ),
            ],
          ),
          if (footer != null) ...[
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 4),
              child: footer!,
            ),
          ],
        ],
      ),
    );
  }
}
