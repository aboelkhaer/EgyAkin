import 'package:egy_akin/app/theme/new_look/new_look.dart';
import '../../../../../exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_look.dart';
import 'home_dashboard_shared.dart';

class HomeOutcomesSection extends StatelessWidget {
  final bool isDark;
  final List<PatientHomeDataModel> outcomes;
  final int badgeCount;
  final VoidCallback? onViewAll;
  final ValueChanged<PatientHomeDataModel>? onAddOutcome;

  const HomeOutcomesSection({
    super.key,
    required this.isDark,
    required this.outcomes,
    this.badgeCount = 0,
    this.onViewAll,
    this.onAddOutcome,
  });

  @override
  Widget build(BuildContext context) {
    if (outcomes.isEmpty && badgeCount <= 0) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSectionHeader(
          title: context.tr(AppStrings.addOutcomes),
          isDark: isDark,
          badgeCount: badgeCount > 0 ? badgeCount : outcomes.length,
          actionLabel: context.tr(AppStrings.viewAll),
          onAction: onViewAll,
        ),
        if (outcomes.isNotEmpty) ...[
          SizedBox(height: 10.h),
          ...outcomes.map(
            (item) => Padding(
              padding: EdgeInsets.only(bottom: 8.h),
              child: _OutcomeCard(
                isDark: isDark,
                item: item,
                onAddOutcome: onAddOutcome,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _OutcomeCard extends StatelessWidget {
  final bool isDark;
  final PatientHomeDataModel item;
  final ValueChanged<PatientHomeDataModel>? onAddOutcome;

  const _OutcomeCard({
    required this.isDark,
    required this.item,
    this.onAddOutcome,
  });

  @override
  Widget build(BuildContext context) {
    final name = item.name?.trim().isNotEmpty == true
        ? item.name!.trim()
        : context
            .tr('Patient #{id}')
            .replaceAll('{id}', '${item.id ?? ''}');
    final contextLabel = [
      if (item.hospital?.trim().isNotEmpty == true) item.hospital!.trim(),
      if (item.doctor != null)
        [
          item.doctor!.firstName,
          item.doctor!.lastName,
        ].where((e) => e != null && e.trim().isNotEmpty).join(' '),
    ].where((e) => e.isNotEmpty).join(' · ');

    return Container(
      padding: EdgeInsets.all(10.w),
      decoration: HomeLook.of(context).card(),
      child: Row(
        children: [
          HomeInitialsAvatar(
            initials: _initialsFromName(name),
            radius: 16,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NLOwnText(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: HomeLook.of(context).title,
                  ),
                ),
                SizedBox(height: 3.h),
                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 11.sp,
                      color: HomeLook.of(context).warning,
                    ),
                    SizedBox(width: 3.w),
                    Text(
                      context.tr(AppStrings.pendingUpper),
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w800,
                        color: HomeLook.of(context).warning,
                        letterSpacing: 0.2,
                      ),
                    ),
                    if (contextLabel.isNotEmpty) ...[
                      SizedBox(width: 6.w),
                      Flexible(
                        child: Text(
                          contextLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: HomeLook.of(context).subtitle,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: 6.w),
          SizedBox(
            height: 30.h,
            child: ElevatedButton.icon(
              onPressed: onAddOutcome == null ? null : () => onAddOutcome!(item),
              style: ElevatedButton.styleFrom(
                backgroundColor: HomeLook.of(context).primaryFill,
                foregroundColor: HomeLook.of(context).onPrimaryFill,
                backgroundBuilder: nlGradientBackground(
                  context.nl.primaryGradient,
                  radius: 8.r,
                ),
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 10.w),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              icon: Icon(Icons.add_rounded, size: 14.sp),
              label: Text(
                context.tr(AppStrings.outcome),
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _initialsFromName(String name) {
  final parts =
      name.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return 'P';
  if (parts.length == 1) {
    return parts.first.substring(0, 1).toUpperCase();
  }
  return ('${parts.first[0]}${parts.last[0]}').toUpperCase();
}
