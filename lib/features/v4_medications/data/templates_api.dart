import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../../v4_patient_api/send_ids.dart';
import '../domain/medication_models.dart';
import '../domain/treatment_template.dart';

/// What to do with the rows that are in the discharge list already.
enum AlreadyListed { skip, add }

/// Discharge templates (Phase 4 task 25). Throws [PatientApiException].
abstract class TemplatesApi {
  /// Shared and mine.
  Future<List<TreatmentTemplate>> templates();

  Future<TreatmentTemplate?> create({
    required String name,
    required List<Map<String, dynamic>> items,
    bool includeNote = false,
    String? patientId,
  });

  Future<TreatmentTemplate?> update(
    String id, {
    required String name,
    required List<Map<String, dynamic>> items,
  });

  Future<void> delete(String id);

  /// Adds the template's rows to the patient's discharge medicines. When some
  /// are there already the server asks first (409, [medicineAlreadyListed]):
  /// [alreadyListed] is the answer.
  Future<List<Medication>> apply(
    String patientId,
    String templateId, {
    AlreadyListed? alreadyListed,
  });
}

class DioTemplatesApi implements TemplatesApi {
  DioTemplatesApi(this._dioFactory);

  final DioFactory _dioFactory;
  final _ids = SendIds();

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
  Future<List<TreatmentTemplate>> templates() async =>
      TreatmentTemplate.listFromResponse(
        await _send('GET', '/treatment-templates'),
      );

  @override
  Future<TreatmentTemplate?> create({
    required String name,
    required List<Map<String, dynamic>> items,
    bool includeNote = false,
    String? patientId,
  }) async {
    final body = {
      'name': name.trim(),
      'items': items,
      'include_note': includeNote,
      'patient_id': ?patientId,
    };
    return TreatmentTemplate.fromResponse(
      await _ids.send(
        '',
        body,
        (id) => _send(
          'POST',
          '/treatment-templates',
          body: {...body, 'client_id': id},
        ),
      ),
    );
  }

  @override
  Future<TreatmentTemplate?> update(
    String id, {
    required String name,
    required List<Map<String, dynamic>> items,
  }) async => TreatmentTemplate.fromResponse(
    await _send(
      'PUT',
      '/treatment-templates/$id',
      body: {'name': name.trim(), 'items': items},
    ),
  );

  @override
  Future<void> delete(String id) => _send('DELETE', '/treatment-templates/$id');

  @override
  Future<List<Medication>> apply(
    String patientId,
    String templateId, {
    AlreadyListed? alreadyListed,
  }) async {
    final path = '/patients/$patientId/treatment-templates/$templateId/apply';
    return Medication.listFromResponse(
      await _ids.send(
        path,
        null,
        (id) => _send(
          'POST',
          path,
          body: {'already_listed': ?alreadyListed?.name, 'client_id': id},
        ),
      ),
    );
  }
}
