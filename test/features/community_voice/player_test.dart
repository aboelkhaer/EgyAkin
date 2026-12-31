import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart' show Slider;
import 'package:egy_akin/features/community/presentation/voice/voice_note_player.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../v4_cases/cases_harness.dart';
import 'voice_harness.dart';

void main() {
  late List<FakePlayback> made;
  late List<int> asked;
  Completer<File>? hold;
  Object? error;

  setUp(() {
    made = [];
    asked = [];
    hold = null;
    error = null;
  });

  Future<File> open({
    required int id,
    required String url,
    String? mimeType,
  }) async {
    asked.add(id);
    if (error case final error?) throw error;
    return hold?.future ?? File('note-$id.m4a');
  }

  Future<void> pump(WidgetTester tester, {bool rtl = false}) => pumpCases(
    tester,
    onNewLook(
      VoiceNotePlayer(
        note: voiceNote,
        open: open,
        playback: () {
          made.add(FakePlayback());
          return made.last;
        },
      ),
    ),
    size: const Size(320, 640),
    rtl: rtl,
  );

  String time(WidgetTester tester) =>
      tester.widget<Text>(byKey('voice-note-time')).data!;

  testWidgets('shows its length and fetches nothing before play', (
    tester,
  ) async {
    await pump(tester);
    expect(time(tester), '1:15');
    expect(asked, isEmpty);
    expect(made, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('loads, plays, moves, pauses and goes on', (tester) async {
    hold = Completer();
    await pump(tester);
    await tester.tap(byKey('voice-note-play'));
    await tester.pump();
    expect(byKey('voice-note-loading'), findsOneWidget);
    await tester.tap(byKey('voice-note-play'));
    expect(asked, [31], reason: 'a second press while it loads is nothing');

    hold!.complete(File('note.m4a'));
    await tester.pump();
    await tester.pump();
    final playback = made.single;
    expect(playback.calls, ['open note.m4a', 'play']);
    expect(byKey('voice-note-loading'), findsNothing);

    playback.positionOut.add(const Duration(seconds: 15));
    await tester.pump();
    await tester.pump();
    expect(time(tester), '0:15 / 1:15');
    expect(
      tester.widget<Slider>(byKey('voice-note-slider')).value,
      closeTo(.2, .001),
    );

    await tester.tap(byKey('voice-note-play'));
    await tester.pump();
    await tester.pump();
    expect(playback.calls.last, 'pause');
    await tester.tap(byKey('voice-note-play'));
    await tester.pump();
    expect(playback.calls.last, 'play');
    expect(asked, [31], reason: 'the file is kept');

    await tester.pumpWidget(const SizedBox());
    expect(playback.calls.last, 'dispose');
  });

  DioException failure([int? status]) {
    final request = RequestOptions(path: '/');
    return DioException(
      requestOptions: request,
      type: status == null
          ? DioExceptionType.connectionError
          : DioExceptionType.badResponse,
      response: status == null
          ? null
          : Response(requestOptions: request, statusCode: status),
    );
  }

  for (final (name, problem, words) in [
    ('offline', failure(), 'No internet connection. Press play to try again.'),
    ('gone', failure(404), 'This voice note is no longer available.'),
    ('closed', failure(403), 'This voice note is no longer available.'),
    (
      'broken',
      Exception('codec'),
      'The voice note could not be played. Press play to try again.',
    ),
  ]) {
    testWidgets('$name: says why, and play tries again', (tester) async {
      error = problem;
      await pump(tester, rtl: true);
      await tester.tap(byKey('voice-note-play'));
      await tester.pump();
      await tester.pump();
      expect(find.text(words), findsOneWidget);
      expect(byKey('voice-note-loading'), findsNothing);

      error = null;
      await tester.tap(byKey('voice-note-play'));
      await tester.pump();
      await tester.pump();
      expect(byKey('voice-note-problem'), findsNothing);
      expect(made.last.calls.last, 'play');
    });
  }

  testWidgets('closed while the file comes, it stays silent', (tester) async {
    hold = Completer();
    await pump(tester);
    await tester.tap(byKey('voice-note-play'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    hold!.complete(File('note.m4a'));
    await tester.pump();
    expect(made.single.calls, ['dispose']);
  });
}
