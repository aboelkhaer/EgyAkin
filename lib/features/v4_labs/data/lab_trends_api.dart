import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../v4_form/domain/patient_calculations.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../domain/lab_trends.dart';

/// Labs & trends of one patient (P4-L4, P4-L5). Throws
/// [PatientApiException].
abstract class LabTrendsApi {
  Future<List<LabIndexItem>> labs(String patientId);
  Future<LabSeries> series(String patientId, String code, LabRange range);
  Future<List<OutOfRangeLab>> outOfRange(String patientId);
  Future<List<PatientCalculation>> calculations(String patientId);
}

class DioLabTrendsApi implements LabTrendsApi {
  DioLabTrendsApi(this._dioFactory);

  final DioFactory _dioFactory;

  static String get _base => '${ApiEndPoint.baseUrl}/api/v4';

  Future<dynamic> _get(String path, {Map<String, dynamic>? query}) async {
    final dio = await _dioFactory.getDio();
    try {
      final response = await dio.get<dynamic>(
        '$_base$path',
        queryParameters: query,
      );
      return response.data;
    } on DioException catch (e) {
      throw PatientApiException.fromDio(e);
    }
  }

  @override
  Future<List<LabIndexItem>> labs(String patientId) async =>
      LabIndexItem.listFromResponse(await _get('/patients/$patientId/labs'));

  @override
  Future<LabSeries> series(
    String patientId,
    String code,
    LabRange range,
  ) async => LabSeries.fromResponse(
    await _get(
      '/patients/$patientId/labs/${Uri.encodeComponent(code)}',
      query: {'range': range.query},
    ),
    code: code,
  );

  @override
  Future<List<OutOfRangeLab>> outOfRange(String patientId) async =>
      OutOfRangeLab.listFromResponse(
        await _get('/patients/$patientId/labs/out-of-range'),
      );

  @override
  Future<List<PatientCalculation>> calculations(String patientId) async =>
      PatientCalculation.listFromResponse(
        await _get('/patients/$patientId/calculations'),
      );
}
