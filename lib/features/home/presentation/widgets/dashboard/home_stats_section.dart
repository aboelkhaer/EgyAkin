import 'package:egy_akin/app/constants/app_tokens.dart';
import '../../../../../exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_look.dart';

class HomeStatsSection extends StatelessWidget {
  final bool isDark;
  final int myPatientsCount;
  final int allPatientsCount;
  final int score;
  final int myPatientsDelta;
  final int allPatientsDelta;
  final int scoreDelta;

  /// False for a doctor without view-all-patients: the card is left out.
  final bool showAllPatients;

  const HomeStatsSection({
    super.key,
    required this.isDark,
    required this.myPatientsCount,
    required this.allPatientsCount,
    required this.score,
    this.myPatientsDelta = 0,
    this.allPatientsDelta = 0,
    this.scoreDelta = 0,
    this.showAllPatients = true,
    this.onPatients,
    this.onScore,
  });

  /// Opens the Patients tab.
  final VoidCallback? onPatients;

  /// What earned the points, and how to earn more.
  final VoidCallback? onScore;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            isDark: isDark,
            icon: Icons.groups_rounded,
            iconColor: HomeLook.of(context).primary,
            tint: HomeLook.of(context).primary,
            value: '$myPatientsCount',
            delta: myPatientsDelta != 0 ? '+$myPatientsDelta' : null,
            label: context.tr(AppStrings.myPatients),
            onTap: onPatients,
          ),
        ),
        if (showAllPatients) ...[
          SizedBox(width: 8.w),
          Expanded(
            child: _StatCard(
              isDark: isDark,
              icon: Icons.apartment_rounded,
              iconColor: HomeLook.of(context).primary,
              tint: HomeLook.of(context).primary,
              value: '$allPatientsCount',
              delta: allPatientsDelta != 0 ? '+$allPatientsDelta' : null,
              label: context.tr(AppStrings.allPatients),
              onTap: onPatients,
            ),
          ),
        ],
        SizedBox(width: 8.w),
        Expanded(
          child: _StatCard(
            isDark: isDark,
            icon: Icons.workspace_premium_rounded,
            iconColor: HomeLook.of(context).primary,
            tint: HomeLook.of(context).primary,
            value: '$score',
            delta: scoreDelta != 0 ? '↑$scoreDelta' : null,
            label: context.tr(AppStrings.score),
            onTap: onScore,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final bool isDark;
  final IconData icon;
  final Color iconColor;
  final Color tint;
  final String value;
  final String? delta;
  final String label;
  final VoidCallback? onTap;

  const _StatCard({
    required this.isDark,
    required this.icon,
    required this.iconColor,
    required this.tint,
    required this.value,
    required this.delta,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final card = _card(context);
    if (onTap == null) return card;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: card,
      ),
    );
  }

  Widget _card(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(10.w, 10.h, 10.w, 10.h),
      decoration: HomeLook.of(context).card(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26.r,
            height: 26.r,
            decoration: BoxDecoration(
              color: tint.withOpacity(isDark ? 0.25 : 0.15),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(icon, size: 14.sp, color: iconColor),
          ),
          SizedBox(height: 8.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                fit: FlexFit.loose,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    value,
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                      color: HomeLook.of(context).title,
                    ),
                  ),
                ),
              ),
              if (delta != null && delta!.isNotEmpty) ...[
                SizedBox(width: 4.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                  decoration: BoxDecoration(
                    color: HomeLook.of(context).success.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    delta!,
                    maxLines: 1,
                    softWrap: false,
                    style: TextStyle(
                      fontSize: 9.5.sp,
                      fontWeight: FontWeight.w700,
                      color: context.tokens.successText,
                    ),
                  ),
                ),
              ],
            ],
          ),
          SizedBox(height: 4.h),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 10.sp,
              fontWeight: FontWeight.w600,
              color: HomeLook.of(context).subtitle,
            ),
          ),
        ],
      ),
    );
  }
}
