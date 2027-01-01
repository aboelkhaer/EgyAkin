import 'package:egy_akin/app/network/page_reads.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart'
    show HomeSurface;
import 'package:egy_akin/features/v4_patient_file/presentation/widgets/overview_cards.dart'
    show OverviewTitle;
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/shared/widgets/leave_guard.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:intl/intl.dart' show Bidi;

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
    this.onAdd,
    this.onChanged,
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

  /// "Add to a study": the sheet with my studies and "New study". The tile
  /// then stays on a file that is in none. Null keeps the tile's own list.
  final VoidCallback? onAdd;

  /// The patient went into or out of a study: the file reads itself again.
  final VoidCallback? onChanged;
  final ResearchTrack? track;

  @override
  State<StudiesTile> createState() => _StudiesTileState();
}

class _StudiesTileState extends State<StudiesTile>
    with StopsPageReads<StudiesTile> {
  List<StudyEnrolment>? _items;
  List<MemberStudy> _member = const [];

  void _track(String e, Map<String, Object> p) =>
      (widget.track ?? _defaultTrack)(e, p);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(StudiesTile old) {
    super.didUpdateWidget(old);
    Set<String> ids(StudiesTile w) => {for (final (id, _) in w.fallback) id};
    // The file was read again and names other studies.
    if (!setEquals(ids(old), ids(widget))) _load();
  }

  Future<void> _load() async {
    try {
      final items = await reading(
        () => widget.api.enrolments(widget.patientId),
      ).catchError((Object e) {
        if (widget.fallback.isEmpty) throw e;
        return [
          for (final (id, name) in widget.fallback)
            StudyEnrolment(studyId: id, name: name),
        ];
      });
      final member = widget.canEdit && widget.onAdd == null
          ? await reading(widget.api.memberStudies).catchError(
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
    final done = await showCentersSheet<EnrolResult>(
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
    if (done != null && mounted) {
      _track('study_enrolled', {'eligibility': done.eligibility});
      _snack(addedToStudyText(context, done.study));
      await _load();
      widget.onChanged?.call();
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
      widget.onChanged?.call();
    }
  }

  Future<void> _markVisit(StudyEnrolment e, StudyVisit v) async {
    final sure = await askNLQuestion(
      context,
      title: context.tr('Is the visit done?'),
      message: '${v.name} · ${e.name}',
      yes: context.tr('Yes, it is done'),
      yesIcon: Icons.check_rounded,
      no: context.tr('Not yet'),
      tone: NLDialogTone.success,
    );
    if (!sure || !mounted) return;
    if (!await _setVisit(e, v, true) || !mounted) return;
    _track('study_visit_done', const {});
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          key: const ValueKey('study-visit-marked'),
          persist: false,
          duration: const Duration(seconds: 8),
          content: Text(context.tr('The visit is marked as done.')),
          action: SnackBarAction(
            label: context.tr('Undo'),
            onPressed: () {
              if (mounted) unawaited(_setVisit(e, v, false));
            },
          ),
        ),
      );
  }

  Future<bool> _setVisit(StudyEnrolment e, StudyVisit v, bool done) async {
    final failed = context.tr("Couldn't save. Try again.");
    try {
      await widget.api.markVisit(e.studyId, v.id, done);
      if (mounted) await _load();
      return true;
    } catch (_) {
      if (mounted) _snack(failed);
      return false;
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
    final canEnrol =
        widget.canEdit && (widget.onAdd != null || _canEnrol.isNotEmpty);
    if (items.isEmpty && !canEnrol) return const SizedBox.shrink();
    final c = context.nl;
    final type = context.nlType;
    return HomeSurface(
      key: const ValueKey('studies-tile'),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: OverviewTitle(
                  context.tr('Studies'),
                  icon: Icons.science_outlined,
                ),
              ),
              if (canEnrol)
                TextButton.icon(
                  key: const ValueKey('study-enrol'),
                  onPressed: widget.onAdd ?? _enrol,
                  style: TextButton.styleFrom(
                    foregroundColor: c.accent,
                    backgroundColor: c.accent.withValues(
                      alpha: c.isDark ? .14 : .07,
                    ),
                    minimumSize: const Size(44, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: const StadiumBorder(),
                    textStyle: type.label.copyWith(fontSize: 12.5),
                  ),
                  icon: Icon(
                    widget.onAdd == null
                        ? Icons.person_add_alt_1_outlined
                        : Icons.add_rounded,
                    size: 18,
                  ),
                  label: Text(
                    context.tr(
                      widget.onAdd == null ? 'Enrol' : 'Add to a study',
                    ),
                  ),
                ),
            ],
          ),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                context.tr('This patient is not in a study.'),
                style: type.small.copyWith(color: c.muted),
              ),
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
      if (e.enrolledAt != null)
        context.nlDates().format(e.enrolledAt!.toLocal()),
      if (e.consent || e.consentRequired)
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
          if (widget.canEdit && (e.canOpenForm || !e.isWithdrawn))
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
            // On a narrow phone the state goes under the visit's name.
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 8,
                children: [
                  Text(v.name, style: type.body.copyWith(color: c.text)),
                  Text(
                    [
                      label,
                      if (date != null)
                        context.nlDates().format(date.toLocal()),
                    ].join(' · '),
                    style: type.small.copyWith(color: color),
                  ),
                ],
              ),
            ),
            if (canMark)
              TextButton.icon(
                key: ValueKey('study-visit-done-${v.id}'),
                onPressed: () => _markVisit(e, v),
                style: TextButton.styleFrom(
                  foregroundColor: c.accent,
                  visualDensity: VisualDensity.compact,
                ),
                icon: const Icon(Icons.check_rounded, size: 18),
                label: Text(context.tr('Mark done')),
              ),
          ],
        ),
      ),
    );
  }
}

/// What the Enrol sheet pops once the patient is in.
class EnrolResult {
  const EnrolResult({required this.study, required this.eligibility});

  /// The study's name.
  final String study;

  /// As in [Eligibility.result].
  final String eligibility;
}

String addedToStudyText(BuildContext context, String study) =>
    context.tr('Added to {study}.').replaceAll('{study}', study);

/// Enrol: study, eligibility card, group, consent (when the study needs it).
/// Pops an [EnrolResult] once enrolled.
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

  /// Null until the doctor picks: a group chosen for them would put a patient
  /// in the wrong one by a slip.
  int? _group;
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
        _group = null;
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
        groupId: _group == null ? null : s.groups[_group!].id,
        consent: s.consentRequired && _consent,
        anyway: anyway,
      );
      if (mounted) {
        Navigator.of(
          context,
        ).pop(EnrolResult(study: s.name, eligibility: e?.result ?? 'unknown'));
      }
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
            const NLSkeleton(
              kind: NLSkeletonKind.lines,
              count: 3,
              padding: EdgeInsets.zero,
            ),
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
            title(context.tr('Group'), required: true),
            NLSegmented(
              key: const ValueKey('enrol-group'),
              options: [for (final g in s.groups) g.name],
              selected: _group ?? -1,
              onSelect: (i) => setState(() => _group = i),
            ),
          ],
          if (s != null && s.consentRequired && e?.alreadyEnrolled != true) ...[
            const SizedBox(height: 10),
            NLOptionRow(
              key: const ValueKey('enrol-consent'),
              multiple: true,
              selected: _consent,
              onTap: () => setState(() => _consent = !_consent),
              child: NLFieldLabel(
                context.tr('The patient consented to this study.'),
                required: true,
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
            icon: Icons.person_add_alt_1_outlined,
            arrow: false,
            loading: _sending,
            missing: [
              if (s == null)
                context.tr('Study')
              else if (e?.alreadyEnrolled != true) ...[
                if (s.groups.isNotEmpty && _group == null) context.tr('Group'),
                if (s.consentRequired && !_consent) context.tr('Consent'),
              ],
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
          for (final (title, exclusion) in [
            (context.tr('Must have'), false),
            (context.tr('Must not have'), true),
          ])
            if (e.rules.any((r) => r.exclusion == exclusion)) ...[
              const SizedBox(height: 10),
              Text(
                title,
                key: ValueKey(
                  exclusion ? 'enrol-must-not-have' : 'enrol-must-have',
                ),
                style: type.small.copyWith(
                  color: c.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              ..._ruleSets(context, [
                for (final r in e.rules)
                  if (r.exclusion == exclusion) r,
              ]),
            ],
        ],
      ),
    );
  }

  /// The rules of one kind, with "or" between the sets.
  List<Widget> _ruleSets(BuildContext context, List<EligibilityRule> rules) {
    final c = context.nl;
    final type = context.nlType;
    return [
      for (final (i, r) in rules.indexed) ...[
        if (i > 0 && rules[i - 1].group != r.group)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 6, start: 22),
            child: Text(
              context.tr('or'),
              style: type.small.copyWith(color: c.muted),
            ),
          ),
        _rule(context, r),
      ],
    ];
  }

  /// One rule, the patient's own answer and what follows from it.
  Widget _rule(BuildContext context, EligibilityRule r) {
    final c = context.nl;
    final type = context.nlType;
    final (icon, color, words) = switch ((r.result, r.exclusion)) {
      (RuleResult.meets, false) => (Icons.check_rounded, c.success, 'Meets it'),
      (RuleResult.fails, false) => (
        Icons.close_rounded,
        c.danger,
        'Does not meet it',
      ),
      (RuleResult.meets, true) => (
        Icons.check_rounded,
        c.success,
        'Not excluded',
      ),
      (RuleResult.fails, true) => (Icons.close_rounded, c.danger, 'Excluded'),
      (RuleResult.missing, _) => (
        Icons.help_outline_rounded,
        c.warning,
        'No answer yet',
      ),
    };
    final answer = r.answer;
    final canGo =
        r.result == RuleResult.missing &&
        (r.place?.isExact ?? false) &&
        widget.onGoToAnswer != null;
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Arabic words around an English name keep the page's order.
                if (Bidi.hasAnyRtl(r.label))
                  Text(r.label, style: type.small.copyWith(color: c.text))
                else
                  NLOwnText(r.label, style: type.small.copyWith(color: c.text)),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: context.tr(words),
                        style: TextStyle(color: color),
                      ),
                      // The answer keeps its own direction: a number stays
                      // before its unit.
                      if (answer != null)
                        TextSpan(
                          text:
                              ' · ${context.tr("The patient's answer")}: '
                              '\u2068$answer\u2069',
                        ),
                    ],
                  ),
                  style: type.small.copyWith(color: c.muted),
                ),
                if (canGo)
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
    return LeaveGuard(
      unsaved: _reason.text.trim().isNotEmpty && !_sending,
      message: context.tr('What you wrote will be lost.'),
      child: SingleChildScrollView(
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
              icon: Icons.logout_rounded,
              arrow: false,
              destructive: true,
              loading: _sending,
              missing: [if (_reason.text.trim().isEmpty) context.tr('Reason')],
              onPressed: _send,
            ),
          ],
        ),
      ),
    );
  }
}
