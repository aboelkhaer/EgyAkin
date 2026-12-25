import 'package:dio/dio.dart';

import '../../../../app/constants/api_end_point.dart';
import '../../../../app/services/dio_factory.dart';
import '../../../v4_patient_api/patient_api_exception.dart';
import '../models/get_search_model_response.dart';

/// The doses a doctor writes for themselves, and may suggest for every
/// doctor. Throws [PatientApiException].
abstract class OwnDosesApi {
  /// The dose as kept. `mine` is false when it went to the shared list, as a
  /// medical reviewer's does.
  Future<SearchDataForDosesModelResponse> add(DoseWords words);

  Future<SearchDataForDosesModelResponse> update(int id, DoseWords words);

  Future<SearchDataForDosesModelResponse> suggest(int id);

  Future<void> delete(int id);
}

/// What a doctor types of a dose.
typedef DoseWords = ({String title, String dose, String description});

class DioOwnDosesApi implements OwnDosesApi {
  DioOwnDosesApi(this._dioFactory);

  final DioFactory _dioFactory;

  Future<SearchDataForDosesModelResponse> _send(
    String method,
    String path, {
    DoseWords? words,
  }) async {
    final dio = await _dioFactory.getDio();
    try {
      final response = await dio.request<dynamic>(
        '${ApiEndPoint.baseUrl}/api/v4$path',
        data: words == null
            ? null
            : {
                'title': words.title,
                'dose': words.dose,
                'description': words.description,
              },
        options: Options(method: method),
      );
      final body = response.data;
      final data = body is Map ? body['data'] : null;
      return data is Map
          ? SearchDataForDosesModelResponse.fromJson(
              Map<String, dynamic>.from(data),
            )
          : const SearchDataForDosesModelResponse();
    } on DioException catch (e) {
      throw PatientApiException.fromDio(e);
    }
  }

  @override
  Future<SearchDataForDosesModelResponse> add(DoseWords words) =>
      _send('POST', '/dose', words: words);

  @override
  Future<SearchDataForDosesModelResponse> update(int id, DoseWords words) =>
      _send('PUT', '/my-doses/$id', words: words);

  @override
  Future<SearchDataForDosesModelResponse> suggest(int id) =>
      _send('POST', '/my-doses/$id/suggest');

  @override
  Future<void> delete(int id) => _send('DELETE', '/my-doses/$id');
}
