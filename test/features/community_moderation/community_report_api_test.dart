import 'package:dio/dio.dart';
import 'package:egy_akin/app/services/dio_factory.dart';
import 'package:egy_akin/features/community_moderation/data/community_report_api.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers every call with [status] and [body], and keeps the request.
class _Factory implements DioFactory {
  _Factory(this.status, this.body);

  final int status;
  final Object body;
  RequestOptions? request;

  @override
  Future<Dio> getDio() async {
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          request = options;
          final response = Response<dynamic>(
            requestOptions: options,
            statusCode: status,
            data: body,
          );
          if (status >= 400) {
            handler.reject(
              DioException(requestOptions: options, response: response),
            );
          } else {
            handler.resolve(response);
          }
        },
      ),
    );
    return dio;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('reasons keep the server order and note_required', () async {
    final factory = _Factory(200, {
      'value': true,
      'data': [
        {'key': 'spam', 'label': 'Spam', 'note_required': false},
        {'key': 'other', 'label': 'Something else', 'note_required': true},
      ],
    });
    final reasons = await DioCommunityReportApi(factory).reasons();
    expect(factory.request!.uri.path, '/api/v4/community/report-reasons');
    expect(reasons.map((r) => r.key), ['spam', 'other']);
    expect(reasons.map((r) => r.noteRequired), [false, true]);
  });

  test('a report sends the contract body and returns the message', () async {
    final factory = _Factory(201, {
      'value': true,
      'message': 'Thank you. Our team will review your report.',
      'data': {'id': 12, 'already_reported': false},
    });
    final message = await DioCommunityReportApi(factory).report(
      type: ReportItemType.comment,
      id: 340,
      reason: 'other',
      note: '  wrong dose  ',
    );
    expect(message, 'Thank you. Our team will review your report.');
    expect(factory.request!.method, 'POST');
    expect(factory.request!.uri.path, '/api/v4/community/reports');
    expect(factory.request!.data, {
      'type': 'comment',
      'id': 340,
      'reason': 'other',
      'note': 'wrong dose',
    });
  });

  test('an empty note is left out', () async {
    final factory = _Factory(200, {'value': true, 'message': 'ok'});
    await DioCommunityReportApi(
      factory,
    ).report(type: ReportItemType.post, id: 1, reason: 'spam', note: ' ');
    expect(factory.request!.data, {'type': 'post', 'id': 1, 'reason': 'spam'});
  });

  for (final (status, failure) in [
    (404, PatientApiFailure.notFound),
    (422, PatientApiFailure.invalid),
    (429, PatientApiFailure.throttled),
  ]) {
    test('$status keeps the server message', () async {
      final factory = _Factory(status, {'value': false, 'message': 'No'});
      await expectLater(
        DioCommunityReportApi(
          factory,
        ).report(type: ReportItemType.post, id: 1, reason: 'spam'),
        throwsA(
          isA<PatientApiException>()
              .having((e) => e.failure, 'failure', failure)
              .having((e) => e.message, 'message', 'No'),
        ),
      );
    });
  }
}
