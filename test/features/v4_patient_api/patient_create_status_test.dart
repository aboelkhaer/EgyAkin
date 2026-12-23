import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:egy_akin/app/services/dio_factory.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_v4.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers every call with [status] and the create fixture.
class _Factory implements DioFactory {
  _Factory(this.status);

  final int status;
  RequestOptions? request;

  @override
  Future<Dio> getDio() async => Dio()
    ..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          request = options;
          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              statusCode: status,
              data: jsonDecode(
                File(
                  'test/fixtures/api/v4/contract/patients-create.json',
                ).readAsStringSync(),
              ),
            ),
          );
        },
      ),
    );

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  for (final (status, existed) in [(201, false), (200, true)]) {
    test('create answered $status: existed is $existed', () async {
      final factory = _Factory(status);
      final created = await PatientApiV4(factory).create({'client_id': 'a1'});
      expect(created.file.id, '45');
      expect(created.existed, existed);
      expect(factory.request!.data, {'client_id': 'a1'});
    });
  }
}
