import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/data/community_media_files.dart';
import 'package:egy_akin/features/community/presentation/voice/voice_note_recorder.dart';
import 'package:egy_akin/features/v4_ai_entry/presentation/recording_panel.dart';
import 'package:flutter_test/flutter_test.dart';

import '../v4_cases/cases_harness.dart';
import 'voice_harness.dart';

void main() {
  Future<List<Duration>> panel(
    WidgetTester tester,
    FakeRecorder recorder, {
    Duration? limit,
  }) async {
    final done = <Duration>[];
    await pumpCases(
      tester,
      onNewLook(
        RecordingPanel(
          recorder: () => recorder,
          limit: limit,
          pauseInBackground: true,
          onDone: (_, length) => done.add(length),
        ),
      ),
      settle: false,
    );
    await tester.pump();
    return done;
  }

  testWidgets('recorded, played back, then handed over', (tester) async {
    final recorder = FakeRecorder(file: File('mine.m4a'));
    VoiceNoteDraft? got;
    await pumpCases(
      tester,
      NewLookTheme(
        child: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async => got = await recordVoiceNote(
                context,
                recorder: () => recorder,
              ),
              child: const Text('record'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('record'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Voice note'), findsOneWidget);
    expect(find.text('Up to 05:00'), findsOneWidget);
    expect(recorder.calls, ['start']);

    await tester.tap(byKey('recording-stop'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(got, isNull, reason: 'the doctor listens before it is added');
    await tester.tap(find.text('Add'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(got!.file.path, 'mine.m4a');
    expect(tester.takeException(), isNull);
  });

  testWidgets('no microphone: says so, and tries again', (tester) async {
    final recorder = FakeRecorder(allowed: false);
    await panel(tester, recorder);
    expect(byKey('recording-panel'), findsNothing);
    expect(find.textContaining('microphone'), findsOneWidget);

    recorder.allowed = true;
    await tester.tap(byKey('recording-retry'));
    await tester.pump();
    expect(byKey('recording-panel'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a microphone that will not start is not a refused one', (
    tester,
  ) async {
    await panel(tester, FakeRecorder(broken: true));
    expect(
      find.textContaining('The recording could not start.'),
      findsOneWidget,
    );
  });

  testWidgets('a call pauses it, and it goes on after', (tester) async {
    final recorder = FakeRecorder();
    await panel(tester, recorder);
    recorder.pausedOut.add(true);
    await tester.pump();
    expect(find.text('Continue'), findsOneWidget);
    await tester.tap(byKey('recording-pause'));
    await tester.pump();
    expect(recorder.calls, ['start', 'resume']);
    expect(find.text('Pause'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('behind another app it waits', (tester) async {
    final recorder = FakeRecorder();
    await panel(tester, recorder);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    expect(recorder.calls, ['start', 'pause']);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(find.text('Continue'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('it stops by itself at the limit', (tester) async {
    final recorder = FakeRecorder();
    final done = await panel(
      tester,
      recorder,
      limit: const Duration(milliseconds: 40),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump();
    expect(recorder.calls, contains('stop'));
    expect(done, isEmpty, reason: 'the doctor still decides');
    await tester.pumpWidget(const SizedBox());
  });
}
