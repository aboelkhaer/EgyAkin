import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/features/v4_completeness/domain/completeness.dart';
import 'package:egy_akin/features/v4_completeness/presentation/pages/review_screen.dart';
import 'package:egy_akin/features/v4_events/domain/event_record.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab_cubit.dart';
import 'package:egy_akin/features/v4_form/presentation/section_form.dart';
import 'package:egy_akin/features/v4_centers/data/centers_api.dart';
import 'package:egy_akin/features/v4_centers/presentation/assistant_banner.dart';
import 'package:egy_akin/features/v4_centers/presentation/study_tag_sheet.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_v4.dart';

import '../../../exports.dart';
import '../data/patient_file_repository.dart';
import '../domain/patient_overview.dart';
import 'patient_file_cubit.dart';
import 'patient_file_screen.dart';

/// The v4 patient file as opened from the app (`patient_api_version` 4).
/// The Data tab (P2-F3) shows the v4 form and saves it (P2-F4): "Fill
/// missing", episode rows and follow-up open it. [openSections] (today's
/// section screens) is kept for callers but no longer used here.
class V4PatientFilePage extends StatefulWidget {
  const V4PatientFilePage({
    super.key,
    required this.patientId,
    required this.openSections,
    this.repository,
    this.api,
    this.centersApi,
  });

  final String patientId;
  final VoidCallback openSections;
  final PatientFileRepository? repository;
  final PatientApiV4? api;
  final CentersApi? centersApi;

  @override
  State<V4PatientFilePage> createState() => _V4PatientFilePageState();
}

class _V4PatientFilePageState extends State<V4PatientFilePage> {
  DataTabCubit? _data;
  String _dataEpisodes = '';

  String get patientId => widget.patientId;
  VoidCallback get openSections => widget.openSections;
  PatientApiV4 get _client => widget.api ?? sl<PatientApiV4>();
  CentersApi? get _centers =>
      widget.centersApi ??
      (sl.isRegistered<CentersApi>() ? sl<CentersApi>() : null);

  @override
  void dispose() {
    _data?.close();
    super.dispose();
  }

  /// One Data tab cubit per set of episodes, so edits survive tab changes.
  DataTabCubit _dataFor(PatientOverview o, PatientFileCubit file) {
    final episodes = [
      for (final e in o.episodes)
        if (!e.isPopulation)
          DataEpisode(
            id: e.id,
            name: e.stageLabel == null ? e.name : '${e.name} · ${e.stageLabel}',
            isOpen: e.isOpen,
            classificationKey: e.classificationKey,
          ),
    ];
    final signature = episodes.map((e) => '${e.id}:${e.isOpen}').join(',');
    final current = _data;
    if (current != null && signature == _dataEpisodes) return current;
    current?.close();
    _dataEpisodes = signature;
    final client = _client;
    return _data = DataTabCubit(
      loadForm: (episodeId) => client.form(patientId, episodeId: episodeId),
      saveAnswers: (items) => client.saveAnswers(patientId, items),
      onSaved: (_) => unawaited(file.refresh()),
      track: (event, props) => unawaited(AppAnalytics.track(event, props)),
      canSeeIdentity: o.isOwner,
      recordsApi: _RecordsApi(client, patientId),
      episodes: episodes,
      activeClassifications: {
        for (final e in o.episodes)
          if (e.isOpen) ...[?e.classificationKey, ?e.stageKey],
      },
    )..load();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PatientFileCubit(
        widget.repository ?? sl<PatientFileRepository>(),
        patientId,
      )..load(),
      child: Builder(
        builder: (context) => PatientFileScreen(
          episodeTabKey: 'data',
          onOpenEpisode: (_) => _dataOf(context)?.setFilter(DataFilter.all),
          onFillMissing: (_) =>
              _dataOf(context)?.setFilter(DataFilter.missing),
          onFollowUp: () => _dataOf(context)?.setFilter(DataFilter.missing),
          onReview: (episode) => _review(context, episode),
          onAddStudy: _centers == null ? null : (o) => _addStudy(context, o),
          notice: _centers == null ? null : AssistantBanner(api: _centers!),
          tabs: [
            PatientFileTab(
              key: 'data',
              label: context.tr('Data'),
              builder: (context) {
                final state = context.read<PatientFileCubit>().state;
                if (state is! PatientFileReady) return const SizedBox.shrink();
                return BlocProvider.value(
                  value: _dataFor(
                    state.overview,
                    context.read<PatientFileCubit>(),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) => DataTab(
                      canEdit: state.overview.canEdit,
                      wide: constraints.maxWidth >= 900,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  DataTabCubit? _dataOf(BuildContext context) {
    final file = context.read<PatientFileCubit>();
    final state = file.state;
    return state is PatientFileReady ? _dataFor(state.overview, file) : null;
  }

  /// Opens one section of the Data tab at a question (Review "Go to field",
  /// "Add missing" after submit).
  Future<void> _goToField(
    BuildContext context,
    NavigatorState navigator,
    String episodeId,
    String sectionId,
    String questionId, {
    bool canEdit = true,
  }) async {
    final data = _dataOf(context);
    if (data == null) return;
    final inEpisode = data.sectionOf(episodeId, sectionId);
    final patientLevel = data.state.patientLevelEpisodeId;
    final owner = (inEpisode == null || inEpisode.isPatientLevel) &&
            patientLevel != null
        ? patientLevel
        : episodeId;
    final section = data.sectionOf(owner, sectionId);
    final lang = context.currentLocale?.languageCode ?? 'en';
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => SectionFormPage(
          cubit: data,
          episodeId: owner,
          sectionId: sectionId,
          title: section?.nameFor(lang) ?? '',
          focusQuestionId: questionId,
          canEdit: canEdit,
        ),
      ),
    );
  }

  Future<void> _addStudy(BuildContext context, PatientOverview o) async {
    final cubit = context.read<PatientFileCubit>();
    final study = await showStudyTagSheet(
      context,
      api: _centers!,
      patientId: patientId,
      taggedIds: o.studyIds.toSet(),
    );
    if (study != null) await cubit.load();
  }

  Future<void> _review(BuildContext context, PatientEpisode episode) async {
    final client = _client;
    final cubit = context.read<PatientFileCubit>();
    final navigator = Navigator.of(context);
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (reviewContext) => ReviewScreen(
          load: () => client.review(patientId, episodeId: episode.id),
          onGoToField: (sectionId, questionId) => _goToField(
            context,
            navigator,
            episode.id,
            sectionId,
            questionId,
          ),
          onSubmit: ({required withMissing}) async {
            await client.submitEpisode(patientId, episode.id);
            final CompletenessReport report = await client
                .completeness(patientId, episodeId: episode.id)
                .catchError(
                  (Object _) => const CompletenessReport(percent: 100),
                );
            await navigator.pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => SubmitSummaryScreen(
                  report: report,
                  // The episode is locked now: read-only, except
                  // patient-level sections.
                  onAddMissing: (sectionId, questionId) => _goToField(
                    context,
                    navigator,
                    episode.id,
                    sectionId,
                    questionId,
                    canEdit: false,
                  ),
                  onDone: () => navigator.pop(),
                ),
              ),
            );
          },
        ),
      ),
    );
    await cubit.load();
  }
}

/// Event records over the v4 API for one patient.
class _RecordsApi implements EventRecordsApi {
  _RecordsApi(this._api, this._patientId);

  final PatientApiV4 _api;
  final String _patientId;

  @override
  Future<List<EventRecord>> records(String episodeId, String sectionId) =>
      _api.instances(_patientId, episodeId, sectionId);

  @override
  Future<EventRecord?> addRecord(
    String episodeId,
    String sectionId,
    DateTime occurredAt,
  ) => _api.addInstance(_patientId, episodeId, sectionId, occurredAt);

  @override
  Future<void> updateRecord(String recordId, DateTime occurredAt) =>
      _api.updateInstance(_patientId, recordId, occurredAt);

  @override
  Future<void> deleteRecord(String recordId) =>
      _api.deleteInstance(_patientId, recordId);

  @override
  Future<AnswersSaveResult> saveAnswers(List<Map<String, dynamic>> items) =>
      _api.saveAnswers(_patientId, items);
}
