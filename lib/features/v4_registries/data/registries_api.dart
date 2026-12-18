import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../domain/registry_models.dart';

/// My registries and registry suggestions (P3-L1).
abstract class RegistriesApi {
  Future<List<MyRegistry>> mine();
  Future<List<RegistrySuggestion>> suggestions(String patientId);

  /// Accepts the given suggestion rows (one, or a whole group). Returns
  /// the pending list after it (an accept may add new ones), or null when
  /// the server didn't send it.
  Future<List<RegistrySuggestion>?> accept(String patientId, List<String> ids);
  Future<List<RegistrySuggestion>?> dismiss(String patientId, List<String> ids);
}

/// [RegistriesApi] over the v4 API. Throws [PatientApiException].
class DioRegistriesApi implements RegistriesApi {
  DioRegistriesApi(this._dioFactory);

  final DioFactory _dioFactory;

  static String get _base => '${ApiEndPoint.baseUrl}/api/v4';

  Future<dynamic> _send(String method, String path, {Object? body}) async {
    final dio = await _dioFactory.getDio();
    try {
      final response = await dio.request<dynamic>(
        '$_base$path',
        data: body,
        options: Options(method: method),
      );
      return response.data;
    } on DioException catch (e) {
      throw PatientApiException.fromDio(e);
    }
  }

  @override
  Future<List<MyRegistry>> mine() async =>
      MyRegistry.listFromResponse(await _send('GET', '/registries/mine'));

  @override
  Future<List<RegistrySuggestion>> suggestions(String patientId) async =>
      RegistrySuggestion.listFromResponse(
        await _send('GET', '/patients/$patientId/suggestions'),
      );

  @override
  Future<List<RegistrySuggestion>?> accept(
    String patientId,
    List<String> ids,
  ) async => RegistrySuggestion.pendingFromResponse(
    await _send(
      'POST',
      '/patients/$patientId/suggestions/accept',
      body: {'ids': ids},
    ),
  );

  @override
  Future<List<RegistrySuggestion>?> dismiss(
    String patientId,
    List<String> ids,
  ) async => RegistrySuggestion.pendingFromResponse(
    await _send(
      'POST',
      '/patients/$patientId/suggestions/dismiss',
      body: {'ids': ids},
    ),
  );
}
