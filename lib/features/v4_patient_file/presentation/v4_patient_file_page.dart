import 'package:egy_akin/features/v4_completeness/domain/completeness.dart';
import 'package:egy_akin/features/v4_completeness/presentation/pages/review_screen.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab_cubit.dart';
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
/// The Data tab (P2-F3) shows the v4 form; until saving lands (P2-F4),
/// "Fill missing" and episode rows still open today's section screens
/// ([openSections]).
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
  DataTabCubit _dataFor(PatientOverview o) {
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
          onOpenEpisode: (_) => openSections(),
          onFillMissing: (_) => openSections(),
          onFollowUp: openSections,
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
                  value: _dataFor(state.overview),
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
          onGoToField: (_, __) => openSections(),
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
                  onAddMissing: (_, __) => openSections(),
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
