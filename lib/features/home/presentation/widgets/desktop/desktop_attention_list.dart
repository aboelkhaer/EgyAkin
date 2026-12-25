import 'dart:math' as math;

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/shared/functions/follow_up_words.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_case_words.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_actions.dart';

enum _AttentionFilter { all, critical, consults, followUp, outcomes, drafts }

/// "Needs your attention", what can't wait first: critical alerts,
/// consultations to answer, follow-ups (the longest overdue first), outcomes
/// to add and drafts to resume, with a filter and the true number of each.
class DesktopAttentionList extends StatefulWidget {
  const DesktopAttentionList({
    super.key,
    required this.drafts,
    required this.outcomes,
    required this.consultations,
    required this.actions,
    this.followUpDue = const [],
    this.criticalCases = const [],
    this.draftCount = 0,
    this.outcomeCount = 0,
    this.followUpCount = 0,
    this.consultationCount = 0,
    this.maxRows = 6,
  });

  final List<PatientHomeDataModel> drafts;
  final List<PatientHomeDataModel> outcomes;
  final List<GetCurrentDoctorConsultationModelResponse> consultations;
  final DesktopHomeActions actions;

  /// v4 only: cases whose 3-month follow-up is due (empty on v3, so the
  /// list and its filters look as before).
  final List<PatientHomeDataModel> followUpDue;

  /// v4 only: my cases with a critical alert.
  final List<CriticalCaseModel> criticalCases;

  /// How many there are of each on the server; the lists above are short.
  final int draftCount;
  final int outcomeCount;
  final int followUpCount;
  final int consultationCount;

  /// Rows before "Show more".
  final int maxRows;

  @override
  State<DesktopAttentionList> createState() => _DesktopAttentionListState();
}

class _DesktopAttentionListState extends State<DesktopAttentionList> {
  _AttentionFilter _filter = _AttentionFilter.all;

  bool _showsAll = false;

  List<Widget> _rows(BuildContext context) {
    bool shows(_AttentionFilter kind) =>
        _filter == _AttentionFilter.all || _filter == kind;
    return [
      if (shows(_AttentionFilter.critical))
        for (final c in widget.criticalCases) _criticalRow(context, c),
      if (shows(_AttentionFilter.consults))
        for (final c in widget.consultations) _consultRow(context, c),
      if (shows(_AttentionFilter.followUp))
        for (final p in widget.followUpDue) _followUpRow(context, p),
      if (shows(_AttentionFilter.outcomes))
        for (final p in widget.outcomes) _outcomeRow(context, p),
      if (shows(_AttentionFilter.drafts))
        for (final p in widget.drafts) _draftRow(context, p),
    ];
  }

  Widget _criticalRow(BuildContext context, CriticalCaseModel item) =>
      AppListRow(
        key: ValueKey('desktop-critical-${item.patientId}'),
        leading: const _Icon(
          icon: Icons.warning_amber_rounded,
          tone: _Tone.danger,
        ),
        title: criticalCaseName(context, item),
        subtitle: criticalCaseWords(context, item),
        subtitleColor: context.tokens.danger,
        onTap: () {
          unawaited(
            AppAnalytics.track('home_task_opened', {'type': 'critical'}),
          );
          widget.actions.onOpenCase('${item.patientId}');
        },
      );

  Widget _draftRow(BuildContext context, PatientHomeDataModel patient) {
    return AppListRow(
      leading: _Icon(icon: Icons.edit_note_rounded, tone: _Tone.primary),
      title: desktopPatientName(patient),
      subtitle: [
        context.tr(AppStrings.draftLabel),
        draftProgressWords(context, patient),
      ].where((words) => words.isNotEmpty).join(' · '),
      meta: desktopTimeAgo(
        context,
        patient.sectionsLastUpdatedAt ?? patient.updatedAt,
      ),
      onTap: () => widget.actions.onResumeDraft(patient),
      action: AppButton.tinted(
        label: context.tr(AppStrings.resumeLabel),
        icon: Icons.play_arrow_rounded,
        size: AppButtonSize.small,
        onPressed: () => widget.actions.onResumeDraft(patient),
      ),
    );
  }

  Widget _outcomeRow(BuildContext context, PatientHomeDataModel patient) {
    final hospital = patient.hospital?.trim() ?? '';
    return AppListRow(
      leading: _Icon(icon: Icons.assignment_late_outlined, tone: _Tone.warning),
      title: desktopPatientName(patient),
      subtitle: [
        context.tr(AppStrings.pendingOutcomesLabel),
        if (hospital.isNotEmpty) hospital,
      ].join(' · '),
      meta: desktopTimeAgo(context, patient.updatedAt),
      onTap: () => widget.actions.onAddOutcome(patient),
      action: AppButton.tinted(
        label: context.tr(AppStrings.addOutcomeLabel),
        icon: Icons.add_rounded,
        size: AppButtonSize.small,
        onPressed: () => widget.actions.onAddOutcome(patient),
      ),
    );
  }

  Widget _followUpRow(BuildContext context, PatientHomeDataModel patient) {
    final t = context.tokens;
    final due = followUpWords(
      context,
      DateTime.tryParse(patient.followUpDate ?? ''),
    );
    return AppListRow(
      key: ValueKey('desktop-follow-up-${patient.id}'),
      leading: const _Icon(icon: Icons.event_repeat_rounded, tone: _Tone.warning),
      title: desktopPatientName(patient),
      subtitle: [
        context.tr('3-month follow-up'),
        ?due?.text,
      ].join(' · '),
      subtitleColor: switch (due?.when) {
        FollowUpWhen.overdue => t.danger,
        FollowUpWhen.today => t.warningText,
        _ => null,
      },
      onTap: () {
        unawaited(
            AppAnalytics.track('home_task_opened', {'type': 'follow_up'}));
        widget.actions.onOpenCase('${patient.id}');
      },
    );
  }

  Widget _consultRow(
    BuildContext context,
    GetCurrentDoctorConsultationModelResponse consult,
  ) {
    final from = doctorName(
      firstName: consult.doctorFirstName,
      lastName: consult.doctorLastName,
      role: consult.isSyndicateCard?.toString() ?? '',
    );
    final patient = consult.patientName?.trim() ?? '';
    final message = consult.consultMessage?.trim() ?? '';
    return AppListRow(
      leading: _Icon(icon: Icons.forum_outlined, tone: _Tone.info),
      title: from,
      subtitle: [
        if (patient.isNotEmpty) '${context.tr(AppStrings.patient)}: $patient',
        if (message.isNotEmpty) message,
      ].join(' · '),
      meta: desktopTimeAgo(context, consult.createdAt),
      onTap: () => widget.actions.onOpenConsultation(consult),
      action: AppButton.tinted(
        label: context.tr(AppStrings.reply),
        icon: Icons.reply_rounded,
        size: AppButtonSize.small,
        onPressed: () => widget.actions.onOpenConsultation(consult),
      ),
    );
  }

  VoidCallback? get _viewAll => switch (_filter) {
    _AttentionFilter.all || _AttentionFilter.critical => null,
    _AttentionFilter.consults => widget.actions.onViewAllConsultations,
    _AttentionFilter.followUp => widget.actions.onViewAllFollowUps,
    _AttentionFilter.outcomes => widget.actions.onViewAllOutcomes,
    _AttentionFilter.drafts => widget.actions.onViewAllDrafts,
  };

  @override
  Widget build(BuildContext context) {
    final rows = _rows(context);
    final visible = _showsAll ? rows : rows.take(widget.maxRows).toList();
    final hidden = rows.length > visible.length;
    // An older server sends no count, or fewer than it lists.
    final critical = widget.criticalCases.length;
    final consults = math.max(
      widget.consultationCount,
      widget.consultations.length,
    );
    final followUps = math.max(
      widget.followUpCount,
      widget.followUpDue.length,
    );
    final outcomes = math.max(widget.outcomeCount, widget.outcomes.length);
    final drafts = math.max(widget.draftCount, widget.drafts.length);
    // What the server only counted: each kind opens its own whole list.
    final more = [
      if (_filter == _AttentionFilter.all && !hidden) ...[
        if (consults > widget.consultations.length)
          (
            '${context.tr(AppStrings.consults)}  $consults',
            widget.actions.onViewAllConsultations,
          ),
        if (followUps > widget.followUpDue.length)
          (
            '${context.tr('3-month follow-up')}  $followUps',
            widget.actions.onViewAllFollowUps,
          ),
        if (outcomes > widget.outcomes.length)
          (
            '${context.tr(AppStrings.outcomes)}  $outcomes',
            widget.actions.onViewAllOutcomes,
          ),
        if (drafts > widget.drafts.length)
          (
            '${context.tr(AppStrings.draftsLabel)}  $drafts',
            widget.actions.onViewAllDrafts,
          ),
      ],
    ];
    final total = critical + consults + followUps + outcomes + drafts;

    Widget pill(_AttentionFilter filter, String label, int count) =>
        AppFilterPill(
          label: count > 0 ? '$label  $count' : label,
          selected: _filter == filter,
          onTap: () => setState(() {
            _filter = filter;
            _showsAll = false;
          }),
        );

    return AppSectionCard(
      title: context.tr(AppStrings.needsYourAttention),
      actionLabel: _viewAll == null ? null : context.tr(AppStrings.viewAll),
      onAction: _viewAll,
      trailing: Wrap(
        spacing: AppSpace.sm,
        runSpacing: AppSpace.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          pill(_AttentionFilter.all, context.tr(AppStrings.all), total),
          if (critical > 0)
            pill(
              _AttentionFilter.critical,
              context.tr('Critical alerts'),
              critical,
            ),
          pill(
            _AttentionFilter.consults,
            context.tr(AppStrings.consults),
            consults,
          ),
          if (followUps > 0)
            pill(
              _AttentionFilter.followUp,
              context.tr('3-month follow-up'),
              followUps,
            ),
          pill(
            _AttentionFilter.outcomes,
            context.tr(AppStrings.outcomes),
            outcomes,
          ),
          pill(
            _AttentionFilter.drafts,
            context.tr(AppStrings.draftsLabel),
            drafts,
          ),
        ],
      ),
      child: visible.isEmpty
          ? Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
              child: AppEmptyState(
                message: context.tr(AppStrings.nothingNeedsYourAttention),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < visible.length; i++)
                  i == visible.length - 1
                      ? _withoutDivider(visible[i])
                      : visible[i],
                if (hidden)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpace.md,
                    ),
                    child: Align(
                      child: AppButton.secondary(
                        key: const ValueKey('attention-more'),
                        label: context.tr('Show more'),
                        icon: Icons.expand_more_rounded,
                        size: AppButtonSize.small,
                        onPressed: () => setState(() => _showsAll = true),
                      ),
                    ),
                  ),
                if (more.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
                    child: Wrap(
                      key: const ValueKey('attention-view-all'),
                      spacing: AppSpace.sm,
                      runSpacing: AppSpace.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '${context.tr(AppStrings.viewAll)}:',
                          style: context.nlType.small.copyWith(
                            color: context.nl.muted,
                          ),
                        ),
                        for (final (label, open) in more)
                          AppButton.secondary(
                            label: label,
                            icon: Icons.list_alt_rounded,
                            size: AppButtonSize.small,
                            onPressed: open,
                          ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpace.xs),
              ],
            ),
    );
  }

  Widget _withoutDivider(Widget row) {
    if (row is! AppListRow) return row;
    return AppListRow(
      key: row.key,
      title: row.title,
      subtitle: row.subtitle,
      subtitleColor: row.subtitleColor,
      leading: row.leading,
      meta: row.meta,
      action: row.action,
      onTap: row.onTap,
      showDivider: false,
    );
  }
}

enum _Tone { primary, warning, info, danger }

class _Icon extends StatelessWidget {
  const _Icon({required this.icon, required this.tone});

  final IconData icon;
  final _Tone tone;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (Color bg, Color fg) = switch (tone) {
      _Tone.primary => (t.primarySoft, t.primaryText),
      _Tone.warning => (t.warningSoft, t.warningText),
      _Tone.info => (t.infoSoft, t.infoText),
      _Tone.danger => (t.dangerSoft, t.danger),
    };
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.control),
      ),
      child: Icon(icon, size: 18, color: fg),
    );
  }
}
