import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';

import '../../../../exports.dart';
import 'consult_look.dart';

class SendConsultationLoadingList extends StatelessWidget {
  final bool isDark;
  final int count;

  const SendConsultationLoadingList({
    super.key,
    required this.isDark,
    this.count = 6,
  });

  @override
  Widget build(BuildContext context) => NLSkeleton(
    kind: NLSkeletonKind.people,
    count: count,
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
    isDark: isDark,
  );
}

class SendConsultationSendingOverlay extends StatelessWidget {
  final bool isDark;
  final String? label;

  const SendConsultationSendingOverlay({
    super.key,
    required this.isDark,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    final primary = HomeDashboardColors.primary(isDark);
    final text = label ?? context.tr(AppStrings.sendingEllipsis);

    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 40.w),
        padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 22.h),
        decoration: HomeDashboardDecor.card(isDark),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 28.sp,
              height: 28.sp,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: primary,
              ),
            ),
            SizedBox(height: 14.h),
            Text(
              text,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: HomeDashboardColors.title(isDark),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SendConsultationEmptyState extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final String title;
  final String subtitle;

  /// Shows what the search finds doctors by.
  final bool ways;

  const SendConsultationEmptyState({
    super.key,
    required this.isDark,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.ways = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = consultColors(isDark);
    final type = context.nlType;
    Widget way(IconData icon, String label) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c.hairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: c.accent),
          const SizedBox(width: 6),
          Text(
            context.tr(label),
            style: type.small.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: c.text,
            ),
          ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - 24).clamp(0, double.infinity),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 380),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ConsultArt(
                      colors: c,
                      icon: icon,
                      first: Icons.local_hospital_outlined,
                      second: Icons.verified_outlined,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: type.heading2.copyWith(
                        fontSize: 20,
                        color: c.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: type.body.copyWith(
                        fontSize: 14,
                        height: 1.5,
                        color: c.muted,
                      ),
                    ),
                    if (ways) ...[
                      const SizedBox(height: 18),
                      ExcludeSemantics(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            way(Icons.person_outline_rounded, 'Name'),
                            way(Icons.local_hospital_outlined, 'Hospital'),
                            way(Icons.mail_outline_rounded, 'Email'),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
