import 'package:dio/dio.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat/data/models/chat_api_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Adapter implements HttpClientAdapter {
  RequestOptions? last;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    return ResponseBody.fromString(
      '{}',
      200,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late Dio dio;
  late _Adapter adapter;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = AppPreferences(await SharedPreferences.getInstance());
    dio = await DioFactory(appPreferences: prefs).getDio();
    adapter = _Adapter();
    dio.httpClientAdapter = adapter;
  });

  Future<int> seconds(String method, String path, {Object? data}) async {
    await dio.request<dynamic>(
      path,
      data: data,
      options: Options(method: method),
    );
    return adapter.last!.receiveTimeout!.inSeconds;
  }

  test('a read is given up on after 30 seconds, a save after 60', () async {
    expect(await seconds('GET', ApiEndPoint.home), 30);
    expect(adapter.last!.sendTimeout, isNull);
    expect(await seconds('GET', '${ApiEndPoint.chatConversations}/5'), 30);
    expect(await seconds('POST', ApiEndPoint.addPatientForFirstTime), 60);
    expect(await seconds('PUT', '/api/v4/consultations/5', data: {}), 60);
    expect(adapter.last!.sendTimeout, const Duration(seconds: 60));
  });

  test('what takes the server long keeps its five minutes', () async {
    for (final (method, path) in [
      ('POST', '${ApiEndPoint.sendAIConsultationRequest}/7'),
      ('POST', ApiEndPoint.processSection),
      ('POST', '/api/v4/patients/7/ai-draft'),
      ('GET', '${ApiEndPoint.downloadPatientReport}/7'),
      ('POST', ApiEndPoint.exportFilteredPatients),
      ('GET', '/api/v4/patients/7/report'),
      ('POST', '/api/v4/patients/7/report/share'),
      ('POST', '/api/v4/research/me/export'),
      ('POST', '/api/v4/certificates'),
      ('GET', '/api/v4/me/papers/search'),
    ]) {
      expect(await seconds(method, path), 300, reason: '$method $path');
    }
    expect(
      await seconds('GET', '${ApiEndPoint.getAIConsultationHistory}/7'),
      30,
    );
    expect(await seconds('POST', '/api/v4/community/reports'), 60);
  });

  test('files get five minutes, a form without files does not', () async {
    final message = FormData.fromMap({'content': 'Hello'});
    expect(await seconds('POST', '/api/v4/chat/x', data: message), 60);

    final photo = FormData.fromMap({
      'images[]': MultipartFile.fromBytes([1, 2, 3], filename: 'a.jpg'),
    });
    expect(await seconds('POST', '/api/v4/chat/x', data: photo), 300);
    expect(adapter.last!.sendTimeout, const Duration(seconds: 300));
  });

  test('a limit the call sets itself is kept', () async {
    await dio.get<dynamic>(
      ApiEndPoint.home,
      options: Options(receiveTimeout: const Duration(seconds: 5)),
    );
    expect(adapter.last!.receiveTimeout, const Duration(seconds: 5));
  });

  group('the app\'s own id goes with', () {
    test('a chat message', () async {
      await ApiServices(dio)
          .sendChatMessage(5, 'group', 'Hi', null, null, [], [], [], [],
              'local_1', null)
          .catchError((_) => const ChatMessageEnvelopeModelResponse());
      final form = adapter.last!.data as FormData;
      expect(Map.fromEntries(form.fields)['client_id'], 'local_1');
    });

    test('a consultation reply', () async {
      await ApiServices(dio).addConsultationReply('5', 'Yes', clientId: 'r1');
      expect(adapter.last!.data, {'reply': 'Yes', 'client_id': 'r1'});
      await ApiServices(dio).addConsultationReply('5', 'Yes');
      expect(adapter.last!.data, {'reply': 'Yes'});
    });
  });

  test('search inside one chat asks for that chat only', () async {
    await ApiServices(dio).searchChatMessages('ab', 1, 40, conversationId: 9);
    expect(adapter.last!.queryParameters['conversation_id'], 9);
    await ApiServices(dio).searchChatMessages('ab', 1, 40);
    expect(
      adapter.last!.queryParameters.containsKey('conversation_id'),
      isFalse,
    );
  });
}
