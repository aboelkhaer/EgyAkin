import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:egy_akin/features/web_tools/app_link.dart';
import 'package:egy_akin/features/web_tools/data/web_tool_models.dart';
import 'package:egy_akin/features/web_tools/data/web_tools_repository.dart';
import 'package:egy_akin/features/web_tools/presentation/web_tool_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

dynamic _fixture(String name) =>
    jsonDecode(File('test/fixtures/api/v4/$name').readAsStringSync());

class _FakeRepository implements WebToolsRepository {
  _FakeRepository(this.results);

  /// Each requestCode call takes the next result: a code or a failure.
  final List<Object> results;
  int calls = 0;

  @override
  Future<WebToolCode> requestCode({
    String? tool,
    String? path,
    String? theme,
    String? locale,
  }) async {
    final next = results[calls++];
    if (next is WebToolFailure) throw WebToolException(next);
    return next as WebToolCode;
  }

  @override
  Future<List<SiteTool>> siteTools() async => const [];
}

WebToolCode _code(String c) => WebToolCode(
      url: 'https://test.egyakin.com/tools/enter?code=$c&inapp=1',
      tool: 'my-cases-due',
      titleEn: 'My cases due',
      titleAr: 'حالاتي المستحقة',
    );

void main() {
  group('contract fixtures', () {
    test('code response is read from data', () {
      final code = WebToolCode.fromResponse(_fixture('web-tools-code.json'))!;
      expect(code.url, contains('/tools/enter?code=abc123'));
      expect(code.tool, 'my-cases-due');
      expect(code.expiresIn, 60);
      expect(code.titleFor('ar'), 'حالاتي المستحقة');
      expect(code.titleFor('en'), 'My cases due');
    });

    test('site tools list with Arabic falling back to English', () {
      final tools = SiteTool.listFromResponse(_fixture('site-tools.json'));
      expect(tools.map((t) => t.key), ['my-cases-due', 'research-panel']);
      expect(tools.last.titleFor('ar'), 'Research');
      expect(tools.last.canOpen, isFalse);
    });

    test('a response without data is not a code', () {
      expect(WebToolCode.fromResponse({'value': false}), isNull);
    });
  });

  group('errors map to native messages', () {
    DioException http(int status) => DioException(
          requestOptions: RequestOptions(),
          response: Response(requestOptions: RequestOptions(), statusCode: status),
          type: DioExceptionType.badResponse,
        );

    test('status codes', () {
      expect(DioWebToolsRepository.failureForDioError(http(401)),
          WebToolFailure.signedOut);
      expect(DioWebToolsRepository.failureForDioError(http(403)),
          WebToolFailure.forbidden);
      expect(DioWebToolsRepository.failureForDioError(http(404)),
          WebToolFailure.notFound);
      expect(DioWebToolsRepository.failureForDioError(http(500)),
          WebToolFailure.failed);
    });

    test('no connection is offline', () {
      expect(
        DioWebToolsRepository.failureForDioError(DioException(
          requestOptions: RequestOptions(),
          type: DioExceptionType.connectionError,
        )),
        WebToolFailure.offline,
      );
    });
  });

  group('code hand-off', () {
    test('loads a code', () async {
      final cubit = WebToolCubit(_FakeRepository([_code('a')]), tool: 'x');
      await cubit.load();
      expect((cubit.state as WebToolReady).code.url, contains('code=a'));
    });

    test('an expired code is refreshed once silently', () async {
      final repo = _FakeRepository([_code('a'), _code('b')]);
      final cubit = WebToolCubit(repo, tool: 'x');
      await cubit.load();
      await cubit.codeExpired();
      expect((cubit.state as WebToolReady).code.url, contains('code=b'));
      expect(repo.calls, 2);
    });

    test('a second expiry shows the error, Try again starts over', () async {
      final repo = _FakeRepository([_code('a'), _code('b'), _code('c')]);
      final cubit = WebToolCubit(repo, tool: 'x');
      await cubit.load();
      await cubit.codeExpired();
      await cubit.codeExpired();
      expect((cubit.state as WebToolFailed).failure, WebToolFailure.failed);
      expect(repo.calls, 2);

      await cubit.retry();
      expect((cubit.state as WebToolReady).code.url, contains('code=c'));
    });

    test('offline when asking for the code', () async {
      final cubit = WebToolCubit(
        _FakeRepository([WebToolFailure.offline]),
        tool: 'x',
      );
      await cubit.load();
      expect((cubit.state as WebToolFailed).failure, WebToolFailure.offline);
    });
  });

  group('egyakin:// links', () {
    test('patient links in both forms', () {
      for (final link in ['egyakin://patient/45', 'egyakin:///patient/45']) {
        final parsed = AppLink.parse(Uri.parse(link));
        expect(parsed, isA<PatientAppLink>());
        expect((parsed! as PatientAppLink).patientId, '45');
      }
    });

    test('post links', () {
      expect(AppLink.parse(Uri.parse('egyakin://post/9')), isA<PostAppLink>());
    });

    test('unknown, non-numeric or other schemes are ignored', () {
      expect(AppLink.parse(Uri.parse('egyakin://patient/abc')), isNull);
      expect(AppLink.parse(Uri.parse('egyakin://settings/1')), isNull);
      expect(AppLink.parse(Uri.parse('https://x.com/patient/4')), isNull);
      expect(AppLink.parse(Uri.parse('egyakin://patient')), isNull);
    });
  });
}
