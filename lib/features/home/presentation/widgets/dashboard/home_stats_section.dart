import 'package:egy_akin/app/theme/new_look/new_look.dart';
import '../../../../../exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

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
    final c = context.nl;
    final stats = [
      _Stat(
        icon: Icons.groups_rounded,
        value: myPatientsCount,
        delta: myPatientsDelta != 0 ? '+$myPatientsDelta' : null,
        label: context.tr(AppStrings.myPatients),
        onTap: onPatients,
      ),
      if (showAllPatients)
        _Stat(
          icon: Icons.apartment_rounded,
          value: allPatientsCount,
          delta: allPatientsDelta != 0 ? '+$allPatientsDelta' : null,
          label: context.tr(AppStrings.allPatients),
          onTap: onPatients,
        ),
      _Stat(
        icon: Icons.workspace_premium_rounded,
        value: score,
        delta: scoreDelta != 0 ? '↑$scoreDelta' : null,
        label: context.tr(AppStrings.score),
        onTap: onScore,
      ),
    ];
    return HomeSurface(
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, stat) in stats.indexed) ...[
              if (i > 0)
                VerticalDivider(
                  width: 1,
                  thickness: 1,
                  indent: 16,
                  endIndent: 16,
                  color: c.hairline,
                ),
              Expanded(child: stat),
            ],
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.value,
    required this.delta,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final int value;
  final String? delta;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final number = TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      height: 1.15,
      letterSpacing: -.4,
      fontFeatures: const [FontFeature.tabularFigures()],
      color: c.text,
    );
    return InkWell(
      onTap: onTap,
      splashColor: c.accent.withValues(alpha: .08),
      highlightColor: c.accent.withValues(alpha: .04),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 14, 10, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                NLIconTile(icon, size: 30),
                if (delta case final delta? when delta.isNotEmpty) ...[
                  const SizedBox(width: 6),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: c.successFill,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          delta,
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: c.success,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            Semantics(
              label: '$value',
              excludeSemantics: true,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: HomeEase(
                  value: value.toDouble(),
                  order: 4,
                  builder: (context, shown) => Text(
                    '${shown.round()}',
                    maxLines: 1,
                    softWrap: false,
                    style: number,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: c.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
