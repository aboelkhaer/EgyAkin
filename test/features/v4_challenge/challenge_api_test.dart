import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:egy_akin/app/services/dio_factory.dart';
import 'package:egy_akin/features/v4_challenge/data/challenge_api.dart';
import 'package:egy_akin/features/v4_challenge/data/challenge_models.dart';
import 'package:egy_akin/features/v4_challenge/presentation/widgets/challenge_parts.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import '../v4_doctor_profile/profile_harness.dart';

class _Adapter implements HttpClientAdapter {
  final requests = <String>[];
  Object? answer = contract('challenge-ready.json');
  int status = 200;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.uri.path.replaceFirst(RegExp(r'^.*/api/v4'), '');
    final query = options.uri.query.isEmpty ? '' : '?${options.uri.query}';
    final body = options.data == null ? '' : ' ${jsonEncode(options.data)}';
    requests.add('${options.method} $path$query$body');
    return ResponseBody.fromString(
      jsonEncode(answer),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _Factory extends Fake implements DioFactory {
  _Factory(this.adapter);

  final _Adapter adapter;

  @override
  Future<Dio> getDio() async => Dio()..httpClientAdapter = adapter;
}

void main() {
  late _Adapter adapter;
  late DioChallengeApi api;

  setUp(() {
    adapter = _Adapter();
    api = DioChallengeApi(_Factory(adapter));
  });

  test('a challenge before it is opened', () async {
    final c = (await api.current())!;
    expect(adapter.requests, ['GET /challenges/current']);
    expect(
      [c.id, c.stage, c.questionsCount, c.players],
      [3, ChallengeStage.ready, 5, 18],
    );
    expect(c.titleFor('ar'), 'القصور الكلوي الحاد: التعريف والمراحل');
    expect(c.titleFor('en'), 'AKI: definition and stages');
    expect(c.endsAt, DateTime.parse('2027-02-13T00:00:00+02:00'));
    expect(c.isOver(DateTime.utc(2027, 2, 12, 21, 59)), isFalse);
    expect(c.isOver(DateTime.utc(2027, 2, 12, 22)), isTrue);
    expect([c.result, c.questions], [null, isEmpty]);
  });

  test('a week without a challenge is not an error', () async {
    adapter.answer = contract('challenge-none.json');
    expect(await api.current(), isNull);
  });

  test('opening shows the questions without the right answers', () async {
    adapter.answer = contract('challenge-started.json');
    final c = await api.start(3);
    expect(adapter.requests, ['POST /challenges/3/start']);
    expect(c.stage, ChallengeStage.started);
    final q = c.questions.single;
    expect(
      [q.id, q.options.length, q.correct, q.myAnswer, q.explanation],
      [11, 3, null, null, null],
    );
    expect(q.optionsFor('ar').first, 'Stage 1');
  });

  test('sending my answers brings the marks', () async {
    adapter.answer = contract('challenge-finished.json');
    final c = await api.answer(3, {11: 1});
    expect(adapter.requests, [
      'POST /challenges/3/attempt {"answers":{"11":1}}',
    ]);
    final r = c.result!;
    expect([r.score, r.total, r.seconds, r.points, r.rank], [4, 5, 90, 4, 2]);
    expect(c.questions.single.isRight, isTrue);
    expect(c.questions.single.explanationFor('ar'), startsWith('KDIGO uses'));
  });

  test('the leaderboard of a week and of all time', () async {
    adapter.answer = contract('leaderboard.json');
    final board = await api.leaderboard(LeaderboardPeriod.week);
    await api.leaderboard(LeaderboardPeriod.all);
    expect(adapter.requests, [
      'GET /leaderboard?period=week',
      'GET /leaderboard?period=all',
    ]);
    final [first, me] = board.top;
    expect(
      [first.rank, first.doctorId, first.points, first.isMe],
      [1, 71, 5, false],
    );
    expect(first.center!.nameFor('ar'), 'مستشفى جامعة المنصورة');
    expect([me.isMe, me.center], [true, null]);
    expect([board.myRank, board.myPoints, board.hidden], [2, 4, false]);
  });

  test('refusals say whether the challenge itself changed', () async {
    for (final (file, status, changed) in [
      ('challenge-closed.json', 404, true),
      ('challenge-already-answered.json', 409, true),
    ]) {
      adapter
        ..answer = contract(file)
        ..status = status;
      await expectLater(
        api.answer(3, {11: 1}),
        throwsA(
          isA<PatientApiException>()
              .having((e) => e.challengeChanged, 'changed', changed)
              .having((e) => e.message, 'message', contract(file)['message']),
        ),
        reason: file,
      );
    }
    adapter
      ..answer = {'value': false}
      ..status = 500;
    await expectLater(
      api.start(3),
      throwsA(
        isA<PatientApiException>().having(
          (e) => e.challengeChanged,
          'changed',
          isFalse,
        ),
      ),
    );
  });

  test('the time', () {
    expect(
      [
        for (final s in [0, 65, 599, 7265]) challengeTime(s),
      ],
      ['0:00', '1:05', '9:59', '2:01:05'],
    );
  });
}
