import 'package:dio/dio.dart';
import 'package:egy_akin/app/services/dio_factory.dart';
import 'package:egy_akin/features/all_doctors_patients/data/export_status_api.dart';
import 'package:egy_akin/features/all_doctors_patients/data/models/export_patients_model_response.dart';
import 'package:flutter_test/flutter_test.dart';

class _Factory implements DioFactory {
  _Factory(this.answers);

  /// One answer per poll, in order (a Map, or an int for an error status).
  final List<Object> answers;
  final urls = <String>[];

  @override
  Future<Dio> getDio() async {
    final dio = Dio();
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          urls.add(options.uri.path);
          final a = answers.removeAt(0);
          if (a is int) {
            handler.reject(
              DioException(
                requestOptions: options,
                response: Response(
                  requestOptions: options,
                  statusCode: a,
                  data: {'value': false, 'message': 'Export not found'},
                ),
              ),
            );
          } else {
            handler.resolve(
              Response(requestOptions: options, statusCode: 200, data: a),
            );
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
  DioExportStatusApi api(_Factory f) => DioExportStatusApi(
        f,
        sleep: (_) async {},
      );

  test('polls until the file is ready', () async {
    final f = _Factory([
      {'status': 'queued'},
      {'status': 'processing'},
      {
        'status': 'completed',
        'file_url': 'https://egyakin.test/f.xlsx',
        'patient_count': 200,
      },
    ]);
    final r = await api(f).wait('abc', patientCount: 200);
    expect(r, isA<ExportPatientsModelResponse>());
    expect(r.fileUrl, 'https://egyakin.test/f.xlsx');
    expect(f.urls, everyElement(endsWith('/exportFilteredPatients/abc')));
    expect(f.urls, hasLength(3));
  });

  test('a failed export throws with the server message', () async {
    final f = _Factory([
      {'status': 'failed', 'message': 'Export failed'},
    ]);
    expect(
      api(f).wait('abc'),
      throwsA(
        isA<ExportFailedException>().having(
          (e) => e.message,
          'message',
          'Export failed',
        ),
      ),
    );
  });

  test('an unknown export (404) throws', () async {
    final f = _Factory([404]);
    expect(api(f).wait('abc'), throwsA(isA<ExportFailedException>()));
  });

  test('gives up after the wait runs out', () async {
    final f = _Factory([
      for (var i = 0; i < 50; i++) {'status': 'queued'}
    ]);
    final a = DioExportStatusApi(
      f,
      every: const Duration(seconds: 1),
      giveUpAfter: const Duration(seconds: 3),
      sleep: (_) async {},
    );
    await expectLater(a.wait('abc'), throwsA(isA<ExportFailedException>()));
    expect(f.urls.length, 4);
  });

  test('model reads export_id from the 202 answer', () {
    final r = ExportPatientsModelResponse.fromJson({
      'value': true,
      'export_id': 'x1',
      'status': 'queued',
      'patient_count': 300,
    });
    expect(r.exportId, 'x1');
    expect(r.fileUrl, isNull);
  });
}
