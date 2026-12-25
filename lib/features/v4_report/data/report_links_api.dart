import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../domain/report_link.dart';

/// The report links of a patient, for the patient's own doctor only: anyone
/// else, an administrator too, gets `forbidden`. Throws [PatientApiException].
abstract class ReportLinksApi {
  /// Newest first.
  Future<List<ReportLink>> links(String patientId);

  /// The link no longer opens the report. Answers it as it is now.
  Future<ReportLink> stop(String patientId, int linkId);

  /// No link made so far opens the report. Answers all of them.
  Future<List<ReportLink>> stopAll(String patientId);
}

class DioReportLinksApi implements ReportLinksApi {
  DioReportLinksApi(this._dioFactory);

  final DioFactory _dioFactory;

  Future<Object?> _data(String method, String patientId, [int? linkId]) async {
    final dio = await _dioFactory.getDio();
    try {
      final response = await dio.request<dynamic>(
        '${ApiEndPoint.baseUrl}/api/v4/patients/$patientId/report/shares'
        '${linkId == null ? '' : '/$linkId'}',
        options: Options(method: method),
      );
      final body = response.data;
      return body is Map ? body['data'] : null;
    } on DioException catch (e) {
      throw PatientApiException.fromDio(e);
    }
  }

  @override
  Future<List<ReportLink>> links(String patientId) async =>
      _list(await _data('GET', patientId));

  @override
  Future<List<ReportLink>> stopAll(String patientId) async =>
      _list(await _data('DELETE', patientId));

  static List<ReportLink> _list(Object? data) {
    if (data is! List) {
      throw const PatientApiException(PatientApiFailure.failed);
    }
    return [for (final item in data) ?ReportLink.fromJson(item)];
  }

  @override
  Future<ReportLink> stop(String patientId, int linkId) async =>
      ReportLink.fromJson(await _data('DELETE', patientId, linkId)) ??
      (throw const PatientApiException(PatientApiFailure.failed));
}
