import 'package:dio/dio.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Adapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  String body = '{}';

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      body,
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
  late AppPreferences preferences;
  late Dio dio;
  late _Adapter adapter;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = AppPreferences(await SharedPreferences.getInstance());
    final factory = DioFactory(appPreferences: preferences);
    dio = await factory.getDio();
    expect(identical(await factory.getDio(), dio), isTrue);
    dio.httpClientAdapter = adapter = _Adapter();
  });

  test('the one client reads the session at each request', () async {
    await dio.get<dynamic>(ApiEndPoint.home);
    await preferences.setData(AppLocalStrings.keyToken, 'first');
    await dio.get<dynamic>(ApiEndPoint.home);
    await preferences.setData(AppLocalStrings.keyToken, 'second');
    await dio.get<dynamic>(ApiEndPoint.home);
    await preferences.removeData(AppLocalStrings.keyToken);
    await dio.get<dynamic>(ApiEndPoint.home);

    expect(adapter.requests.map((r) => r.headers['authorization']), [
      null,
      'Bearer first',
      'Bearer second',
      null,
    ]);
    expect(
      adapter.requests.first.headers.containsKey('authorization'),
      isFalse,
    );
  });

  test('an empty answer for one consultation is "not found"', () async {
    adapter.body = '[]';
    Object? problem;
    try {
      await dio.get<dynamic>('${ApiEndPoint.createConsultation}/12');
    } catch (error) {
      problem = error;
    }
    final failure = ErrorHandler.handle(problem).failure;
    expect(failure.code, 404);
    expect(failure.message, AppStrings.notFoundError);

    // An empty list where a list is expected stays an answer.
    final sent = await dio.get<dynamic>(
      '${ApiEndPoint.createConsultation}/sent',
    );
    expect(sent.data, isEmpty);
  });

  test('permissions that are gone or unreadable grant nothing', () async {
    await sl.reset();
    addTearDown(sl.reset);
    addTearDown(PermissionHelper.clearCache);
    sl.registerSingleton<AppPreferences>(preferences);
    final some = AppPermissions.values.first;

    PermissionHelper.setGrantedForTest({some});
    await PermissionHelper.refreshPermissions();
    expect(PermissionHelper.canPermission(some), isFalse);

    await preferences.setData(AppLocalStrings.permissions, 'not a list');
    PermissionHelper.setGrantedForTest({some});
    await PermissionHelper.refreshPermissions();
    expect(PermissionHelper.canPermission(some), isFalse);
  });
}
