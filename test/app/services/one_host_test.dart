import 'package:dio/dio.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Adapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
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
  test('the generated client and the v4 calls use the same host', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = AppPreferences(await SharedPreferences.getInstance());
    final dio = await DioFactory(appPreferences: prefs).getDio();
    final adapter = _Adapter();
    dio.httpClientAdapter = adapter;

    // The generated client has production written in it; a test is no
    // release build.
    expect(ApiEndPoint.baseUrl, 'https://test.egyakin.com');
    await ApiServices(dio).sendFCMToken('x');
    await ApiServices(dio, baseUrl: 'https://api.egyakin.com').signOut();
    await dio.get<dynamic>(ApiEndPoint.home);
    await dio.get<dynamic>('/api/v4/ping');

    expect(adapter.requests.map((r) => '${r.uri}'), [
      'https://test.egyakin.com/api/v4/storeFCM',
      'https://test.egyakin.com/api/v4/logout',
      ApiEndPoint.home,
      'https://test.egyakin.com/api/v4/ping',
    ]);
    expect(
      adapter.requests.map((r) => r.connectTimeout),
      everyElement(const Duration(seconds: 20)),
    );
  });
}
