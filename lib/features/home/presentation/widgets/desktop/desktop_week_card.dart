import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:intl/intl.dart';

/// Purple "This week" card: new patients, outcomes submitted and points
/// earned, from `week_recap`.
class DesktopWeekCard extends StatelessWidget {
  const DesktopWeekCard({super.key, required this.summary});

  final WeekRecapModel summary;

  String? _range(String locale) {
    final from = DateTime.tryParse(summary.from ?? '');
    final to = DateTime.tryParse(summary.to ?? '');
    if (from == null || to == null) return null;
    final format = DateFormat('MMM d', locale)..useNativeDigits = false;
    return '${format.format(from)} – ${format.format(to)}';
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final range = _range(context.currentLocale?.languageCode ?? 'en');
    final soft = t.onPrimary.withValues(alpha: 0.78);
    Widget stat(String label, int value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            NumberFormat.decimalPattern().format(value),
            style: AppText.kpi.copyWith(color: t.onPrimary, fontSize: 24),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.caption.copyWith(color: soft),
          ),
        ],
      ),
    );

    return AppCard(
      color: t.primary,
      borderColor: t.primary,
      padding: const EdgeInsets.all(AppSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr(AppStrings.thisWeek),
                  style: AppText.cardTitle.copyWith(color: t.onPrimary),
                ),
              ),
              if (range != null)
                Text(range, style: AppText.caption.copyWith(color: soft)),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          Row(
            children: [
              stat(
                context.tr(AppStrings.newPatients),
                summary.patientsAdded ?? 0,
              ),
              stat(
                context.tr(AppStrings.outcomes),
                summary.outcomesSubmitted ?? 0,
              ),
              stat(context.tr(AppStrings.points), summary.pointsEarned ?? 0),
            ],
          ),
        ],
      ),
    );
  }
}
