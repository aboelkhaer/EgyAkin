
import 'package:dio/dio.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_v4.dart';
import 'package:egy_akin/features/v4_patient_api/send_ids.dart';
import 'package:flutter_test/flutter_test.dart';

/// Keeps the bodies; the first [failures] of them get no answer.
class _Adapter implements HttpClientAdapter {
  _Adapter(this.failures);

  int failures;
  final ids = <Object?>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    ids.add((options.data as Map)['client_id']);
    if (failures-- > 0) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.receiveTimeout,
      );
    }
    return ResponseBody.fromString(
      '{"value": true, "data": {"id": 9}}',
      200,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _Factory implements DioFactory {
  _Factory(this.dio);

  final Dio dio;

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<Dio>.value(dio);
}

void main() {
  group('SendIds', () {
    test('a second try has the same id; other content and the next press '
        'have their own', () async {
      final ids = SendIds();
      final sent = <String>[];
      Future<void> send(Object content, {bool fails = false}) async {
        try {
          await ids.send('/a', content, (id) async {
            sent.add(id);
            if (fails) throw Exception('no answer');
          });
        } catch (_) {
          // Tried again below.
        }
      }

      await send({'value': '2'}, fails: true);
      await send({'value': '3'}, fails: true);
      await send({'value': '2'});
      await send({'value': '2'});
      expect(sent[2], sent[0]);
      expect(sent[1], isNot(sent[0]));
      expect(sent[3], isNot(sent[0]));
    });

    test('an old try is forgotten', () async {
      var now = DateTime(2027, 1, 1, 10);
      final ids = SendIds(now: () => now);
      final sent = <String>[];
      Future<void> fail() => ids
          .send('/a', null, (id) async {
            sent.add(id);
            throw Exception('no answer');
          })
          .then((_) {}, onError: (_) {});
      await fail();
      now = now.add(const Duration(minutes: 50));
      await fail();
      now = now.add(const Duration(minutes: 20));
      await fail();
      expect(sent[1], sent[0]);
      expect(sent[2], isNot(sent[0]));
    });
  });

  test('a reading whose answer was lost is sent again with its id', () async {
    final adapter = _Adapter(1);
    final api = PatientApiV4(_Factory(Dio()..httpClientAdapter = adapter));
    const body = {'question_id': 71, 'value': '2.1'};
    await expectLater(
      api.addObservation('12', body),
      throwsA(isA<PatientApiException>()),
    );
    await api.addObservation('12', body);
    await api.addObservation('12', body);
    expect(adapter.ids, everyElement(isA<String>()));
    expect(adapter.ids[1], adapter.ids[0]);
    expect(adapter.ids[2], isNot(adapter.ids[0]));
  });
}
