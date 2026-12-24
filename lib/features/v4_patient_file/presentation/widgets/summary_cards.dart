import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../domain/patient_summary.dart';
import 'overview_cards.dart';

/// Label of a `/summary` kidney-function key.
String calculatedLabel(BuildContext context, String key) => switch (key) {
  'egfr_ckd_epi_current' => context.tr('eGFR CKD-EPI, current'),
  'egfr_ckd_epi_basal' => context.tr('eGFR CKD-EPI, basal'),
  'egfr_ckd_epi_discharge' => context.tr('eGFR CKD-EPI, at discharge'),
  'egfr_sobh_current' => context.tr('eGFR Sobh, current'),
  'egfr_sobh_basal' => context.tr('eGFR Sobh, basal'),
  'egfr_sobh_discharge' => context.tr('eGFR Sobh, at discharge'),
  'crcl' => context.tr('CrCl'),
  'bmi' => context.tr('BMI'),
  'map' => context.tr('MAP'),
  'aki_stage' => context.tr('AKI stage'),
  'albuminuria' => context.tr('Albuminuria'),
  'ckd_g_stage' => context.tr('CKD stage (G)'),
  'kfre' => context.tr('Kidney failure risk, 5 years (KFRE)'),
  // Children (P6-L2); bp_percentile is a text such as "Stage 1
  // hypertension".
  'egfr_pediatric' => context.tr('eGFR, child (CKiD)'),
  'height_for_age_z' => context.tr('Height-for-age Z'),
  'bmi_for_age_z' => context.tr('BMI-for-age Z'),
  'bp_percentile' => context.tr('Blood pressure for age'),
  'htkv' => context.tr('Height-adjusted kidney volume'),
  _ => key.replaceAll('_', ' '),
};

String _day(BuildContext context, DateTime d) => context.nlDates().format(d.toLocal());

/// One value row: label start, value end (LTR numbers), date or what it
/// still needs below.
class CalculatedRow extends StatelessWidget {
  const CalculatedRow({super.key, required this.value});

  final CalculatedValue value;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final v = value;
    final String? below;
    if (!v.hasValue) {
      below = v.missing.isEmpty
          ? null
          : context
                .tr('Needs {input}')
                .replaceAll('{input}', v.missing.join(', '));
    } else {
      below = [?v.detail, if (v.date != null) _day(context, v.date!)].join(' · ');
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 40),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    calculatedLabel(context, v.key),
                    style: type.small.copyWith(color: c.text),
                  ),
                  if (below != null && below.isNotEmpty)
                    Text(
                      below,
                      style: type.small.copyWith(fontSize: 12, color: c.muted),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (v.hasValue)
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: v.valueText,
                      style: type.label.copyWith(
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                    if (v.unit != null)
                      TextSpan(
                        text: ' ${v.unit}',
                        style: type.small.copyWith(
                          fontSize: 12,
                          color: c.muted,
                        ),
                      ),
                  ],
                ),
                textDirection: TextDirection.ltr,
              )
            else
              Text(
                context.tr('Not calculable'),
                style: type.small.copyWith(color: c.muted),
              ),
          ],
        ),
      ),
    );
  }
}

/// Kidney function (spec 2.5): CKD-EPI and Sobh, CrCl, BMI, MAP, AKI
/// stage, albuminuria. The values that can't be worked out yet share one
/// line, which opens to say what each of them needs.
class KidneyFunctionCard extends StatefulWidget {
  const KidneyFunctionCard({
    super.key,
    required this.summary,
    this.onCalculators,
  });

  final PatientSummary summary;

  /// Opens the calculators (4.12); null hides the link.
  final VoidCallback? onCalculators;

  @override
  State<KidneyFunctionCard> createState() => _KidneyFunctionCardState();
}

class _KidneyFunctionCardState extends State<KidneyFunctionCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final values = widget.summary.kidneyFunction;
    final known = values.where((v) => v.hasValue);
    final waiting = values.where((v) => !v.hasValue).toList();
    // One value alone says more than a line that hides it.
    final folds = waiting.length > 1;
    return OverviewCard(
      key: const ValueKey('overview-kidney-function'),
      title: context.tr('Kidney function'),
      actionLabel: context.tr('Calculators'),
      onAction: widget.onCalculators,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final v in known)
            CalculatedRow(key: ValueKey('kidney-${v.key}'), value: v),
          if (folds)
            _WaitingLine(
              count: waiting.length,
              open: _open,
              onTap: () => setState(() => _open = !_open),
            ),
          if (_open || !folds)
            for (final v in waiting)
              CalculatedRow(key: ValueKey('kidney-${v.key}'), value: v),
        ],
      ),
    );
  }
}

/// "Not calculable yet · 5", with an arrow that opens the values under it.
class _WaitingLine extends StatelessWidget {
  const _WaitingLine({
    required this.count,
    required this.open,
    required this.onTap,
  });

  final int count;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Semantics(
      button: true,
      expanded: open,
      child: InkWell(
        key: const ValueKey('kidney-waiting'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: NewLookMetrics.minTap),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${context.tr('Not calculable yet')} · $count',
                  style: context.nlType.small.copyWith(color: c.muted),
                ),
              ),
              Icon(
                open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                size: 20,
                color: c.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Trends of the 4 main labs: latest value, unit, arrow, red when out of
/// range (spec 2.5).
class TrendsCard extends StatelessWidget {
  const TrendsCard({super.key, required this.trends, this.onAllLabs});

  final List<LabTrend> trends;

  /// Opens Labs & trends; null hides "All labs".
  final VoidCallback? onAllLabs;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return OverviewCard(
      key: const ValueKey('overview-trends'),
      title: context.tr('Trends'),
      actionLabel: context.tr('All labs'),
      onAction: onAllLabs,
      child: Column(
        children: [
          for (final t in trends)
            if (t.latest != null)
              Padding(
                key: ValueKey('trend-${t.questionId ?? t.label}'),
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          NLOwnText(
                            t.label,
                            style: type.small.copyWith(color: c.text),
                          ),
                          Text(
                            _day(context, t.latest!.date),
                            style: type.small.copyWith(
                              fontSize: 12,
                              color: c.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (t.direction != 0)
                      Semantics(
                        label: t.direction > 0
                            ? context.tr('Going up')
                            : context.tr('Going down'),
                        child: Icon(
                          t.direction > 0
                              ? Icons.arrow_upward_rounded
                              : Icons.arrow_downward_rounded,
                          size: 16,
                          color: t.latestOutOfRange ? c.danger : c.muted,
                        ),
                      ),
                    const SizedBox(width: 4),
                    Text(
                      [
                        CalculatedValue(
                          key: '',
                          value: t.latest!.value,
                        ).valueText,
                        ?t.unit,
                      ].join(' '),
                      textDirection: TextDirection.ltr,
                      style: type.label.copyWith(
                        fontWeight: FontWeight.w700,
                        color: t.latestOutOfRange ? c.danger : c.text,
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

/// Discussion preview: latest comment, author, time and count.
class DiscussionCard extends StatelessWidget {
  const DiscussionCard({super.key, required this.discussion, this.onOpen});

  final DiscussionPreview discussion;

  /// Opens the discussion; null shows the card without its link.
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final d = discussion;
    return OverviewCard(
      key: const ValueKey('overview-discussion'),
      title: context.tr('Discussion ({n})').replaceAll('{n}', '${d.count}'),
      actionLabel: context.tr(d.count == 0 ? 'Add comment' : 'Open'),
      onAction: onOpen,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (d.count == 0)
              Text(
                context.tr('No comments yet. Start the discussion.'),
                style: type.small.copyWith(color: c.muted),
              ),
            if (d.text != null)
              NLOwnText(
                d.text!,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: type.small.copyWith(color: c.text),
              ),
            if (d.author != null || d.createdAt != null) ...[
              const SizedBox(height: 4),
              Text(
                [
                  ?d.author,
                  if (d.createdAt != null)
                    context.nlDates(
                      'd MMM, HH:mm',
                    ).format(d.createdAt!.toLocal()),
                ].join(' · '),
                style: type.small.copyWith(fontSize: 12, color: c.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Reports & files (spec 2.6): Add-data files and uploads, newest first;
/// tap opens the file.
class FilesCard extends StatelessWidget {
  const FilesCard({super.key, required this.files, required this.onOpen});

  final List<PatientFileItem> files;
  final ValueChanged<PatientFileItem> onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final sorted = [...files]
      ..sort(
        (a, b) =>
            (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)),
      );
    return OverviewCard(
      key: const ValueKey('data-files'),
      title: context.tr('Reports & files'),
      child: Column(
        children: [
          for (final f in sorted)
            InkWell(
              key: ValueKey('file-${f.id}'),
              onTap: () => onOpen(f),
              borderRadius: BorderRadius.circular(NewLookMetrics.radius),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Icon(
                        f.isPdf
                            ? Icons.picture_as_pdf_outlined
                            : f.isImage
                            ? Icons.image_outlined
                            : Icons.insert_drive_file_outlined,
                        color: c.accent,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            NLOwnText(
                              f.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: type.small.copyWith(color: c.text),
                            ),
                            Text(
                              [
                                switch (f.kind) {
                                  PatientFileKind.report => context.tr(
                                    'Report',
                                  ),
                                  PatientFileKind.upload => context.tr(
                                    'Upload',
                                  ),
                                  PatientFileKind.other => context.tr('File'),
                                },
                                if (f.createdAt != null) _day(context, f.createdAt!),
                              ].join(' · '),
                              style: type.small.copyWith(
                                fontSize: 12,
                                color: c.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.open_in_new_rounded, size: 18, color: c.muted),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Review screen: the values worked out for the doctor (read-only, 2.12).
class CalculatedForYouCard extends StatelessWidget {
  const CalculatedForYouCard({super.key, required this.values});

  final List<CalculatedValue> values;

  /// The review card's values from a summary, those with a value only.
  static List<CalculatedValue> from(PatientSummary? summary) => [
    for (final k in PatientSummary.reviewKeys)
      if (summary?.valueOf(k) case final v? when v.hasValue) v,
  ];

  @override
  Widget build(BuildContext context) {
    return OverviewCard(
      key: const ValueKey('review-calculated'),
      title: context.tr('Calculated for you'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final v in values) CalculatedRow(value: v)],
      ),
    );
  }
}

/// After "Create file": offers Add data (AI). Shown only when the AI
/// entry exists; identity is never sent to AI.
class AddDataBanner extends StatelessWidget {
  const AddDataBanner({
    super.key,
    required this.onAddData,
    required this.onDismiss,
  });

  final VoidCallback onAddData;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Container(
      key: const ValueKey('add-data-banner'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.infoFill,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        border: Border.all(color: c.info),
      ),
      child: Row(
        children: [
          Icon(Icons.auto_awesome_rounded, color: c.info),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Fill the rest at once'),
                  style: type.label.copyWith(color: c.text),
                ),
                Text(
                  context.tr(AppStrings.aiCardHint),
                  style: type.small.copyWith(fontSize: 12, color: c.muted),
                ),
              ],
            ),
          ),
          TextButton(
            key: const ValueKey('add-data-banner-open'),
            onPressed: onAddData,
            style: TextButton.styleFrom(foregroundColor: c.accent),
            child: Text(context.tr('Add data')),
          ),
          IconButton(
            key: const ValueKey('add-data-banner-close'),
            tooltip: context.tr('Not now'),
            onPressed: onDismiss,
            icon: Icon(Icons.close_rounded, size: 18, color: c.muted),
          ),
        ],
      ),
    );
  }
}
