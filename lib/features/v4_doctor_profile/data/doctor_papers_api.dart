import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import 'doctor_papers_models.dart';

/// My own papers: found on PubMed and confirmed, or typed by hand. Every save
/// answers my whole list. Throws [PatientApiException].
abstract class DoctorPapersApi {
  Future<MyPapers> mine();

  /// Papers on PubMed that may be mine. Saves nothing, and can take several
  /// seconds. An empty affiliation searches everywhere.
  Future<PaperSearchResult> search(PaperSearchTerms terms);

  /// Adds the PubMed papers I say are mine.
  Future<MyPapers> confirm(List<int> pmids);

  /// Adds a paper typed by hand, or replaces the one with [id].
  Future<MyPapers> save(PaperDraft draft, {int? id});

  Future<MyPapers> delete(int id);
}

class DioDoctorPapersApi implements DoctorPapersApi {
  DioDoctorPapersApi(this._dioFactory);

  final DioFactory _dioFactory;

  static String get _base => '${ApiEndPoint.baseUrl}/api/v4/me/papers';

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, Object?>? query,
  }) async {
    final dio = await _dioFactory.getDio();
    try {
      final response = await dio.request<dynamic>(
        '$_base$path',
        data: body,
        queryParameters: query,
        options: Options(method: method),
      );
      return response.data;
    } on DioException catch (e) {
      throw PatientApiException.fromDio(e);
    }
  }

  static T _found<T extends Object>(T? value) =>
      value ?? (throw const PatientApiException(PatientApiFailure.failed));

  Future<MyPapers> _papers(String method, String path, {Object? body}) async =>
      _found(MyPapers.fromResponse(await _send(method, path, body: body)));

  @override
  Future<MyPapers> mine() => _papers('GET', '');

  @override
  Future<PaperSearchResult> search(PaperSearchTerms terms) async => _found(
    PaperSearchResult.fromResponse(
      await _send(
        'GET',
        '/search',
        query: {
          'by': terms.by.name,
          if (terms.by == PaperSearchBy.name) ...{
            'name': terms.name?.trim() ?? '',
            'affiliation': terms.affiliation?.trim() ?? '',
          },
        },
      ),
    ),
  );

  @override
  Future<MyPapers> confirm(List<int> pmids) =>
      _papers('POST', '/confirm', body: {'pmids': pmids});

  @override
  Future<MyPapers> save(PaperDraft draft, {int? id}) => id == null
      ? _papers('POST', '', body: draft.toBody())
      : _papers('PUT', '/$id', body: draft.toBody());

  @override
  Future<MyPapers> delete(int id) => _papers('DELETE', '/$id');
}
