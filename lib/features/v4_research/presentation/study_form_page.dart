import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab_cubit.dart';

import '../../../exports.dart';
import '../data/studies_api.dart';
import 'snapshot_study.dart' show ResearchTrack;

/// "Open study form" (spec 5.2): the generic Data tab filtered to one
/// study, with a visit picker. Answers are saved with the visit id.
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
    this.onSaved,
    this.track,
  });

  final StudiesApi api;
  final String patientId;
  final StudyEnrolment enrolment;
  final List<DataEpisode> episodes;
  final StudyVisit? visit;
  final bool canEdit;

  /// `PUT answers` for the file; the page adds `study_visit_id`.
  final AnswersSaver saveAnswers;
  final VoidCallback? onSaved;
  final ResearchTrack? track;

  @override
  State<StudyFormPage> createState() => _StudyFormPageState();
}

class _StudyFormPageState extends State<StudyFormPage> {
  StudyVisit? _visit;
  DataTabCubit? _cubit;

  @override
  void initState() {
    super.initState();
    _visit = widget.visit;
    _cubit = _build();
  }

  @override
  void dispose() {
    _cubit?.close();
    super.dispose();
  }

  void _track(String e, Map<String, Object> p) =>
      (widget.track ?? (e, p) => unawaited(AppAnalytics.track(e, p)))(e, p);

  DataTabCubit _build() {
    final visitId = _visit?.id;
    final studyId = widget.enrolment.studyId;
    return DataTabCubit(
      loadForm: (episodeId) => widget.api.studyForm(
        widget.patientId,
        studyId,
        visitId: visitId,
        episodeId: episodeId,
      ),
      saveAnswers: (items) => widget.saveAnswers([
        for (final item in items) {...item, 'study_visit_id': ?visitId},
      ]),
      onSaved: (_) {
        _track('study_visit_saved', const {});
        widget.onSaved?.call();
      },
      track: _track,
      episodes: widget.episodes,
    )..load();
  }

  void _pick(StudyVisit v) {
    if (v.id == _visit?.id) return;
    final old = _cubit;
    setState(() {
      _visit = v;
      _cubit = _build();
    });
    old?.close();
  }

  @override
  Widget build(BuildContext context) {
    final e = widget.enrolment;
    return NLPageScaffold(
      title: e.name,
      maxWidth: 900,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
                        onSelected: (_) => _pick(v),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          BlocProvider<DataTabCubit>.value(
            key: ValueKey('study-form-${_visit?.id}'),
            value: _cubit!,
            child: LayoutBuilder(
              builder: (context, c) =>
                  DataTab(canEdit: widget.canEdit, wide: c.maxWidth >= 900),
            ),
          ),
        ],
      ),
    );
  }
}
