import 'package:egy_akin/features/v4_completeness/domain/completeness.dart';
import 'package:egy_akin/features/v4_completeness/presentation/pages/review_screen.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_v4.dart';

import '../../../exports.dart';
import '../data/patient_file_repository.dart';
import '../domain/patient_overview.dart';
import 'patient_file_cubit.dart';
import 'patient_file_screen.dart';

/// The v4 patient file as opened from the app (`patient_api_version` 4).
/// Until the Data tab (P2-F3) lands, sections open in today's section
/// screens ([openSections]).
class V4PatientFilePage extends StatelessWidget {
  const V4PatientFilePage({
    super.key,
    required this.patientId,
    required this.openSections,
    this.repository,
    this.api,
  });

  final String patientId;
  final VoidCallback openSections;
  final PatientFileRepository? repository;
  final PatientApiV4? api;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          PatientFileCubit(repository ?? sl<PatientFileRepository>(), patientId)
            ..load(),
      child: Builder(
        builder: (context) => PatientFileScreen(
          onOpenEpisode: (_) => openSections(),
          onFillMissing: (_) => openSections(),
          onFollowUp: openSections,
          onReview: (episode) => _review(context, episode),
        ),
      ),
    );
  }

  Future<void> _review(BuildContext context, PatientEpisode episode) async {
    final client = api ?? sl<PatientApiV4>();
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
