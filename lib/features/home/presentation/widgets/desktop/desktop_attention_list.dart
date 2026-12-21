import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_actions.dart';

enum _AttentionFilter { all, drafts, outcomes, followUp, consults }

/// "Needs your attention": drafts to resume, outcomes to add and
/// consultations to answer, with All / Drafts / Outcomes / Consults filters.
class DesktopAttentionList extends StatefulWidget {
  const DesktopAttentionList({
    super.key,
    required this.drafts,
    required this.outcomes,
    required this.consultations,
    required this.actions,
    this.followUpDue = const [],
    this.maxRows = 6,
  });

  final List<PatientHomeDataModel> drafts;
  final List<PatientHomeDataModel> outcomes;
  final List<GetCurrentDoctorConsultationModelResponse> consultations;
  final DesktopHomeActions actions;

  /// v4 only: cases whose 3-month follow-up is due (empty on v3, so the
  /// list and its filters look as before).
  final List<PatientHomeDataModel> followUpDue;
  final int maxRows;

  @override
  State<DesktopAttentionList> createState() => _DesktopAttentionListState();
}

class _DesktopAttentionListState extends State<DesktopAttentionList> {
  _AttentionFilter _filter = _AttentionFilter.all;

  List<Widget> _rows(BuildContext context) {
    final rows = <Widget>[];
    final show = _filter;
    if (show == _AttentionFilter.all || show == _AttentionFilter.drafts) {
      rows.addAll(widget.drafts.map((p) => _draftRow(context, p)));
    }
    if (show == _AttentionFilter.all || show == _AttentionFilter.outcomes) {
      rows.addAll(widget.outcomes.map((p) => _outcomeRow(context, p)));
    }
    if (show == _AttentionFilter.all || show == _AttentionFilter.followUp) {
      rows.addAll(widget.followUpDue.map((p) => _followUpRow(context, p)));
    }
    if (show == _AttentionFilter.all || show == _AttentionFilter.consults) {
      rows.addAll(widget.consultations.map((c) => _consultRow(context, c)));
    }
    return rows;
  }

  Widget _draftRow(BuildContext context, PatientHomeDataModel patient) {
    final done = patient.sectionsCompleted;
    final total = patient.sectionsTotal;
    final next = patient.nextSection?.name?.trim() ?? '';
    final subtitle = [
      context.tr(AppStrings.draftLabel),
      // v4 says it in one number; sections count something else there.
      if (patient.completenessPercent case final percent?)
        context.tr('{n}% complete').replaceAll('{n}', '${percent.round()}')
      else if (done != null && total != null && total > 0)
        '$done ${context.tr(AppStrings.ofSections)} $total '
            '${context.tr(AppStrings.sectionsLabel)}',
      // Nothing required is missing on v4: no next step to point at.
      if (next.isNotEmpty && patient.missingCount != 0)
        '${context.tr(AppStrings.nextPrefix)} $next',
      // v4 only: null on v3, so the row reads as before.
      if ((patient.missingCount ?? 0) > 0)
        context.tr('{n} missing').replaceAll('{n}', '${patient.missingCount}'),
      if (patient.minimumComplete == false) context.tr('Below minimum case'),
    ].join(' · ');
    return AppListRow(
      leading: _Icon(icon: Icons.edit_note_rounded, tone: _Tone.primary),
      title: desktopPatientName(patient),
      subtitle: subtitle,
      meta: desktopTimeAgo(
        context,
        patient.sectionsLastUpdatedAt ?? patient.updatedAt,
      ),
      onTap: () => widget.actions.onResumeDraft(patient),
      action: AppButton.tinted(
        label: context.tr(AppStrings.resumeLabel),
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
        size: AppButtonSize.small,
        onPressed: () => widget.actions.onAddOutcome(patient),
      ),
    );
  }

  Widget _followUpRow(BuildContext context, PatientHomeDataModel patient) {
    final date = DateTime.tryParse(patient.followUpDate ?? '');
    return AppListRow(
      key: ValueKey('desktop-follow-up-${patient.id}'),
      leading: const _Icon(icon: Icons.event_repeat_rounded, tone: _Tone.warning),
      title: desktopPatientName(patient),
      subtitle: context.tr('3-month follow-up due'),
      meta: date == null ? null : context.nlDates('d MMM').format(date),
      onTap: () {
        unawaited(
            AppAnalytics.track('home_task_opened', {'type': 'follow_up'}));
        widget.actions.onResumeDraft(patient);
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
        size: AppButtonSize.small,
        onPressed: () => widget.actions.onOpenConsultation(consult),
      ),
    );
  }

  VoidCallback? get _viewAll => switch (_filter) {
    _AttentionFilter.all => null,
    _AttentionFilter.drafts => widget.actions.onViewAllDrafts,
    _AttentionFilter.outcomes => widget.actions.onViewAllOutcomes,
    _AttentionFilter.followUp => null,
    _AttentionFilter.consults => widget.actions.onViewAllConsultations,
  };

  @override
  Widget build(BuildContext context) {
    final rows = _rows(context);
    final visible = rows.take(widget.maxRows).toList();
    final total =
        widget.drafts.length +
        widget.outcomes.length +
        widget.followUpDue.length +
        widget.consultations.length;

    Widget pill(_AttentionFilter filter, String label, int count) =>
        AppFilterPill(
          label: count > 0 ? '$label  $count' : label,
          selected: _filter == filter,
          onTap: () => setState(() => _filter = filter),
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
          pill(
            _AttentionFilter.drafts,
            context.tr(AppStrings.draftsLabel),
            widget.drafts.length,
          ),
          pill(
            _AttentionFilter.outcomes,
            context.tr(AppStrings.outcomes),
            widget.outcomes.length,
          ),
          if (widget.followUpDue.isNotEmpty)
            pill(
              _AttentionFilter.followUp,
              context.tr('3-month follow-up'),
              widget.followUpDue.length,
            ),
          pill(
            _AttentionFilter.consults,
            context.tr(AppStrings.consults),
            widget.consultations.length,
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
      leading: row.leading,
      meta: row.meta,
      action: row.action,
      onTap: row.onTap,
      showDivider: false,
    );
  }
}

enum _Tone { primary, warning, info }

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
