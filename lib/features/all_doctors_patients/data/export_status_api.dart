import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import 'models/export_patients_model_response.dart';

/// How a queued patients export (`202` + `export_id`) is finished: poll
/// `GET exportFilteredPatients/{id}` until the file is ready (RP-3).
abstract class ExportStatusApi {
  /// The file of a queued export; [ExportPatientsModelResponse.fileUrl] is
  /// set once it is ready. Throws [ExportFailedException] when the server
  /// gave up or the wait ran out.
  Future<ExportPatientsModelResponse> wait(
    String exportId, {
    int? patientCount,
  });
}

class ExportFailedException implements Exception {
  const ExportFailedException([this.message]);

  final String? message;

  @override
  String toString() => message ?? 'Export failed';
}

class DioExportStatusApi implements ExportStatusApi {
  DioExportStatusApi(
    this._dioFactory, {
    this.every = const Duration(seconds: 2),
    this.giveUpAfter = const Duration(minutes: 10),
    Future<void> Function(Duration)? sleep,
  }) : _sleep = sleep ?? Future<void>.delayed;

  final DioFactory _dioFactory;
  final Duration every;
  final Duration giveUpAfter;
  final Future<void> Function(Duration) _sleep;

  @override
  Future<ExportPatientsModelResponse> wait(
    String exportId, {
    int? patientCount,
  }) async {
    final dio = await _dioFactory.getDio();
    var waited = Duration.zero;
    while (waited <= giveUpAfter) {
      final Response<dynamic> response;
      try {
        response = await dio.get<dynamic>(
          '${ApiEndPoint.exportFilteredPatients}/$exportId',
        );
      } on DioException catch (e) {
        final data = e.response?.data;
        throw ExportFailedException(
          data is Map ? '${data['message'] ?? ''}'.trim() : null,
        );
      }
      final body = response.data;
      final map = body is Map ? body : const {};
      switch ('${map['status']}') {
        case 'completed':
          final url = '${map['file_url'] ?? ''}';
          if (url.isEmpty) throw const ExportFailedException();
          return ExportPatientsModelResponse(
            message: map['message'] as String?,
            fileUrl: url,
            patientCount:
                (map['patient_count'] as num?)?.toInt() ?? patientCount,
          );
        case 'failed':
          throw ExportFailedException(
            '${map['message'] ?? ''}'.trim().isEmpty
                ? null
                : '${map['message']}',
          );
      }
      await _sleep(every);
      waited += every;
    }
    throw const ExportFailedException();
  }
}
