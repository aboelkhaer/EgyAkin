import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/services/kept_drafts.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart'
    show AnswersSaveResult;
import 'package:egy_akin/features/v4_form/presentation/data_tab.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab_cubit.dart';
import 'package:egy_akin/features/v4_form/presentation/draft_keeper.dart';
import 'package:egy_akin/features/v4_form/presentation/unsaved_changes_guard.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/put_back_notice.dart';

import '../../../exports.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/studies_api.dart';
import 'snapshot_study.dart' show ResearchTrack;

/// "Open study form" (spec 5.2): the generic Data tab filtered to one
/// study, with a visit picker. Answers are saved with the visit id. Read-only
/// once the patient completed or left the study: the server takes no more
/// answers for its visits.
class StudyFormPage extends StatefulWidget {
  const StudyFormPage({
    super.key,
    required this.api,
    required this.patientId,
    required this.enrolment,
    required this.episodes,
    required this.saveAnswers,
    this.visit,
    this.canEdit = true,
    this.canSeeIdentity = true,
    this.activeClassifications = const {},
    this.onSaved,
    this.track,
    this.saveReading,
  });

  /// Saves one dated number with its unit; null keeps readings in the
  /// section's save.
  final ReadingSaver? saveReading;

  final StudiesApi api;
  final String patientId;
  final StudyEnrolment enrolment;
  final List<DataEpisode> episodes;
  final StudyVisit? visit;
  final bool canEdit;

  /// False for a non-owner: identity answers come masked and are not sent.
  final bool canSeeIdentity;
  final Set<String> activeClassifications;

  /// `PUT answers` for the file; the page adds `study_visit_id`.
  final AnswersSaver saveAnswers;
  final VoidCallback? onSaved;
  final ResearchTrack? track;

  @override
  State<StudyFormPage> createState() => _StudyFormPageState();
}

class _StudyFormPageState extends State<StudyFormPage> {
  StudyVisit? _visit;

  /// One form per visit opened, by visit id: edits stay when the doctor
  /// looks at another visit.
  final _forms = <String?, DataTabCubit>{};

  /// Keeps each visit's unsaved answers on the device.
  final _keepers = <String?, DraftKeeper>{};

  /// Visits whose form was read before another visit saved (they share the
  /// answers that belong to no visit).
  final _stale = <String?>{};

  DataTabCubit get _cubit => _forms[_visit?.id]!;

  /// The patient left or completed the study: before the form opened, or
  /// while it was open (the server refused a save).
  late bool _closed = !widget.enrolment.isActive;
  String? _closedMessage;

  Future<AnswersSaveResult> _save(List<Map<String, dynamic>> items) async {
    try {
      return await widget.saveAnswers(items);
    } on PatientApiException catch (e) {
      if (e.code == 'not_enrolled' && mounted) {
        setState(() {
          _closed = true;
          _closedMessage = e.message;
        });
        // The file's study row shows the new status.
        widget.onSaved?.call();
      }
      rethrow;
    }
  }

  @override
  void initState() {
    super.initState();
    _visit = widget.visit;
    _forms[_visit?.id] = _build();
  }

  @override
  void dispose() {
    for (final keeper in _keepers.values) {
      keeper.dispose();
    }
    for (final form in _forms.values) {
      form.close();
    }
    super.dispose();
  }

  void _track(String e, Map<String, Object> p) =>
      (widget.track ?? (e, p) => unawaited(AppAnalytics.track(e, p)))(e, p);

  DataTabCubit _build() {
    final visitId = _visit?.id;
    final studyId = widget.enrolment.studyId;
    final form = DataTabCubit(
      loadForm: (episodeId) => widget.api.studyForm(
        widget.patientId,
        studyId,
        visitId: visitId,
        episodeId: episodeId,
      ),
      saveAnswers: (items) => _save([
        for (final item in items) {...item, 'study_visit_id': ?visitId},
      ]),
      saveReading: widget.saveReading,
      onSaved: (_) {
        _track('study_visit_saved', const {});
        _stale.addAll(_forms.keys.where((id) => id != visitId));
        widget.onSaved?.call();
      },
      track: _track,
      episodes: widget.episodes,
      canSeeIdentity: widget.canSeeIdentity,
      activeClassifications: widget.activeClassifications,
    );
    if (widget.canEdit && !_closed && sl.isRegistered<KeptDrafts>()) {
      _keepers[visitId] = DraftKeeper(
        cubit: form,
        slot: sl<KeptDrafts>().slot(
          'study:$studyId:${visitId ?? '-'}:${widget.patientId}',
        ),
      );
    }
    return form..load();
  }

  /// "Due 3 Mar 2027" for a visit whose day has not come yet: what is typed
  /// for it now is written before its time.
  String? _dueText(BuildContext context) {
    final v = _visit;
    final due = v?.dueAt;
    if (v == null || due == null || v.doneAt != null) return null;
    if (!due.isAfter(DateTime.now())) return null;
    return context
        .tr('Due {date}')
        .replaceAll('{date}', context.nlDates().format(due));
  }

  void _pick(StudyVisit v) {
    if (v.id == _visit?.id) return;
    setState(() {
      _visit = v;
      _forms[v.id] ??= _build();
    });
    if (_stale.remove(v.id)) unawaited(_cubit.refreshForms());
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.enrolment;
    return UnsavedChangesGuard(
      // Nothing left to save: leaving does not ask.
      cubit: _closed ? null : _cubit,
      others: _closed ? const [] : _forms.values,
      onLeave: () {
        for (final keeper in _keepers.values) {
          keeper.forget();
        }
      },
      child: NLPageScaffold(
        title: e.name,
        maxWidth: 900,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_closed) ...[
              NLNotice(
                key: const ValueKey('study-form-closed'),
                text:
                    _closedMessage ??
                    context.tr(
                      'The patient is no longer in this study. Its answers can be read but not changed.',
                    ),
                kind: NLNoticeKind.info,
                icon: Icons.lock_outline_rounded,
              ),
              const SizedBox(height: 12),
            ],
            if (e.visits.isNotEmpty) ...[
              SingleChildScrollView(
                key: const ValueKey('study-visit-picker'),
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final v in e.visits)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          key: ValueKey('study-visit-pick-${v.id}'),
                          label: Text(v.name),
                          selected: v.id == _visit?.id,
                          labelStyle: context.nlType.small.copyWith(
                            color: v.id == _visit?.id
                                ? context.nl.onPrimary
                                : context.nl.text,
                          ),
                          selectedColor: context.nl.primary,
                          backgroundColor: context.nl.surface,
                          side: BorderSide(color: context.nl.border),
                          showCheckmark: false,
                          onSelected: (_) => _pick(v),
                        ),
                      ),
                  ],
                ),
              ),
              if (_dueText(context) case final due?)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    due,
                    key: const ValueKey('study-visit-due'),
                    style: context.nlType.small.copyWith(
                      color: context.nl.muted,
                    ),
                  ),
                ),
              const SizedBox(height: 12),
            ],
            if (_keepers[_visit?.id] case final keeper? when !_closed)
              PutBackNotice(
                key: ValueKey('put-back-${_visit?.id}'),
                keeper: keeper,
              ),
            BlocProvider<DataTabCubit>.value(
              key: ValueKey('study-form-${_visit?.id}'),
              value: _cubit,
              child: LayoutBuilder(
                builder: (context, c) => DataTab(
                  canEdit: widget.canEdit && !_closed,
                  wide: c.maxWidth >= 900,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
