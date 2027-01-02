import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_actions.dart';

String _formatNum(num value) =>
    value % 1 == 0 ? value.toInt().toString() : value.toStringAsFixed(1);

/// Network insights from `research_insights`, shown when the API sends
/// them (admins), as on the phone home.
class DesktopInsightsCard extends StatelessWidget {
  const DesktopInsightsCard({super.key, required this.insights});

  final ResearchInsightsModel insights;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final patients = insights.population?.patientCount ?? 0;
    final hospitals = insights.population?.hospitalCount ?? 0;
    final aki = insights.akiIncidencePct;
    final akiDelta = insights.akiIncidenceDeltaPct;
    final cause = insights.mostCommonCause?.trim() ?? '';
    final causePct = insights.mostCommonCausePct;
    final egfr = insights.avgEgfrAtAdmission;
    final egfrDelta = insights.avgEgfrAtAdmissionDelta;

    String? signed(num? delta, {String suffix = ''}) {
      if (delta == null) return null;
      final sign = delta > 0 ? '▲ +' : (delta < 0 ? '▼ ' : '');
      return '$sign${_formatNum(delta)}$suffix';
    }

    // Higher AKI incidence is worse; higher eGFR is better.
    Color deltaColor(num? delta, {required bool higherIsBetter}) {
      if (delta == null || delta == 0) return t.muted;
      return (delta > 0) == higherIsBetter ? t.successText : t.danger;
    }

    return AppSectionCard(
      title: context.tr(AppStrings.networkInsights),
      subtitle: [
        context.trCount('{n} patients', patients.toInt()),
        if (hospitals > 0)
          '${_formatNum(hospitals)} ${context.tr(AppStrings.hospitals)}',
        context.tr(AppStrings.deIdentified),
      ].join(' · '),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpace.lg,
          // A line without a number says nothing.
          children: [
            if (aki == null && cause.isEmpty && egfr == null)
              Text(
                context.tr('No numbers yet.'),
                style: AppText.secondary.copyWith(color: t.muted),
              ),
            if (aki != null)
              _InsightBar(
                label: context.tr(AppStrings.akiIncidence),
                value: '${_formatNum(aki)}%',
                fraction: aki / 100,
                detail: signed(
                  akiDelta,
                  suffix: context.tr(AppStrings.thisQuarter),
                ),
                detailColor: deltaColor(akiDelta, higherIsBetter: false),
              ),
            if (cause.isNotEmpty)
              _InsightBar(
                label: context.tr(AppStrings.mostCommonCause),
                value: cause,
                fraction: causePct == null ? 0 : causePct / 100,
                detail: causePct == null
                    ? null
                    : '${_formatNum(causePct)}'
                          '${context.tr(AppStrings.percentOfCases)}',
                detailColor: t.muted,
              ),
            if (egfr != null)
              _InsightBar(
                label: context.tr(AppStrings.avgEgfrAtAdmission),
                value: _formatNum(egfr),
                // eGFR runs to about 120 mL/min.
                fraction: egfr / 120,
                barColor: _egfrBarColor(t, egfr),
                detail: egfrDelta == null
                    ? null
                    : '${signed(egfrDelta)} '
                          '${context.tr(AppStrings.vsPriorPeriod)}',
                detailColor: deltaColor(egfrDelta, higherIsBetter: true),
              ),
          ],
        ),
      ),
    );
  }

  static Color _egfrBarColor(AppPalette t, num egfr) =>
      egfr < 30 ? t.danger : (egfr < 60 ? t.warning : t.success);
}

class _InsightBar extends StatelessWidget {
  const _InsightBar({
    required this.label,
    required this.value,
    required this.fraction,
    required this.detailColor,
    this.detail,
    this.barColor,
  });

  final String label;
  final String value;
  final num fraction;
  final String? detail;
  final Color detailColor;
  final Color? barColor;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                label,
                style: AppText.secondary.copyWith(color: t.inkSoft),
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            // At the end of its bar; the label keeps the rest of the line.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 136),
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.table.copyWith(
                  color: t.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          child: LinearProgressIndicator(
            value: fraction.clamp(0, 1).toDouble(),
            minHeight: 6,
            color: barColor ?? t.primary,
            backgroundColor: t.surfaceMuted,
          ),
        ),
        if (detail != null) ...[
          const SizedBox(height: 4),
          Text(detail!, style: AppText.caption.copyWith(color: detailColor)),
        ],
      ],
    );
  }
}

/// Consultations other doctors sent and that wait for a reply.
class DesktopConsultationsCard extends StatelessWidget {
  const DesktopConsultationsCard({
    super.key,
    required this.consultations,
    required this.actions,
    this.maxRows = 3,
  });

  final List<GetCurrentDoctorConsultationModelResponse> consultations;
  final DesktopHomeActions actions;
  final int maxRows;

  @override
  Widget build(BuildContext context) {
    final visible = consultations.take(maxRows).toList();
    return AppSectionCard(
      title: context.tr(AppStrings.consultationsWaiting),
      trailing: AppCountBadge(count: consultations.length),
      actionLabel: context.tr(AppStrings.viewAll),
      onAction: actions.onViewAllConsultations,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < visible.length; i++)
            _row(context, visible[i], last: i == visible.length - 1),
          const SizedBox(height: AppSpace.xs),
        ],
      ),
    );
  }

  Widget _row(
    BuildContext context,
    GetCurrentDoctorConsultationModelResponse consult, {
    required bool last,
  }) {
    final name = doctorName(
      firstName: consult.doctorFirstName,
      lastName: consult.doctorLastName,
      role: consult.isSyndicateCard?.toString() ?? '',
    );
    final patient = consult.patientName?.trim() ?? '';
    return AppListRow(
      leading: AppInitialsAvatar(name: name, image: consult.image),
      title: name,
      subtitle: patient.isEmpty
          ? consult.consultMessage?.trim()
          : '${context.tr(AppStrings.patient)}: $patient',
      meta: desktopTimeAgo(context, consult.createdAt),
      showDivider: !last,
      onTap: () => actions.onOpenConsultation(consult),
    );
  }
}
