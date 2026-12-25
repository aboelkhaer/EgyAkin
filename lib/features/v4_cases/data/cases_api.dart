import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import 'case_models.dart';

/// Discussing a case without its patient's identity, and the case of the
/// week. Both answer [PatientApiFailure.notFound] while they are switched
/// off on the server. Throws [PatientApiException].
abstract class CasesApi {
  /// The card as readers would see it. Posts nothing.
  Future<CaseCardPreview> preview(String patientId, CaseCardChoice choice);

  /// Posts [text] with the card of [choice]; answers the new post's id. A
  /// text that may identify the patient fails with [identifyingText].
  Future<int> post(String patientId, CaseCardChoice choice, String text);

  /// Null in a week without a case.
  Future<WeekCase?> weekCase();

  Future<WeekCasePage> pastCases(int page);

  Future<List<WeekRequest>> requests();

  /// Agrees to show my case, or refuses it or takes it back.
  Future<WeekRequest> answerRequest(int id, {required bool agree});

  /// Votes for [optionId], or takes the vote back when [voted] is false.
  /// Answers the choice that is mine now, as the server has it.
  Future<int?> vote(int pollId, int optionId, {required bool voted});

  static const identifyingText = 'identifying_text';
}

class DioCasesApi implements CasesApi {
  DioCasesApi(this._dioFactory);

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

  static T _found<T extends Object>(T? value) =>
      value ?? (throw const PatientApiException(PatientApiFailure.failed));

  static dynamic _data(dynamic body) => body is Map ? body['data'] : null;

  @override
  Future<CaseCardPreview> preview(
    String patientId,
    CaseCardChoice choice,
  ) async => _found(
    CaseCardPreview.fromResponse(
      await _send(
        'POST',
        '/patients/$patientId/case-card/preview',
        body: choice.toBody(),
      ),
    ),
  );

  @override
  Future<int> post(String patientId, CaseCardChoice choice, String text) async {
    final data = _data(
      await _send(
        'POST',
        '/patients/$patientId/case-card',
        body: {
          ...choice.toBody(),
          'content': text,
          'confirm_no_identifiers': true,
        },
      ),
    );
    return _found(data is Map ? int.tryParse('${data['post_id']}') : null);
  }

  @override
  Future<WeekCase?> weekCase() async =>
      WeekCase.fromJson(_data(await _send('GET', '/case-of-week')));

  @override
  Future<WeekCasePage> pastCases(int page) async => WeekCasePage.fromResponse(
    await _send('GET', '/case-of-week/archive?page=$page'),
  );

  @override
  Future<List<WeekRequest>> requests() async => WeekRequest.listFromResponse(
    await _send('GET', '/me/case-of-week/requests'),
  );

  @override
  Future<WeekRequest> answerRequest(int id, {required bool agree}) async =>
      _found(
        WeekRequest.fromJson(
          _data(
            await _send(
              'POST',
              '/me/case-of-week/$id/consent',
              body: {'consent': agree},
            ),
          ),
        ),
      );

  @override
  Future<int?> vote(int pollId, int optionId, {required bool voted}) async {
    final body = await _send(
      'POST',
      '/polls/$pollId/vote',
      body: {'option_id': optionId, 'voted': voted},
    );
    final poll = _data(body);
    final options = poll is Map ? poll['options'] : null;
    if (options is! List) return voted ? optionId : null;
    for (final o in options) {
      if (o is Map && o['is_voted'] == true) return int.tryParse('${o['id']}');
    }
    return null;
  }
}
