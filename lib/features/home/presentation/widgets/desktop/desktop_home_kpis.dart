import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:intl/intl.dart';

/// Four KPI tiles: my patients, all patients, pending outcomes and score,
/// with this week's gains from `week_recap`.
class DesktopHomeKpis extends StatelessWidget {
  const DesktopHomeKpis({
    super.key,
    required this.myPatients,
    required this.myPatientsAdded,
    required this.allPatients,
    required this.allPatientsAdded,
    required this.pendingOutcomes,
    required this.score,
    required this.pointsEarned,
    required this.onPendingOutcomes,
    required this.onPatients,
    required this.onScore,
    this.showAllPatients = true,
  });

  final int myPatients;
  final int myPatientsAdded;
  final int allPatients;
  final int allPatientsAdded;
  final int pendingOutcomes;
  final int score;
  final int pointsEarned;

  /// False for a doctor without view-all-patients: the tile is left out.
  final bool showAllPatients;

  /// Opens My patients filtered to those without an outcome.
  final VoidCallback onPendingOutcomes;
  final VoidCallback onPatients;
  final VoidCallback onScore;

  static final _number = NumberFormat.decimalPattern();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final thisWeek = context.tr(AppStrings.thisWeek);
    String? gain(int value) => value > 0 ? '+${_number.format(value)}' : null;
    String? note(int value) => value > 0 ? thisWeek : null;

    final tiles = [
      AppKpiTile(
        label: context.tr(AppStrings.myPatients),
        value: _number.format(myPatients),
        delta: gain(myPatientsAdded),
        note: note(myPatientsAdded),
        onTap: onPatients,
      ),
      if (showAllPatients)
        AppKpiTile(
          label: context.tr(AppStrings.allPatients),
          value: _number.format(allPatients),
          delta: gain(allPatientsAdded),
          note: note(allPatientsAdded),
          onTap: onPatients,
        ),
      AppKpiTile(
        label: context.tr(AppStrings.pendingOutcomesLabel),
        value: _number.format(pendingOutcomes),
        valueColor: pendingOutcomes > 0 ? t.warningText : null,
        onTap: onPendingOutcomes,
      ),
      AppKpiTile(
        label: context.tr(AppStrings.score),
        value: _number.format(score),
        delta: gain(pointsEarned),
        note: note(pointsEarned),
        onTap: onScore,
      ),
    ];

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpace.lg),
            Expanded(child: tiles[i]),
          ],
        ],
      ),
    );
  }
}
