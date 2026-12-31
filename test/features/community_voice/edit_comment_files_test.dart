import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/data/community_api.dart';
import 'package:egy_akin/features/community/data/community_media_files.dart';
import 'package:egy_akin/features/show_single_feed/presentation/widgets/edit_comment_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

import '../v4_cases/cases_harness.dart';
import 'voice_harness.dart';

class _Api implements CommunityApi {
  final calls = <(String, CommunityUpload)>[];
  Object? error;

  @override
  Future<CommentModelInCommunity> editComment(
    int commentId,
    String text, {
    CommunityUpload upload = CommunityUpload.none,
  }) async {
    calls.add((text, upload));
    if (error case final error?) throw error;
    return CommentModelInCommunity(id: commentId, comment: text);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Api api;
  late FakePicker picker;
  late TempFiles files;
  VoiceNoteDraft? recorded;

  Future<void> open(
    WidgetTester tester, {
    String? words = 'Check the potassium',
    bool voice = true,
    List<int> pictures = const [41, 42],
    bool takesFiles = true,
  }) async {
    api = _Api();
    picker = FakePicker(const []);
    files = TempFiles();
    recorded = null;
    await pumpCases(
      tester,
      NewLookTheme(
        child: Scaffold(
          body: EditCommentSheet(
            api: api,
            picker: picker,
            takesFiles: takesFiles,
            record: (_) async => recorded,
            open: ({required id, required url, mimeType}) async =>
                File('/no/such/$id.jpg'),
            comment: CommentModelInCommunity(
              id: 7,
              comment: words,
              doctor: doctor,
              voiceNote: voice ? voiceNote : null,
              images: [for (final id in pictures) picture(id)],
            ),
          ),
        ),
      ),
      settle: false,
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  bool canSave(WidgetTester tester) =>
      tester.widget<NLPrimaryButton>(byKey('save-comment')).onPressed != null;

  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await settleFiles(tester);
  }

  testWidgets('correcting the words sends no files, so they stay', (
    tester,
  ) async {
    await open(tester);
    expect(byKey('edit-picture-41'), findsOneWidget);
    expect(byKey('voice-note'), findsOneWidget);
    expect(canSave(tester), isFalse);
    await tester.enterText(byKey('edit-comment-text'), 'Check the sodium');
    await tester.pump();
    await press(tester, byKey('save-comment'));
    expect(api.calls.single.$1, 'Check the sodium');
    expect(api.calls.single.$2.isEmpty, isTrue);
  });

  testWidgets('takes away one picture and the voice note', (tester) async {
    await open(tester);
    await press(
      tester,
      find.descendant(
        of: byKey('edit-picture-41'),
        matching: byKey('remove-picture'),
      ),
    );
    await press(tester, byKey('voice-note-remove'));
    expect(byKey('voice-note'), findsNothing);
    await press(tester, byKey('save-comment'));
    expect(fieldsOf(api.calls.single.$2), {
      'remove_voice': '1',
      'remove_images[]': '41',
    });
  });

  testWidgets('a new voice note replaces the saved one', (tester) async {
    await open(tester);
    recorded = files.draft();
    await press(tester, byKey('edit-add-voice'));
    expect(byKey('voice-note'), findsOneWidget);
    picker.pictures = [for (var i = 0; i < 3; i++) files.file('$i.jpg')];
    await press(tester, byKey('edit-add-picture'));
    expect(byKey('remove-picture'), findsNWidgets(4));
    await press(tester, byKey('save-comment'));
    final upload = api.calls.single.$2;
    expect(upload.images, hasLength(2));
    expect(upload.voice, isNotNull);
    expect(upload.removeVoice, isFalse);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('pictures alone may stay, and an empty comment may not', (
    tester,
  ) async {
    await open(tester, voice: false);
    await tester.enterText(byKey('edit-comment-text'), '');
    await tester.pump();
    expect(canSave(tester), isTrue);
    expect(byKey('edit-comment-needs-words'), findsNothing);
    await press(
      tester,
      find.descendant(
        of: byKey('edit-picture-41'),
        matching: byKey('remove-picture'),
      ),
    );
    await press(
      tester,
      find.descendant(
        of: byKey('edit-picture-42'),
        matching: byKey('remove-picture'),
      ),
    );
    expect(canSave(tester), isFalse);
  });

  testWidgets('a voice note alone may gain words, not lose itself', (
    tester,
  ) async {
    await open(tester, words: null, pictures: const []);
    expect(canSave(tester), isFalse);
    await press(tester, byKey('voice-note-remove'));
    expect(canSave(tester), isFalse);
    await tester.enterText(byKey('edit-comment-text'), 'In words then');
    await tester.pump();
    expect(canSave(tester), isTrue);
  });

  testWidgets('a refused edit keeps everything', (tester) async {
    await open(tester);
    api.error = offline;
    recorded = files.draft();
    await press(tester, byKey('edit-add-voice'));
    await press(tester, byKey('save-comment'));
    expect(byKey('voice-note'), findsOneWidget);
    expect(recorded!.file.existsSync(), isTrue);
    expect(canSave(tester), isTrue);
  });

  testWidgets('under a case only the words change', (tester) async {
    await open(tester, voice: false, pictures: const [], takesFiles: false);
    expect(byKey('edit-comment-files'), findsNothing);
  });
}
