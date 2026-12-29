import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart'
    show HomeSurface;

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_completeness/domain/completeness.dart';
import '../../v4_form/presentation/widgets/section_form_look.dart'
    show SectionFormLook;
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

/// One look per severity, the same on the overview, the review and above a
/// section: red for critical, orange for what to look at, blue for a note,
/// grey for a finding about the entered data.
typedef AlertLook = ({Color color, Color fill, IconData icon});

AlertLook alertLook(BuildContext context, ReviewWarning alert) {
  final c = context.nl;
  if (alert.isCritical) {
    return (
      color: c.danger,
      fill: c.dangerFill,
      icon: Icons.error_outline_rounded,
    );
  }
  if (alert.isDataQuality) {
    return (
      color: c.muted,
      fill: c.segmentTrack,
      icon: Icons.fact_check_outlined,
    );
  }
  if (alert.isInfo) {
    return (color: c.info, fill: c.infoFill, icon: Icons.info_outline_rounded);
  }
  return (
    color: c.warning,
    fill: c.warningFill,
    icon: Icons.warning_amber_rounded,
  );
}

/// One insight: a short title with the patient's own value, and the whole
/// text, Go to field, Reference and Dismiss once it is open. A critical one
/// is open from the start.
class InsightTile extends StatefulWidget {
  const InsightTile({
    super.key,
    required this.insight,
    this.onGoToField,
    this.onDismiss,
    this.openUrl,
    this.open,
  });

  final ReviewWarning insight;
  final VoidCallback? onGoToField;

  /// Null hides Dismiss (no rule to send, or a viewer).
  final Future<bool> Function(InsightDismissReason reason, String? note)?
  onDismiss;
  final ValueChanged<String>? openUrl;

  /// Whether it starts open; null goes by the severity.
  final bool? open;

  @override
  State<InsightTile> createState() => _InsightTileState();
}

class _InsightTileState extends State<InsightTile> {
  late bool _open = widget.open ?? widget.insight.isCritical;

  Future<void> _dismiss(BuildContext context) async {
    final insight = widget.insight;
    final picked = await showDismissInsightSheet(
      context,
      explainReason: insight.isCritical || insight.severity == 'warning',
    );
    if (picked == null || !context.mounted) return;
    final ok = await widget.onDismiss!(picked.$1, picked.$2);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr("Couldn't save. Try again."))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final insight = widget.insight;
    final c = context.nl;
    final type = context.nlType;
    final look = alertLook(context, insight);
    final actions = <Widget>[
      if (widget.onGoToField != null)
        _Action(
          key: ValueKey('insight-go-${insight.rule}'),
          icon: Icons.edit_outlined,
          label: context.tr('Go to field'),
          onTap: widget.onGoToField!,
        ),
      if (insight.hasReference)
        _Action(
          key: ValueKey('insight-reference-${insight.rule}'),
          icon: Icons.menu_book_outlined,
          label: context.tr('Reference'),
          onTap: () => showInsightReference(
            context,
            insight,
            openUrl: widget.openUrl,
          ),
        ),
      if (widget.onDismiss != null && insight.rule != null)
        _Action(
          key: ValueKey('insight-dismiss-${insight.rule}'),
          icon: Icons.close_rounded,
          label: context.tr('Dismiss'),
          muted: true,
          onTap: () => _dismiss(context),
        ),
    ];
    final folds = insight.hasMore || actions.isNotEmpty;
    final open = _open || !folds;
    final body = type.small.copyWith(color: c.text);
    final soft = SectionFormLook.of(context);
    final radius = BorderRadius.circular(soft ? 13 : NewLookMetrics.radius);
    return Material(
      key: ValueKey('insight-${insight.rule ?? insight.message}'),
      color: soft && !insight.isCritical ? SectionFormLook.inset(c) : look.fill,
      borderRadius: radius,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: folds,
            expanded: folds ? open : null,
            liveRegion: insight.isCritical,
            child: InkWell(
              key: ValueKey('insight-toggle-${insight.rule}'),
              borderRadius: radius,
              onTap: folds ? () => setState(() => _open = !_open) : null,
              child: Padding(
                padding: soft
                    ? const EdgeInsetsDirectional.fromSTEB(8, 8, 8, 8)
                    : const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    if (soft)
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: look.color.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(look.icon, size: 18, color: look.color),
                      )
                    else
                      Icon(look.icon, size: 18, color: look.color),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // In words, so it never rests on color alone.
                          if (insight.isCritical)
                            _LevelLabel(
                              key: ValueKey('insight-critical-${insight.rule}'),
                              text: context.tr('Critical'),
                              color: look.color,
                            )
                          else if (insight.isDataQuality)
                            _LevelLabel(
                              key: ValueKey(
                                'insight-data-quality-${insight.rule}',
                              ),
                              text: context.tr('Data quality'),
                              color: look.color,
                            ),
                          Text(
                            insight.headline,
                            style: type.small.copyWith(
                              fontSize: soft ? 13.5 : null,
                              height: soft ? 1.35 : null,
                              fontWeight: soft && !insight.isCritical
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                              color: c.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (folds)
                      Icon(
                        open
                            ? Icons.expand_less_rounded
                            : Icons.expand_more_rounded,
                        size: soft ? 20 : null,
                        color: c.muted,
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (open && folds)
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(soft ? 50 : 42, 0, 14, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final line in insight.notes) ...[
                    Text(
                      line,
                      style: body.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                  ],
                  if (insight.title != null &&
                      insight.title != insight.message) ...[
                    Text(insight.message, style: body),
                    const SizedBox(height: 6),
                  ],
                  for (final line in insight.also) ...[
                    Text(line, style: body),
                    const SizedBox(height: 6),
                  ],
                ],
              ),
            ),
          if (open && actions.isNotEmpty)
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(soft ? 42 : 34, 0, 14, 6),
              child: Wrap(spacing: 4, children: actions),
            ),
        ],
      ),
    );
  }
}

/// The level in words above the title.
class _LevelLabel extends StatelessWidget {
  const _LevelLabel({super.key, required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: context.nlType.small.copyWith(
      fontSize: 12,
      color: color,
      fontWeight: FontWeight.w700,
    ),
  );
}

/// "Dismissed (2)": what a doctor hid, why, and Undo. Folded until asked.
class DismissedAlertsList extends StatefulWidget {
  const DismissedAlertsList({
    super.key,
    required this.alerts,
    required this.onRestore,
  });

  final List<ReviewWarning> alerts;

  /// Brings one back; null for a viewer who may not edit.
  final Future<bool> Function(ReviewWarning alert)? onRestore;

  @override
  State<DismissedAlertsList> createState() => _DismissedAlertsListState();
}

class _DismissedAlertsListState extends State<DismissedAlertsList> {
  bool _open = false;
  String? _busy;

  Future<void> _restore(ReviewWarning alert) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final failed = context.tr("Couldn't save. Try again.");
    setState(() => _busy = alert.rule);
    final ok = await widget.onRestore!(alert);
    if (mounted) setState(() => _busy = null);
    if (!ok) messenger?.showSnackBar(SnackBar(content: Text(failed)));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    if (widget.alerts.isEmpty) return const SizedBox.shrink();
    String why(ReviewWarning alert) {
      final d = alert.dismissal;
      return [
        context.tr(InsightDismissReason.labelOf(d?.reason)),
        ?d?.note,
        ?d?.by,
        if (d?.at case final at?) context.nlDates().format(at),
      ].join(' · ');
    }

    return Column(
      key: const ValueKey('dismissed-alerts'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const ValueKey('dismissed-alerts-toggle'),
            onPressed: () => setState(() => _open = !_open),
            style: TextButton.styleFrom(
              foregroundColor: c.muted,
              padding: EdgeInsets.zero,
              minimumSize: const Size(44, 36),
            ),
            icon: Icon(
              _open ? Icons.expand_less_rounded : Icons.visibility_off_outlined,
              size: 18,
              color: c.muted,
            ),
            label: Text(
              context
                  .tr('Dismissed ({n})')
                  .replaceAll('{n}', '${widget.alerts.length}'),
              style: type.small.copyWith(
                color: c.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        if (_open)
          for (final alert in widget.alerts)
            Padding(
              key: ValueKey('dismissed-alert-${alert.rule}'),
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          alert.headline,
                          style: type.small.copyWith(color: c.text),
                        ),
                        NLOwnText(
                          why(alert),
                          style: type.small.copyWith(
                            fontSize: 12,
                            color: c.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.onRestore != null && alert.rule != null)
                    TextButton.icon(
                      key: ValueKey('dismissed-undo-${alert.rule}'),
                      onPressed: _busy == null ? () => _restore(alert) : null,
                      style: TextButton.styleFrom(
                        foregroundColor: c.accent,
                        minimumSize: const Size(44, 36),
                      ),
                      icon: const Icon(Icons.undo_rounded, size: 18),
                      label: Text(
                        context.tr('Undo'),
                        style: type.small.copyWith(
                          color: c.accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
      ],
    );
  }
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
              child: NLOwnText(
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
    required this.icon,
    required this.label,
    required this.onTap,
    this.muted = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final color = muted ? c.muted : c.accent;
    return TextButton.icon(
      onPressed: onTap,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        minimumSize: const Size(44, 36),
      ),
      icon: Icon(icon, size: 16, color: color),
      label: Text(
        label,
        style: context.nlType.small.copyWith(
          color: color,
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
        final soft = SectionFormLook.of(context);
        final tone = items.first.isCritical ? c.danger : c.warning;
        Widget framed(Widget child) => soft
            ? HomeSurface(
                radius: 18,
                padding: const EdgeInsets.all(12),
                child: child,
              )
            : child;
        return Padding(
          key: ValueKey('insights-strip-${widget.sectionId}'),
          padding: const EdgeInsets.only(bottom: 12),
          child: framed(
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                  key: const ValueKey('insights-toggle'),
                  onTap: () => setState(() => _open = !_open),
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: soft ? 0 : 6,
                      bottom: soft ? (_open ? 10 : 0) : 6,
                    ),
                    child: Row(
                      children: [
                        if (soft)
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: tone.withValues(alpha: .12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.lightbulb_outline_rounded,
                              size: 18,
                              color: tone,
                            ),
                          )
                        else
                          Icon(
                            Icons.lightbulb_outline_rounded,
                            size: 18,
                            color: tone,
                          ),
                        SizedBox(width: soft ? 10 : 6),
                        Expanded(
                          child: Text(
                            context
                                .tr('Insights · {count}')
                                .replaceAll('{count}', '${items.length}'),
                            style: type.label.copyWith(
                              color: c.text,
                              fontWeight: soft ? FontWeight.w700 : null,
                            ),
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
                  NLOwnText(
                    s.footer ??
                        context.tr('EgyAkin suggests; the doctor decides.'),
                    key: const ValueKey('insights-footer'),
                    style: type.small.copyWith(
                      fontSize: soft ? 12 : null,
                      color: c.muted,
                    ),
                  ),
                ],
              ],
            ),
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
            for (final r in InsightDismissReason.values)
              NLOptionRow(
                key: ValueKey('insight-reason-${r.value}'),
                selected: _reason == r,
                onTap: () => setState(() => _reason = r),
                child: Text(
                  context.tr(r.label),
                  style: type.body.copyWith(color: c.text),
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
              icon: Icons.visibility_off_outlined,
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
