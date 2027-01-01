import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../v4_completeness/domain/completeness.dart' show ReviewWarning;
import '../../v4_patient_api/patient_api_exception.dart';
import '../../v4_patient_api/send_ids.dart';
import '../domain/medication_models.dart';

/// Medicines of one patient and the drug directory (P4-L2, P4-L3).
abstract class MedicationsApi {
  Future<MedicationList> medications(String patientId);
  Future<Medication?> add(String patientId, MedicationDraft draft);
  Future<Medication?> update(
    String patientId,
    String medicationId,
    Map<String, dynamic> body,
  );

  /// Takes off a medicine added by mistake; the list keeps its trace.
  Future<void> delete(String patientId, String medicationId);

  /// Starts [ids] today in the list [to] as well.
  Future<CopiedMedicines> copy(
    String patientId,
    List<String> ids,
    MedicationSetting to,
  );
  Future<MedicationOptions> options();

  /// What the rules would say about [draft] on this patient's list, worst
  /// first. Nothing is saved.
  Future<List<ReviewWarning>> check(
    String patientId,
    MedicationDraft draft, {
    String? medicationId,
  });

  Future<DrugSearchResult> searchDrugs(String search, {int page = 1});
  Future<DrugCardData> drugCard(String genericId, {String? patientId});

  /// `POST v4/drugs`: a doctor's drug, pending review.
  Future<DrugProduct?> addDrug(Map<String, dynamic> body);
}

/// [MedicationsApi] over the v4 API. Throws [PatientApiException].
class DioMedicationsApi implements MedicationsApi {
  DioMedicationsApi(this._dioFactory);

  final DioFactory _dioFactory;
  final _ids = SendIds();

  static String get _base => '${ApiEndPoint.baseUrl}/api/v4';

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? query,
    Object? body,
  }) async {
    final dio = await _dioFactory.getDio();
    try {
      final response = await dio.request<dynamic>(
        '$_base$path',
        queryParameters: query,
        data: body,
        options: Options(method: method),
      );
      return response.data;
    } on DioException catch (e) {
      throw PatientApiException.fromDio(e);
    }
  }

  @override
  Future<MedicationList> medications(String patientId) async =>
      MedicationList.fromResponse(
        await _send('GET', '/patients/$patientId/medications'),
      );

  @override
  Future<Medication?> add(String patientId, MedicationDraft draft) async =>
      Medication.fromResponse(
        await _ids.send(
          patientId,
          // "Add anyway" answers a question about the same medicine.
          draft.toJson()..remove('add_anyway'),
          (id) => _send(
            'POST',
            '/patients/$patientId/medications',
            body: {...draft.toJson(), 'client_id': id},
          ),
        ),
      );

  @override
  Future<Medication?> update(
    String patientId,
    String medicationId,
    Map<String, dynamic> body,
  ) async => Medication.fromResponse(
    await _send(
      'PUT',
      '/patients/$patientId/medications/$medicationId',
      body: body,
    ),
  );

  @override
  Future<void> delete(String patientId, String medicationId) =>
      _send('DELETE', '/patients/$patientId/medications/$medicationId');

  @override
  Future<CopiedMedicines> copy(
    String patientId,
    List<String> ids,
    MedicationSetting to,
  ) async {
    final path = '/patients/$patientId/medications/copy';
    final body = {
      'ids': [for (final id in ids) int.tryParse(id) ?? id],
      'setting': to.value,
    };
    return CopiedMedicines.fromResponse(
      await _ids.send(
        path,
        body,
        (id) => _send('POST', path, body: {...body, 'client_id': id}),
      ),
    );
  }

  @override
  Future<List<ReviewWarning>> check(
    String patientId,
    MedicationDraft draft, {
    String? medicationId,
  }) async {
    final body = await _send(
      'POST',
      '/patients/$patientId/medications/check',
      body: draft.toCheckJson(medicationId: medicationId),
    );
    final data = body is Map ? body['data'] : null;
    return data is List
        ? data.map(ReviewWarning.fromJson).whereType<ReviewWarning>().toList()
        : const [];
  }

  @override
  Future<MedicationOptions> options() async =>
      MedicationOptions.fromResponse(await _send('GET', '/medication-options'));

  @override
  Future<DrugSearchResult> searchDrugs(String search, {int page = 1}) async =>
      DrugSearchResult.fromResponse(
        await _send(
          'GET',
          '/drugs',
          query: {'search': search, 'page': page, 'per_page': 20},
        ),
      );

  @override
  Future<DrugCardData> drugCard(String genericId, {String? patientId}) async =>
      DrugCardData.fromResponse(
        await _send(
          'GET',
          '/drugs/generics/$genericId',
          query: {'patient_id': ?patientId},
        ),
      );

  @override
  Future<DrugProduct?> addDrug(Map<String, dynamic> body) async =>
      DrugProduct.fromResponse(await _send('POST', '/drugs', body: body));
}
