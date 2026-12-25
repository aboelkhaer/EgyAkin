import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_medications/presentation/medicine_editor_sheet.dart'
    show OptionPill;
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/my_research_api.dart' show AnswerPlace;
import '../data/studies_api.dart';
import 'snapshot_study.dart' show ResearchTrack;

void _defaultTrack(String event, Map<String, Object> props) =>
    unawaited(AppAnalytics.track(event, props));


/// The patient file's "Studies" tile (spec 5.2): per study the group,
/// date, consent, "X of Y", visits (done / next / later), Open study
/// form and Withdraw; Enrol for a study I am a member of. Hidden until
/// the server answers, and when there is nothing to show or do.
class StudiesTile extends StatefulWidget {
  const StudiesTile({
    super.key,
    required this.api,
    required this.patientId,
    required this.canEdit,
    required this.onOpenForm,
    this.onGoToAnswer,
    this.track,
    this.fallback = const [],
  });

  /// The overview's `studies` ({id, name}); shown when the per-patient
  /// studies endpoint is not there yet (no group or visits then).
  final List<(String id, String name)> fallback;

  final StudiesApi api;
  final String patientId;
  final bool canEdit;
  final void Function(StudyEnrolment enrolment, StudyVisit? visit) onOpenForm;
  final ValueChanged<AnswerPlace>? onGoToAnswer;
  final ResearchTrack? track;

  @override
  State<StudiesTile> createState() => _StudiesTileState();
}

class _StudiesTileState extends State<StudiesTile> {
  List<StudyEnrolment>? _items;
  List<MemberStudy> _member = const [];

  void _track(String e, Map<String, Object> p) =>
      (widget.track ?? _defaultTrack)(e, p);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final items = await widget.api.enrolments(widget.patientId).catchError((
        Object e,
      ) {
        if (widget.fallback.isEmpty) throw e;
        return [
          for (final (id, name) in widget.fallback)
            StudyEnrolment(studyId: id, name: name),
        ];
      });
      final member = widget.canEdit
          ? await widget.api.memberStudies().catchError(
              (Object _) => <MemberStudy>[],
            )
          : const <MemberStudy>[];
      if (mounted) {
        setState(() {
          _items = items;
          _member = member;
        });
      }
    } catch (_) {
      // Hidden when the server has no studies for this case.
    }
  }

  List<MemberStudy> get _canEnrol => [
    for (final s in _member)
      if (!(_items ?? const []).any((e) => e.studyId == s.id && e.isActive)) s,
  ];

  void _snack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _enrol() async {
    final result = await showCentersSheet<String>(
      context,
      builder: (_) => NewLookTheme(
        child: EnrolSheet(
          api: widget.api,
          patientId: widget.patientId,
          studies: _canEnrol,
          onGoToAnswer: widget.onGoToAnswer,
        ),
      ),
    );
    if (result != null && mounted) {
      _track('study_enrolled', {'eligibility': result});
      _snack(context.tr('Enrolled.'));
      await _load();
    }
  }

  Future<void> _withdraw(StudyEnrolment e) async {
    final done = await showCentersSheet<bool>(
      context,
      builder: (_) => NewLookTheme(
        child: WithdrawSheet(
          api: widget.api,
          patientId: widget.patientId,
          enrolment: e,
        ),
      ),
    );
    if (done == true && mounted) {
      _track('study_withdrawn', const {});
      await _load();
    }
  }

  Future<void> _markVisit(StudyEnrolment e, StudyVisit v) async {
    final failed = context.tr("Couldn't save. Try again.");
    try {
      await widget.api.markVisit(e.studyId, v.id, true);
      _track('study_visit_done', const {});
      if (mounted) await _load();
    } catch (_) {
      if (mounted) _snack(failed);
    }
  }

  Future<void> _complete(StudyEnrolment e) async {
    final failed = context.tr("Couldn't save. Try again.");
    try {
      await widget.api.complete(e.studyId, widget.patientId);
      if (mounted) await _load();
    } catch (_) {
      if (mounted) _snack(failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    if (items == null) return const SizedBox.shrink();
    final canEnrol = widget.canEdit && _canEnrol.isNotEmpty;
    if (items.isEmpty && !canEnrol) return const SizedBox.shrink();
    final c = context.nl;
    final type = context.nlType;
    return NLCard(
      key: const ValueKey('studies-tile'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.science_outlined, color: c.accent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.tr('Studies'),
                  style: type.label.copyWith(
                    color: c.text,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (canEnrol)
                TextButton.icon(
                  key: const ValueKey('study-enrol'),
                  onPressed: _enrol,
                  style: TextButton.styleFrom(foregroundColor: c.accent),
                  icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
                  label: Text(context.tr('Enrol')),
                ),
            ],
          ),
          for (final e in items) _enrolment(context, e),
        ],
      ),
    );
  }

  Widget _enrolment(BuildContext context, StudyEnrolment e) {
    final c = context.nl;
    final type = context.nlType;
    final details = [
      ?e.group,
      if (e.enrolledAt != null) context.nlDates().format(e.enrolledAt!.toLocal()),
      context.tr(e.consent ? 'Consent given' : 'No consent yet'),
      if (e.enrolled != null)
        e.target == null
            ? '${e.enrolled}'
            : context
                  .tr('{x} of {y}')
                  .replaceAll('{x}', '${e.enrolled}')
                  .replaceAll('{y}', '${e.target}'),
    ].join(' · ');
    return Container(
      key: ValueKey('study-enrolment-${e.studyId}'),
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.hairline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: NLOwnText(
                  e.name,
                  style: type.body.copyWith(
                    color: c.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (!e.isActive)
                Text(
                  context.tr(
                    e.status == 'withdrawn' ? 'Withdrawn' : 'Completed',
                  ),
                  style: type.small.copyWith(color: c.muted),
                ),
            ],
          ),
          Text(details, style: type.small.copyWith(color: c.muted)),
          if (e.visits.isNotEmpty) ...[
            const SizedBox(height: 6),
            for (final v in e.visits) _visit(context, e, v),
          ],
          if (widget.canEdit && e.canOpenForm)
            Wrap(
              spacing: 4,
              children: [
                if (e.canOpenForm)
                  TextButton.icon(
                    key: ValueKey('study-form-${e.studyId}'),
                    // With every visit done, the last one: without a visit
                    // the server does not keep the visit's answers.
                    onPressed: () => widget.onOpenForm(
                      e,
                      e.visits.where((v) => v.doneAt == null).firstOrNull ??
                          e.visits.lastOrNull,
                    ),
                    style: TextButton.styleFrom(foregroundColor: c.accent),
                    icon: const Icon(Icons.assignment_outlined, size: 18),
                    label: Text(
                      context.tr(
                        e.isActive ? 'Open study form' : 'View study form',
                      ),
                    ),
                  ),
                if (e.isActive &&
                    e.visits.isNotEmpty &&
                    e.visits.every((v) => v.doneAt != null))
                  TextButton.icon(
                    key: ValueKey('study-complete-${e.studyId}'),
                    onPressed: () => _complete(e),
                    style: TextButton.styleFrom(foregroundColor: c.accent),
                    icon: const Icon(Icons.task_alt_rounded, size: 18),
                    label: Text(context.tr('Mark complete')),
                  ),
                // A completed patient may still withdraw consent.
                if (!e.isWithdrawn)
                  TextButton.icon(
                    key: ValueKey('study-withdraw-${e.studyId}'),
                    onPressed: () => _withdraw(e),
                    style: TextButton.styleFrom(foregroundColor: c.muted),
                    icon: const Icon(Icons.logout_rounded, size: 18),
                    label: Text(context.tr('Withdraw')),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _visit(BuildContext context, StudyEnrolment e, StudyVisit v) {
    final c = context.nl;
    final type = context.nlType;
    final state = e.stateOf(v);
    final (icon, color, label) = switch (state) {
      VisitState.done => (
        Icons.check_circle_rounded,
        c.success,
        context.tr('Done'),
      ),
      VisitState.next => (
        Icons.schedule_rounded,
        c.warning,
        context.tr('Next'),
      ),
      VisitState.later => (
        Icons.radio_button_unchecked,
        c.muted,
        context.tr('Later'),
      ),
      VisitState.overdue => (
        Icons.error_outline_rounded,
        c.danger,
        context.tr('Overdue'),
      ),
    };
    final canMark =
        e.isActive &&
        widget.canEdit &&
        (state == VisitState.next || state == VisitState.overdue);
    final date = v.doneAt ?? v.dueAt;
    return InkWell(
      key: ValueKey('study-visit-${v.id}'),
      onTap: e.canOpenForm && widget.canEdit
          ? () => widget.onOpenForm(e, v)
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(v.name, style: type.body.copyWith(color: c.text)),
            ),
            Text(
              [
                label,
                if (date != null) context.nlDates().format(date.toLocal()),
              ].join(' · '),
              style: type.small.copyWith(color: color),
            ),
            if (canMark)
              IconButton(
                key: ValueKey('study-visit-done-${v.id}'),
                tooltip: context.tr('Mark visit done'),
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.check_rounded, size: 18, color: c.accent),
                onPressed: () => _markVisit(e, v),
              ),
          ],
        ),
      ),
    );
  }
}

/// Enrol: study, eligibility card, group, consent (required). Pops the
/// eligibility result once enrolled.
class EnrolSheet extends StatefulWidget {
  const EnrolSheet({
    super.key,
    required this.api,
    required this.patientId,
    required this.studies,
    this.onGoToAnswer,
  });

  final StudiesApi api;
  final String patientId;
  final List<MemberStudy> studies;
  final ValueChanged<AnswerPlace>? onGoToAnswer;

  @override
  State<EnrolSheet> createState() => _EnrolSheetState();
}

class _EnrolSheetState extends State<EnrolSheet> {
  MemberStudy? _study;
  Eligibility? _eligibility;
  bool _checking = false;
  int _group = 0;
  bool _consent = false;
  bool _sending = false;
  bool _confirmAnyway = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.studies.length == 1) _pick(widget.studies.single);
  }

  Future<void> _pick(MemberStudy s) async {
    setState(() {
      // Consent is to one study: another study asks for it again.
      if (_study?.id != s.id) {
        _group = 0;
        _consent = false;
      }
      _study = s;
      _error = null;
      _eligibility = null;
      _confirmAnyway = false;
      _checking = true;
    });
    try {
      final e = await widget.api.eligibility(s.id, widget.patientId);
      if (mounted && _study?.id == s.id) setState(() => _eligibility = e);
    } catch (_) {
      if (mounted) setState(() => _eligibility = const Eligibility());
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _enrol() async {
    final s = _study!;
    final e = _eligibility;
    final anyway = e != null && !e.eligible;
    if (anyway && !_confirmAnyway) {
      setState(() => _confirmAnyway = true);
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    final failed = context.tr("Couldn't save. Try again.");
    try {
      await widget.api.enrol(
        s.id,
        widget.patientId,
        groupId: s.groups.isEmpty ? null : s.groups[_group].id,
        consent: _consent,
        anyway: anyway,
      );
      if (mounted) Navigator.of(context).pop(e?.result ?? 'unknown');
    } catch (err) {
      if (mounted) {
        setState(() {
          _sending = false;
          // The server's words for group_required, consent_required,
          // already_enrolled (P5-L6).
          _error =
              err is PatientApiException &&
                  (err.failure == PatientApiFailure.invalid ||
                      err.failure == PatientApiFailure.duplicate) &&
                  err.message != null
              ? err.message
              : failed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final s = _study;
    final e = _eligibility;
    Widget title(String t, {bool required = false}) => Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 6),
      child: NLFieldLabel(
        t,
        required: required,
        style: type.small.copyWith(color: c.muted),
      ),
    );
    return SingleChildScrollView(
      key: const ValueKey('enrol-sheet'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('Enrol in a study'),
            style: type.label.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          title(context.tr('Study'), required: true),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final x in widget.studies)
                OptionPill(
                  key: ValueKey('enrol-study-${x.id}'),
                  label: x.name,
                  selected: s?.id == x.id,
                  onTap: () => _pick(x),
                ),
            ],
          ),
          if (_checking) ...[
            const SizedBox(height: 14),
            const LinearProgressIndicator(),
          ],
          if (e != null) ...[
            if (e.alreadyEnrolled)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: NLNotice(
                  key: const ValueKey('enrol-already'),
                  text: context.tr('Already enrolled in this study.'),
                  icon: Icons.check_circle_outline,
                ),
              )
            else ...[
              title(context.tr('Eligibility')),
              _eligibilityCard(context, e),
            ],
          ],
          if (s != null &&
              s.groups.isNotEmpty &&
              e?.alreadyEnrolled != true) ...[
            title(context.tr('Group')),
            NLSegmented(
              key: const ValueKey('enrol-group'),
              options: [for (final g in s.groups) g.name],
              selected: _group,
              onSelect: (i) => setState(() => _group = i),
            ),
          ],
          if (s != null && e?.alreadyEnrolled != true) ...[
            const SizedBox(height: 10),
            NLOptionRow(
              key: const ValueKey('enrol-consent'),
              multiple: true,
              selected: _consent,
              onTap: () => setState(() => _consent = !_consent),
              child: NLFieldLabel(
                context.tr('The patient consented to this study.'),
                required: s.consentRequired,
                style: type.body.copyWith(color: c.text),
              ),
            ),
          ],
          if (_confirmAnyway) ...[
            const SizedBox(height: 6),
            NLNotice(
              key: const ValueKey('enrol-anyway'),
              text: context.tr(
                'Enrol anyway? The lead will see this case as not meeting the rules.',
              ),
              icon: Icons.warning_amber_rounded,
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 10),
            NLNotice(
              text: _error!,
              kind: NLNoticeKind.danger,
              icon: Icons.warning_amber_rounded,
            ),
          ],
          const SizedBox(height: 16),
          NLPrimaryButton(
            key: const ValueKey('enrol-confirm'),
            label: context.tr(_confirmAnyway ? 'Enrol anyway' : 'Enrol'),
            arrow: false,
            loading: _sending,
            missing: [
              if (s == null)
                context.tr('Study')
              else if (s.consentRequired &&
                  !_consent &&
                  e?.alreadyEnrolled != true)
                context.tr('Consent'),
            ],
            onPressed: e?.alreadyEnrolled == true || _checking || _sending
                ? null
                : _enrol,
          ),
        ],
      ),
    );
  }

  Widget _eligibilityCard(BuildContext context, Eligibility e) {
    final c = context.nl;
    final type = context.nlType;
    final (headColor, head) = switch (e.result) {
      'eligible' => (c.success, context.tr('Meets the rules')),
      'ineligible' => (c.danger, context.tr('Does not meet the rules')),
      _ => (c.warning, context.tr('Missing data to check')),
    };
    return Container(
      key: const ValueKey('enrol-eligibility'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: c.hairline),
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            head,
            style: type.label.copyWith(
              color: headColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          for (final r in e.rules)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    switch (r.result) {
                      RuleResult.meets => Icons.check_rounded,
                      RuleResult.fails => Icons.close_rounded,
                      RuleResult.missing => Icons.help_outline_rounded,
                    },
                    size: 16,
                    color: switch (r.result) {
                      RuleResult.meets => c.success,
                      RuleResult.fails => c.danger,
                      RuleResult.missing => c.warning,
                    },
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.label,
                          style: type.small.copyWith(color: c.text),
                        ),
                        if (r.result == RuleResult.missing &&
                            r.place != null &&
                            r.place!.isExact &&
                            widget.onGoToAnswer != null)
                          TextButton.icon(
                            key: ValueKey('enrol-go-${r.place!.questionId}'),
                            onPressed: () {
                              Navigator.of(context).pop();
                              widget.onGoToAnswer!(r.place!);
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: c.accent,
                              padding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                            ),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: Text(context.tr('Go to the missing answer')),
                          ),
                      ],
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

/// Withdraw: reason + "keep the data collected so far".
class WithdrawSheet extends StatefulWidget {
  const WithdrawSheet({
    super.key,
    required this.api,
    required this.patientId,
    required this.enrolment,
  });

  final StudiesApi api;
  final String patientId;
  final StudyEnrolment enrolment;

  @override
  State<WithdrawSheet> createState() => _WithdrawSheetState();
}

class _WithdrawSheetState extends State<WithdrawSheet> {
  final _reason = TextEditingController();
  bool _keepData = true;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    final failed = context.tr("Couldn't save. Try again.");
    try {
      await widget.api.withdraw(
        widget.enrolment.studyId,
        widget.patientId,
        reason: _reason.text.trim(),
        keepData: _keepData,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _sending = false;
          _error = failed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return SingleChildScrollView(
      key: const ValueKey('withdraw-sheet'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context
                .tr('Withdraw from {study}')
                .replaceAll('{study}', widget.enrolment.name),
            style: type.label.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('withdraw-reason'),
            controller: _reason,
            onChanged: (_) => setState(() {}),
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: '${context.tr('Reason')} *',
            ),
          ),
          SwitchListTile.adaptive(
            key: const ValueKey('withdraw-keep-data'),
            contentPadding: EdgeInsets.zero,
            value: _keepData,
            onChanged: (v) => setState(() => _keepData = v),
            title: Text(
              context.tr('Keep the data collected so far'),
              style: type.body.copyWith(color: c.text),
            ),
            subtitle: Text(
              context.tr(
                'Turn off only if the patient withdrew consent for use.',
              ),
              style: type.small.copyWith(color: c.muted),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            NLNotice(
              text: _error!,
              kind: NLNoticeKind.danger,
              icon: Icons.warning_amber_rounded,
            ),
          ],
          const SizedBox(height: 16),
          NLPrimaryButton(
            key: const ValueKey('withdraw-confirm'),
            label: context.tr('Withdraw'),
            arrow: false,
            destructive: true,
            loading: _sending,
            missing: [
              if (_reason.text.trim().isEmpty) context.tr('Reason'),
            ],
            onPressed: _send,
          ),
        ],
      ),
    );
  }
}
