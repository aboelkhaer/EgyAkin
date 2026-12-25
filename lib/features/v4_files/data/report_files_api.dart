import 'dart:io';

import '../../v4_patient_api/patient_api_v4.dart';
import '../../v4_patient_file/domain/patient_summary.dart';

/// Adds one report to a "files" question of a patient, or takes it off. No
/// AI is involved. Throws `PatientApiException`.
abstract class ReportFilesApi {
  Future<PatientFileItem?> add(
    File file, {
    required String questionId,
    required String episodeId,
    void Function(int sent, int total)? onProgress,
  });

  Future<void> remove(
    String reference, {
    required String questionId,
    required String episodeId,
  });
}

class PatientReportFilesApi implements ReportFilesApi {
  PatientReportFilesApi(this._api, this._patientId);

  final PatientApiV4 _api;
  final String _patientId;

  @override
  Future<PatientFileItem?> add(
    File file, {
    required String questionId,
    required String episodeId,
    void Function(int sent, int total)? onProgress,
  }) => _api.addFile(
    _patientId,
    file,
    questionId: questionId,
    episodeId: episodeId,
    onProgress: onProgress,
  );

  @override
  Future<void> remove(
    String reference, {
    required String questionId,
    required String episodeId,
  }) => _api.removeFile(
    _patientId,
    reference,
    questionId: questionId,
    episodeId: episodeId,
  );
}
