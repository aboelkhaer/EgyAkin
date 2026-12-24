import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_completeness/domain/completeness.dart';
import '../data/insights_api.dart';
import 'insights_cubit.dart';

/// Dismiss sheet: reason (and a note for "Other"). Returns null on cancel.
/// [explainReason] says in words that a reason is needed.
Future<(InsightDismissReason, String?)?> showDismissInsightSheet(
  BuildContext context, {
  bool explainReason = false,
}) => showCentersSheet<(InsightDismissReason, String?)>(
  context,
  builder: (_) => _DismissSheet(explainReason: explainReason),
);

/// The rule's reference text and link.
Future<void> showInsightReference(
  BuildContext context,
  ReviewWarning insight, {
  ValueChanged<String>? openUrl,
}) => showCentersSheet<void>(
  context,
  builder: (sheet) {
    final c = sheet.nl;
    final type = sheet.nlType;
    final url = insight.referenceUrl;
    return Padding(
      key: const ValueKey('insight-reference-sheet'),
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            sheet.tr('Reference'),
            style: type.heading2.copyWith(color: c.text),
          ),
          const SizedBox(height: 8),
          if (insight.referenceText != null)
            NLOwnText(
              insight.referenceText!,
              style: type.body.copyWith(color: c.text),
            ),
          if (url != null) ...[
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const ValueKey('insight-reference-link'),
                onPressed: () {
                  if (openUrl != null) return openUrl(url);
                  final uri = Uri.tryParse(url);
                  if (uri != null) {
                    launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
                icon: Icon(
                  Icons.open_in_new_rounded,
                  color: c.accent,
                  size: 18,
                ),
                label: Text(
                  sheet.tr('Open the source'),
                  style: type.body.copyWith(color: c.accent),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  },
);

/// One insight: critical → danger banner, data quality → neutral banner,
/// info → info banner, anything else → warning banner; with Go to field,
/// Reference and Dismiss.
class InsightTile extends StatelessWidget {
  const InsightTile({
    super.key,
    required this.insight,
    this.onGoToField,
    this.onDismiss,
    this.openUrl,
  });

  final ReviewWarning insight;
  final VoidCallback? onGoToField;

  /// Null hides Dismiss (no rule to send, or a viewer).
  final Future<bool> Function(InsightDismissReason reason, String? note)?
  onDismiss;
  final ValueChanged<String>? openUrl;

  Future<void> _dismiss(BuildContext context) async {
    final picked = await showDismissInsightSheet(
      context,
      explainReason: insight.isCritical || insight.severity == 'warning',
    );
    if (picked == null || !context.mounted) return;
    final ok = await onDismiss!(picked.$1, picked.$2);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr("Couldn't save. Try again."))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final actions = <Widget>[
      if (onGoToField != null)
        _Action(
          key: ValueKey('insight-go-${insight.rule}'),
          label: context.tr('Go to field'),
          onTap: onGoToField!,
        ),
      if (insight.hasReference)
        _Action(
          key: ValueKey('insight-reference-${insight.rule}'),
          label: context.tr('Reference'),
          onTap: () => showInsightReference(context, insight, openUrl: openUrl),
        ),
      if (onDismiss != null && insight.rule != null)
        _Action(
          key: ValueKey('insight-dismiss-${insight.rule}'),
          label: context.tr('Dismiss'),
          muted: true,
          onTap: () => _dismiss(context),
        ),
    ];
    return Column(
      key: ValueKey('insight-${insight.rule ?? insight.message}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (insight.isCritical) ...[
          _LevelLabel(
            key: ValueKey('insight-critical-${insight.rule}'),
            text: context.tr('Critical'),
            color: context.nl.danger,
          ),
          NLNotice(
            text: insight.message,
            kind: NLNoticeKind.danger,
            icon: Icons.error_outline_rounded,
          ),
        ] else if (insight.isDataQuality) ...[
          _LevelLabel(
            key: ValueKey('insight-data-quality-${insight.rule}'),
            text: context.tr('Data quality'),
            color: context.nl.muted,
          ),
          _NeutralNotice(text: insight.message),
        ] else
          NLNotice(
            text: insight.message,
            kind: insight.isInfo ? NLNoticeKind.info : NLNoticeKind.warning,
            icon: Icons.lightbulb_outline_rounded,
          ),
        if (actions.isNotEmpty)
          Wrap(spacing: 4, children: actions)
        else
          const SizedBox(height: 4),
      ],
    );
  }
}

/// The level in words above the banner, so it never rests on color alone.
class _LevelLabel extends StatelessWidget {
  const _LevelLabel({super.key, required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      text,
      style: context.nlType.small.copyWith(
        color: color,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

/// "N medicines are typed by hand…": the server's sentence, else our own.
class UnlinkedMedicinesLine extends StatelessWidget {
  const UnlinkedMedicinesLine({super.key, required this.notice});

  final UnlinkedMedicinesNotice notice;

  @override
  Widget build(BuildContext context) => _NeutralNotice(
    icon: Icons.medication_outlined,
    text:
        notice.message ??
        (notice.count == 1
            ? context.tr(
                'One medicine is typed by hand and not linked to the medicines list, so the medicine rules cannot read it.',
              )
            : context
                  .tr(
                    'Medicines typed by hand and not linked to the medicines list: {count}. The medicine rules cannot read them.',
                  )
                  .replaceAll('{count}', '${notice.count}')),
  );
}

/// [NLNotice]'s shape without a severity color.
class _NeutralNotice extends StatelessWidget {
  const _NeutralNotice({
    required this.text,
    this.icon = Icons.fact_check_outlined,
  });

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: c.segmentTrack,
          borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: c.muted),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: context.nlType.small.copyWith(
                  fontWeight: FontWeight.w600,
                  color: c.text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    super.key,
    required this.label,
    required this.onTap,
    this.muted = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        minimumSize: const Size(44, 36),
      ),
      child: Text(
        label,
        style: context.nlType.small.copyWith(
          color: muted ? c.muted : c.accent,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Insights at the top of a section (spec 4.11). Needs an [InsightsCubit]
/// above it; shows nothing until (or unless) the episode's list loads.
class InsightsStrip extends StatefulWidget {
  const InsightsStrip({
    super.key,
    required this.episodeId,
    required this.sectionId,
    this.onGoToField,
    this.canDismiss = true,
    this.isHere,
  });

  /// Whether an insight belongs to this section, by where its questions
  /// are; null goes by the section the server named.
  final bool Function(ReviewWarning insight)? isHere;
  final String episodeId;
  final String sectionId;
  final ValueChanged<String>? onGoToField;
  final bool canDismiss;

  @override
  State<InsightsStrip> createState() => _InsightsStripState();
}

class _InsightsStripState extends State<InsightsStrip> {
  bool _open = true;

  @override
  void initState() {
    super.initState();
    context.read<InsightsCubit>().load(widget.episodeId);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return BlocBuilder<InsightsCubit, InsightsState>(
      builder: (context, s) {
        final cubit = context.read<InsightsCubit>();
        final isHere = widget.isHere;
        final items = ReviewWarning.criticalFirst(
          isHere == null
              ? s.forSection(widget.episodeId, widget.sectionId)
              : [...?s.byEpisode[widget.episodeId]?.where(isHere)],
        );
        if (items.isEmpty) return const SizedBox.shrink();
        if (_open) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            for (final i in items) {
              cubit.shown(widget.episodeId, i);
            }
          });
        }
        return Padding(
          key: ValueKey('insights-strip-${widget.sectionId}'),
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                key: const ValueKey('insights-toggle'),
                onTap: () => setState(() => _open = !_open),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 18,
                        color: items.first.isCritical ? c.danger : c.warning,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          context
                              .tr('Insights · {count}')
                              .replaceAll('{count}', '${items.length}'),
                          style: type.label.copyWith(color: c.text),
                        ),
                      ),
                      Icon(
                        _open
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        color: c.muted,
                      ),
                    ],
                  ),
                ),
              ),
              if (_open) ...[
                for (final i in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: InsightTile(
                      insight: i,
                      onGoToField:
                          widget.onGoToField == null || i.questionIds.isEmpty
                          ? null
                          : () {
                              cubit.wentToField(i);
                              widget.onGoToField!(i.questionIds.first);
                            },
                      onDismiss: widget.canDismiss
                          ? (reason, note) => cubit.dismiss(
                              widget.episodeId,
                              i,
                              reason,
                              note: note,
                            )
                          : null,
                    ),
                  ),
                Text(
                  s.footer ??
                      context.tr('EgyAkin suggests; the doctor decides.'),
                  key: const ValueKey('insights-footer'),
                  style: type.small.copyWith(color: c.muted),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _DismissSheet extends StatefulWidget {
  const _DismissSheet({this.explainReason = false});

  final bool explainReason;

  @override
  State<_DismissSheet> createState() => _DismissSheetState();
}

class _DismissSheetState extends State<_DismissSheet> {
  InsightDismissReason? _reason;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Padding(
      key: const ValueKey('insight-dismiss-sheet'),
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NLFieldLabel(
              context.tr('Why dismiss it?'),
              required: true,
              style: type.heading2.copyWith(color: c.text),
            ),
            if (widget.explainReason) ...[
              const SizedBox(height: 4),
              Text(
                context.tr(
                  "Choose a reason. This alert can't be dismissed without one.",
                ),
                key: const ValueKey('insight-reason-required'),
                style: type.small.copyWith(color: c.muted),
              ),
            ],
            const SizedBox(height: 8),
            RadioGroup<InsightDismissReason>(
              groupValue: _reason,
              onChanged: (v) => setState(() => _reason = v),
              child: Column(
                children: [
                  for (final r in InsightDismissReason.values)
                    RadioListTile<InsightDismissReason>(
                      key: ValueKey('insight-reason-${r.value}'),
                      value: r,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        context.tr(r.label),
                        style: type.body.copyWith(color: c.text),
                      ),
                    ),
                ],
              ),
            ),
            if (_reason == InsightDismissReason.other ||
                _reason == InsightDismissReason.ruleLooksWrong) ...[
              NLTextField(
                key: const ValueKey('insight-note'),
                label: context.tr('Note (optional)'),
                controller: _note,
              ),
              const SizedBox(height: 12),
            ],
            NLPrimaryButton(
              key: const ValueKey('insight-dismiss-send'),
              label: context.tr('Dismiss'),
              arrow: false,
              missing: [if (_reason == null) context.tr('Reason')],
              onPressed: _reason == null
                  ? null
                  : () => Navigator.of(context).pop((_reason!, _note.text)),
            ),
          ],
        ),
      ),
    );
  }
}
