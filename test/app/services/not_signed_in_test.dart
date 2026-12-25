import 'package:dio/dio.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Answers 401 to every path except `/user/me`, which answers [me].
class _Adapter implements HttpClientAdapter {
  _Adapter(this.me);

  final int me;
  final paths = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    paths.add(options.uri.path);
    return ResponseBody.fromString(
      '{}',
      options.uri.path.endsWith('/user/me') ? me : 401,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<(List<String>, String?)> open(int me, {String token = 't'}) async {
    SharedPreferences.setMockInitialValues({
      if (token.isNotEmpty) AppLocalStrings.keyToken: token,
    });
    final prefs = AppPreferences(await SharedPreferences.getInstance());
    final dio = await DioFactory(appPreferences: prefs).getDio();
    final adapter = dio.httpClientAdapter = _Adapter(me);
    // Several parts of a page are refused together.
    await Future.wait([
      for (final part in ['a', 'b', 'c'])
        dio.get<dynamic>('/api/v4/$part').then((_) {}, onError: (_) {}),
    ]);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return (
      adapter.paths.where((p) => p.endsWith('/user/me')).toList(),
      await prefs.getString(AppLocalStrings.keyToken),
    );
  }

  test('a refused page asks once who is signed in, and stays when the '
      'session is fine', () async {
    final (asked, token) = await open(200);
    expect(asked, hasLength(1));
    expect(token, 't');
  });

  test('nobody signed in: nothing is asked', () async {
    expect((await open(401, token: '')).$1, isEmpty);
  });

  test('a session that has ended signs out', () async {
    final (asked, token) = await open(401);
    expect(asked, hasLength(1));
    expect(token ?? '', isEmpty);
  });
}
