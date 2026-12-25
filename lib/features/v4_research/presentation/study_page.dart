import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/my_research_api.dart' show AnswerPlace;
import '../data/studies_api.dart';
import 'snapshot_study.dart' show ResearchTrack;
import 'studies_tile.dart';

/// What a study's type is called.
String? studyTypeText(BuildContext context, String? type) => switch (type) {
  'thesis' => context.tr('Thesis'),
  'observational' => context.tr('Observational'),
  'trial' => context.tr('Trial'),
  'registry_substudy' => context.tr('Registry substudy'),
  'snapshot' => context.tr('Snapshot study'),
  _ => null,
};

/// What a study that is not running says; null while it runs.
String? studyStatusText(BuildContext context, String status) =>
    switch (status) {
      'draft' => context.tr('Draft'),
      'pending_approval' => context.tr('With the committee'),
      'closed' || 'archived' => context.tr('Closed'),
      _ => null,
    };

/// A study as one of its doctors opens it: what it is and how far, my own
/// patients in it with the next visit and what is missing, "Enrol a patient"
/// and "Leave".
class StudyPage extends StatefulWidget {
  const StudyPage({
    super.key,
    required this.api,
    required this.studyId,
    required this.onOpenPatient,
    required this.onOpenPlace,
    required this.pickPatient,
    this.name = '',
    this.onManage,
    this.track,
  });

  final StudiesApi api;
  final String studyId;

  /// Shown until the study answers.
  final String name;

  final FutureOr<void> Function(String patientId) onOpenPatient;
  final FutureOr<void> Function(AnswerPlace place) onOpenPlace;

  /// Lets the doctor choose one of their patients; null when they go back.
  final Future<String?> Function(BuildContext context) pickPatient;

  /// The lead's management page.
  final void Function(StudyDetails study)? onManage;
  final ResearchTrack? track;

  @override
  State<StudyPage> createState() => _StudyPageState();
}

class _StudyPageState extends State<StudyPage> {
  StudyDetails? _study;
  String? _failed;
  bool _leaving = false;

  void _track(String e, Map<String, Object> p) =>
      (widget.track ?? (e, p) => unawaited(AppAnalytics.track(e, p)))(e, p);

  @override
  void initState() {
    super.initState();
    _track('study_page_opened', const {});
    _load();
  }

  /// Again after a file was open: what is shown stays when it fails.
  Future<void> _load() async {
    if (_failed != null) setState(() => _failed = null);
    try {
      final study = await widget.api.study(widget.studyId);
      if (mounted) setState(() => _study = study);
    } catch (e) {
      if (!mounted || _study != null) return;
      final gone =
          e is PatientApiException && e.failure == PatientApiFailure.notFound;
      setState(
        () => _failed = context.tr(
          gone ? 'This study is not open to you.' : "Couldn't load. Try again.",
        ),
      );
    }
  }

  void _snack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _then(FutureOr<void> opened) async {
    await opened;
    if (mounted) await _load();
  }

  Future<void> _enrol(StudyDetails s) async {
    final patientId = await widget.pickPatient(context);
    if (patientId == null || !mounted) return;
    final done = await showCentersSheet<EnrolResult>(
      context,
      builder: (_) => NewLookTheme(
        child: EnrolSheet(
          api: widget.api,
          patientId: patientId,
          studies: [s.asMember],
          onGoToAnswer: (place) => unawaited(_then(widget.onOpenPlace(place))),
        ),
      ),
    );
    if (done == null || !mounted) return;
    _track('study_enrolled', {'eligibility': done.eligibility});
    _snack(addedToStudyText(context, done.study));
    await _load();
  }

  Future<void> _leave(StudyDetails s) async {
    final sure = await askNLQuestion(
      context,
      title: context.tr('Leave this study?'),
      message: context.tr(
        'You will not add patients to it any more. Your patients who are in it stay in it.',
      ),
      icon: Icons.logout_rounded,
      yes: context.tr('Leave the study'),
      yesIcon: Icons.logout_rounded,
      no: context.tr('Cancel'),
      destructive: true,
    );
    if (!sure || !mounted) return;
    setState(() => _leaving = true);
    final failed = context.tr("Couldn't save. Try again.");
    final left = context.tr('You left the study.');
    try {
      await widget.api.leave(s.id);
      if (!mounted) return;
      _track('study_left', const {});
      _snack(left);
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _leaving = false);
      _snack((e is PatientApiException ? e.message : null) ?? failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final s = _study;
    final Widget body;
    if (_failed case final failed?) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLNotice(text: failed, icon: Icons.warning_amber_rounded),
          const SizedBox(height: 12),
          NLSecondaryButton(
            key: const ValueKey('study-page-retry'),
            icon: Icons.refresh_rounded,
            label: context.tr('Retry'),
            onPressed: _load,
          ),
        ],
      );
    } else if (s == null) {
      body = Column(
        key: const ValueKey('study-page-skeleton'),
        children: [
          for (final h in const [120.0, 160.0])
            Container(
              height: h,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: c.segmentTrack,
                borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
              ),
            ),
        ],
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _about(context, s),
          const SizedBox(height: 12),
          if (s.canEnrol) ...[
            NLPrimaryButton(
              key: const ValueKey('study-page-enrol'),
              label: context.tr('Enrol a patient'),
              icon: Icons.person_add_alt_1_outlined,
              arrow: false,
              onPressed: () => _enrol(s),
            ),
            const SizedBox(height: 12),
          ],
          _patients(context, s),
          if (s.canManage && widget.onManage != null) ...[
            const SizedBox(height: 12),
            NLSecondaryButton(
              key: const ValueKey('study-page-manage'),
              icon: Icons.settings_outlined,
              label: context.tr('Manage the study'),
              onPressed: () => widget.onManage!(s),
            ),
          ],
          if (s.canLeave) ...[
            const SizedBox(height: 12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: NLLink(
                key: const ValueKey('study-page-leave'),
                icon: Icons.logout_rounded,
                color: c.danger,
                label: context.tr('Leave the study'),
                onTap: _leaving ? () {} : () => _leave(s),
              ),
            ),
          ],
        ],
      );
    }
    return NLPageScaffold(
      title: s?.name ?? widget.name,
      maxWidth: 760,
      child: body,
    );
  }

  Widget _about(BuildContext context, StudyDetails s) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    final description = s.descriptionFor(lang);
    final line = [
      ?studyTypeText(context, s.type),
      ?studyStatusText(context, s.status),
      if (s.lead != null)
        context.tr('Led by {name}').replaceAll('{name}', s.lead!),
    ].join(' · ');
    return NLCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (line.isNotEmpty)
            Text(line, style: type.small.copyWith(color: c.muted)),
          if (description != null) ...[
            const SizedBox(height: 6),
            NLOwnText(description, style: type.body.copyWith(color: c.text)),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  context.tr('Patients in the study'),
                  style: type.body.copyWith(color: c.text),
                ),
              ),
              Text(
                s.target == null
                    ? '${s.enrolled}'
                    : context
                          .tr('{x} of {y}')
                          .replaceAll('{x}', '${s.enrolled}')
                          .replaceAll('{y}', '${s.target}'),
                key: const ValueKey('study-page-counter'),
                style: type.label.copyWith(
                  color: c.text,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          if ((s.target ?? 0) > 0) ...[
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(NewLookMetrics.pillRadius),
              child: LinearProgressIndicator(
                value: (s.enrolled / s.target!).clamp(0, 1).toDouble(),
                minHeight: 6,
                backgroundColor: c.segmentTrack,
                valueColor: AlwaysStoppedAnimation(c.accent),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _patients(BuildContext context, StudyDetails s) {
    final c = context.nl;
    final type = context.nlType;
    return NLCard(
      key: const ValueKey('study-page-patients'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${context.tr('My patients in it')} · ${s.myCases}',
            style: type.label.copyWith(
              color: c.text,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (s.patients.isEmpty) ...[
            const SizedBox(height: 6),
            Text(
              context.tr('None of your patients is in this study yet.'),
              style: type.small.copyWith(color: c.muted),
            ),
          ],
          for (final p in s.patients) _patient(context, p),
        ],
      ),
    );
  }

  Widget _patient(BuildContext context, StudyPatient p) {
    final c = context.nl;
    final type = context.nlType;
    final visit = p.nextVisit;
    final missing = p.missingPlace;
    final title = [?p.name, ?p.number].join(' · ');
    final overdue = visit?.state == 'overdue';
    return Container(
      key: ValueKey('study-patient-${p.patientId}'),
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: c.hairline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: ValueKey('study-patient-open-${p.patientId}'),
            onTap: () => _then(widget.onOpenPatient(p.patientId)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: NewLookMetrics.minTap,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        NLOwnText(
                          title.isEmpty
                              ? context
                                    .tr('Case #{id}')
                                    .replaceAll('{id}', p.patientId)
                              : title,
                          style: type.body.copyWith(
                            color: c.text,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (p.group != null || p.status == 'completed')
                          Text(
                            [
                              ?p.group,
                              if (p.status == 'completed')
                                context.tr('Completed'),
                            ].join(' · '),
                            style: type.small.copyWith(color: c.muted),
                          ),
                        if (visit != null)
                          Text(
                            [
                              context
                                  .tr('Next visit: {name}')
                                  .replaceAll('{name}', visit.name),
                              if (visit.dueAt != null)
                                context.nlDates().format(visit.dueAt!),
                              if (overdue) context.tr('Overdue'),
                            ].join(' · '),
                            key: ValueKey('study-patient-visit-${p.patientId}'),
                            style: type.small.copyWith(
                              color: overdue ? c.danger : c.muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 20, color: c.muted),
                ],
              ),
            ),
          ),
          if (missing != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: NLLink(
                key: ValueKey('study-patient-missing-${p.patientId}'),
                icon: Icons.edit_note_rounded,
                fontSize: 14,
                label: context
                    .tr('Missing answers: {n}')
                    .replaceAll('{n}', '${p.missing}'),
                onTap: () => _then(widget.onOpenPlace(missing)),
              ),
            ),
        ],
      ),
    );
  }
}
