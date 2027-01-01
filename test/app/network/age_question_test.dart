import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:egy_akin/app/network/age_question.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _message =
    'This date of birth gives an age of less than 1 month, but the saved age is 54 years. Check the date.';

/// Asks until the request says yes, as the server does.
class _Server implements HttpClientAdapter {
  final bodies = <Map<String, dynamic>>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final body = Map<String, dynamic>.from(options.data as Map);
    bodies.add(body);
    final saved = body[AgeQuestion.answer] == true;
    return ResponseBody.fromString(
      jsonEncode(
        saved
            ? {'value': true}
            : {
                'value': false,
                'code': AgeQuestion.code,
                'message': _message,
                'errors': {
                  '325': [_message],
                },
              },
      ),
      saved ? 200 : 422,
      headers: {
        'content-type': ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  Future<(_Server, Future<Object?>)> save(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      MaterialApp(navigatorKey: navigatorKey, home: const Scaffold()),
    );
    final server = _Server();
    late Future<Object?> answer;
    await tester.runAsync(() async {
      final dio = await DioFactory(
        appPreferences: AppPreferences(await SharedPreferences.getInstance()),
      ).getDio();
      dio.httpClientAdapter = server;
      answer = dio
          .put<dynamic>(
            '${ApiEndPoint.home}/answers',
            data: {
              'answers': [
                {'question_id': 325, 'value': '2026-12-10'},
              ],
            },
          )
          .then<Object?>((r) => r.data, onError: (Object e) => e);
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    expect(find.text(_message), findsOneWidget);
    return (server, answer);
  }

  testWidgets('a yes sends the same request again with the yes', (
    tester,
  ) async {
    final (server, answer) = await save(tester);
    await tester.tap(find.byKey(const ValueKey('nl-question-yes')));
    await tester.pumpAndSettle();
    final data = await tester.runAsync(() => answer);

    expect(data, {'value': true});
    expect(server.bodies, hasLength(2));
    expect(server.bodies.last, {
      ...server.bodies.first,
      AgeQuestion.answer: true,
    });
  });

  testWidgets('a no sends nothing more, and the page gets the reason', (
    tester,
  ) async {
    final (server, answer) = await save(tester);
    await tester.tap(find.byKey(const ValueKey('nl-question-no')));
    await tester.pumpAndSettle();
    final error = await tester.runAsync(() => answer);

    expect(server.bodies, hasLength(1));
    expect((error as DioException).response?.data['message'], _message);
  });
}
