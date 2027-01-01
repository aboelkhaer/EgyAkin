import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/data/community_media_files.dart';
import 'package:egy_akin/features/show_single_feed/presentation/widgets/comment_recording_bar.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:egy_akin/features/chat/data/services/chat_voice_playback_coordinator.dart';

import '../v4_cases/cases_harness.dart';
import 'voice_harness.dart';

class _SlowStop extends FakeRecorder {
  _SlowStop(File file) : super(file: file);
  final stopped = Completer<void>();

  @override
  Future<File?> stop() async {
    await stopped.future;
    return super.stop();
  }
}

class _Player extends Fake implements AudioPlayer {
  @override
  Future<void> pause() async {}
}

void main() {
  Future<void> pump(
    WidgetTester tester,
    FakeRecorder recorder,
    List<VoiceNoteDraft> ready,
  ) => pumpCases(
    tester,
    Scaffold(
      body: CommentRecordingBar(
        recorder: () => recorder,
        isDark: false,
        onReady: ready.add,
        onCancel: () {},
        onProblem: (_) {},
      ),
    ),
    size: const Size(360, 640),
    settle: false,
  );

  testWidgets('a pause does not count to the five minutes', (tester) async {
    final ready = <VoiceNoteDraft>[];
    final recorder = FakeRecorder(file: TempFiles().file('voice.m4a'));
    await pump(tester, recorder, ready);
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(byKey('comment-record-pause'));
    await tester.pump();
    await tester.pump(const Duration(minutes: 20));
    expect(ready, isEmpty);

    await tester.tap(byKey('comment-record-pause'));
    await tester.pump();
    await tester.pump(const Duration(minutes: 5, seconds: 1));
    await tester.pump();
    expect(ready, hasLength(1));
  });

  testWidgets('a recording that ends after the page closed is deleted', (
    tester,
  ) async {
    final files = TempFiles();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => files.folder.path,
    );
    final file = files.file('voice.m4a');
    final recorder = _SlowStop(file);
    final ready = <VoiceNoteDraft>[];
    await pump(tester, recorder, ready);
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(byKey('comment-record-stop'));
    await tester.pumpWidget(const SizedBox());
    recorder.stopped.complete();
    await settleFiles(tester, until: () => !file.existsSync());
    expect(file.existsSync(), isFalse);
    expect(ready, isEmpty);
  });

  test('only the voice note that has the sound gives it back', () async {
    final sound = ChatVoicePlaybackCoordinator.instance;
    final first = Object(), second = Object();
    await sound.claim(first, _Player());
    await sound.claim(second, _Player());
    expect(sound.release(first), isFalse);
    expect(sound.release(second), isTrue);
    expect(sound.release(second), isFalse);
  });
}
