import 'dart:async';

import 'package:dio/dio.dart';
import 'package:egy_akin/app/network/page_reads.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Answers when told to, and keeps what was stopped before that.
class _SlowAdapter implements HttpClientAdapter {
  final asked = <String>[];
  final stopped = <String>[];
  final answer = Completer<void>();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final name = '${options.method} ${options.uri.path.split('/').last}';
    asked.add(name);
    unawaited(cancelFuture?.then((_) => stopped.add(name)));
    await answer.future;
    return ResponseBody.fromString(
      '{"ok":true}',
      200,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _Page extends Cubit<String> with StopsReads<String> {
  _Page(this._dio) : super('loading');

  final Dio _dio;

  Future<void> load() async {
    try {
      await reading(() => _dio.get<dynamic>('/patients'));
      if (!isClosed) emit('ready');
    } catch (_) {
      if (!isClosed) emit('failed');
    }
  }
}

class _Card extends StatefulWidget {
  const _Card(this.dio);

  final Dio dio;

  @override
  State<_Card> createState() => _CardState();
}

class _CardState extends State<_Card> with StopsPageReads<_Card> {
  @override
  void initState() {
    super.initState();
    unawaited(
      reading(
        () => widget.dio.get<dynamic>('/card'),
      ).then<void>((_) {}, onError: (_) {}),
    );
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

void main() {
  late Dio dio;
  late _SlowAdapter adapter;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final preferences = AppPreferences(await SharedPreferences.getInstance());
    dio = await DioFactory(appPreferences: preferences).getDio();
    dio.httpClientAdapter = adapter = _SlowAdapter();
  });

  Future<void> settle() => Future<void>.delayed(
    const Duration(milliseconds: 20),
  );

  Future<void> untilAsked(int count) async {
    for (var i = 0; i < 100 && adapter.asked.length < count; i++) {
      await settle();
    }
    expect(adapter.asked, hasLength(count));
  }

  test('a page that closes stops its reads and nothing else', () async {
    final page = PageReads();
    final ends = <String, String>{};
    void send(String name, Future<Object?> Function() call) => unawaited(
      page(call).then<void>(
        (_) => ends[name] = 'done',
        onError: (Object e) =>
            ends[name] = (e as DioException).type == DioExceptionType.cancel
            ? 'stopped'
            : '$e',
      ),
    );

    final own = CancelToken();
    send('read', () => dio.get<dynamic>('/read'));
    send('save', () => dio.post<dynamic>('/save', data: {'a': 1}));
    send('change', () => dio.put<dynamic>('/change', data: {'a': 1}));
    send('patch', () => dio.patch<dynamic>('/patch', data: {'a': 1}));
    send('delete', () => dio.delete<dynamic>('/delete'));
    send(
      'upload',
      () => dio.post<dynamic>(
        '/upload',
        data: FormData.fromMap({
          'file': MultipartFile.fromBytes([1, 2, 3], filename: 'a.jpg'),
        }),
      ),
    );
    send('own', () => dio.get<dynamic>('/own', cancelToken: own));
    send('me', () => dio.get<dynamic>(ApiEndPoint.userMe));
    // Another page reads at the same time.
    final other = dio.get<dynamic>('/other');
    await untilAsked(9);

    page.stop();
    await settle();
    expect(adapter.stopped, ['GET read']);
    expect(ends, {'read': 'stopped'});

    adapter.answer.complete();
    expect((await other).data, {'ok': true});
    await settle();
    expect(ends, {
      'read': 'stopped',
      'save': 'done',
      'change': 'done',
      'patch': 'done',
      'delete': 'done',
      'upload': 'done',
      'own': 'done',
      'me': 'done',
    });
  });

  test('a read that starts after the page closed is not sent', () async {
    final page = PageReads()..stop();
    await expectLater(
      page(() => dio.get<dynamic>('/late')),
      throwsA(
        isA<DioException>().having(
          (e) => e.type,
          'type',
          DioExceptionType.cancel,
        ),
      ),
    );
    expect(adapter.asked, isEmpty);

    // A save still goes.
    adapter.answer.complete();
    final saved = await page(() => dio.post<dynamic>('/save'));
    expect(saved.data, {'ok': true});
  });

  test('a cubit stops its read when it closes, and says nothing', () async {
    final cubit = _Page(dio);
    final states = <String>[];
    final listener = cubit.stream.listen(states.add);
    final load = cubit.load();
    await untilAsked(1);
    await cubit.close();
    await load;
    expect(adapter.stopped, ['GET patients']);
    expect(states, isEmpty);
    await listener.cancel();
  });

  testWidgets('a card that leaves the page stops its read', (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(_Card(dio));
      await untilAsked(1);
      expect(adapter.asked, ['GET card']);
      expect(adapter.stopped, isEmpty);
      await tester.pumpWidget(const SizedBox());
      await settle();
    });
    expect(adapter.stopped, ['GET card']);
    expect(tester.takeException(), isNull);
  });
}
