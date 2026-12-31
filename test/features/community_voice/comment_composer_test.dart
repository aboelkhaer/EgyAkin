import 'dart:io';

import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/data/community_media_files.dart';
import 'package:flutter_test/flutter_test.dart';

import '../v4_cases/cases_harness.dart';
import 'voice_harness.dart';

const _post = PostCommunityModel(
  id: 512,
  content: 'A plain post.',
  mediaPath: [],
  commentsCount: 0,
  doctor: DoctorModel(id: 71),
);

void main() {
  late CommentStub comments;
  late ReplyStub replies;
  late ShowSingleFeedCubit cubit;
  late FakePicker picker;
  late TempFiles files;
  VoiceNoteDraft? recorded;

  setUp(() {
    PermissionHelper.setGrantedForTest(AppPermissions.values.toSet());
    comments = CommentStub();
    replies = ReplyStub();
    picker = FakePicker(const []);
    recorded = null;
    cubit = ShowSingleFeedCubit(
      CommentsStub(),
      LikeStub(),
      comments,
      DeleteStub(),
      replies,
      PostStub(),
    );
  });
  tearDown(() async {
    PermissionHelper.setGrantedForTest(const {});
    await cubit.close();
  });

  Future<void> pump(
    WidgetTester tester, {
    PostCommunityModel feed = _post,
    Size size = const Size(320, 640),
    bool rtl = false,
  }) async {
    files = TempFiles();
    await cubit.getCommentsInCommunity('512', feed, false);
    await pumpCases(
      tester,
      Scaffold(
        body: Align(
          alignment: Alignment.bottomCenter,
          child: WriteCommentInCommunity(
            accountVerification: true,
            isSyndicateCardRequired: 'Verified',
            feed: feed,
            currentDoctorModel: doctor,
            picker: picker,
            record: (_) async => recorded,
          ),
        ),
      ),
      size: size,
      rtl: rtl,
      settle: false,
      providers: [BlocProvider<ShowSingleFeedCubit>.value(value: cubit)],
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> press(WidgetTester tester, String key) async {
    await tester.tap(byKey(key));
    await settleFiles(tester);
  }

  Future<void> send(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.send_rounded));
    await settleFiles(tester);
  }

  testWidgets('a voice note alone is a comment', (tester) async {
    await pump(tester);
    recorded = files.draft();
    await press(tester, 'comment-add-voice');
    expect(byKey('voice-note'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await send(tester);
    final input = comments.sent.single;
    expect(input.comment, '');
    expect(fieldsOf(input.upload), {
      'voice_duration': '9',
      'voice': 'voice.m4a',
    });
    // The recording is gone from the box and from the phone.
    expect(byKey('voice-note'), findsNothing);
    final shown = cubit.state.maybeMap(
      loaded: (s) => s.commentsResponse.data!.data!.first,
      orElse: () => null,
    );
    expect(shown!.voiceNote, voiceNote);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('pictures wait for words', (tester) async {
    await pump(tester);
    picker.pictures = [files.file('a.jpg'), files.file('b.jpg')];
    await press(tester, 'comment-add-picture');
    expect(byKey('remove-picture'), findsNWidgets(2));
    expect(byKey('comment-needs-words'), findsOneWidget);
    await send(tester);
    expect(comments.sent, isEmpty);

    await tester.enterText(find.byType(TextField), 'Look at these');
    await tester.pump();
    expect(byKey('comment-needs-words'), findsNothing);
    await tester.tap(byKey('remove-picture').first);
    await tester.pump();
    await send(tester);
    final input = comments.sent.single;
    expect(input.comment, 'Look at these');
    expect(input.upload.images.map((f) => f.filename), ['b.jpg']);
    expect(input.upload.voice, isNull);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('four pictures at most, and says so', (tester) async {
    await pump(tester, size: const Size(390, 844));
    picker.pictures = [for (var i = 0; i < 6; i++) files.file('$i.jpg')];
    await press(tester, 'comment-add-picture');
    expect(byKey('remove-picture'), findsNWidgets(4));
    expect(find.text('A comment takes up to 4 pictures'), findsOneWidget);
    expect(
      tester
          .widget<IconButton>(
            find.descendant(
              of: byKey('comment-add-picture'),
              matching: find.byType(IconButton),
            ),
          )
          .onPressed,
      isNull,
    );
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a reply takes its files too', (tester) async {
    await pump(tester);
    cubit.commentToReply = const CommentModelInCommunity(id: 9, comment: 'Q');
    recorded = files.draft();
    await press(tester, 'comment-add-voice');
    await tester.enterText(find.byType(TextField), 'My answer');
    await tester.pump();
    await send(tester);
    expect(replies.sent.single.parentId, 9);
    expect(replies.sent.single.comment, 'My answer');
    expect(replies.sent.single.upload.voice, isNotNull);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('what was not sent stays, words and files', (tester) async {
    comments
      ..failure = Failure(0, 'No internet connection')
      ..hold = Completer();
    await pump(tester, rtl: true);
    // Messages right after each other are left out: one of an earlier test.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 2)),
    );
    final draft = recorded = files.draft();
    await press(tester, 'comment-add-voice');
    await tester.enterText(find.byType(TextField), 'Listen');
    await tester.pump();
    await tester.tap(find.byIcon(Icons.send_rounded));
    await settleFiles(tester);

    // While it goes out, the ring follows the upload and nothing changes.
    comments.sent.single.upload.onProgress!(40, 100);
    await tester.pump();
    expect(
      tester
          .widget<CircularProgressIndicator>(
            find.descendant(
              of: byKey('sending'),
              matching: find.byType(CircularProgressIndicator),
            ),
          )
          .value,
      .4,
    );
    expect(byKey('voice-note-remove'), findsNothing);

    comments.hold!.complete();
    await settleFiles(tester);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Listen',
    );
    expect(byKey('voice-note'), findsOneWidget);
    expect(draft.file.existsSync(), isTrue);

    // The message leaves the send button free.
    expect(find.byType(SnackBar), findsOneWidget);
    comments.failure = null;
    await send(tester);
    await settleFiles(tester, until: () => comments.sent.length == 2);
    expect(comments.sent, hasLength(2));
    expect(comments.sent.last.upload.voice, isNotNull);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('a picture that cannot be opened says so', (tester) async {
    await pump(tester);
    picker.error = const FileSystemException('no');
    await press(tester, 'comment-add-picture');
    expect(find.byType(WriteCommentInCommunity), findsOneWidget);
    expect(byKey('comment-draft-files'), findsNothing);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('leaving with files asks first', (tester) async {
    await pump(tester);
    recorded = files.draft();
    PopScope<Object?> guard() => tester.widget(
      find
          .descendant(
            of: find.byType(WriteCommentInCommunity),
            matching: find.byWidgetPredicate((w) => w is PopScope<Object?>),
          )
          .first,
    );
    expect(guard().canPop, isTrue);
    await press(tester, 'comment-add-voice');
    expect(guard().canPop, isFalse);
  });

  testWidgets('a case is discussed in words only', (tester) async {
    final feed = casePost();
    expect(feed.casePost!.isCase, isTrue);
    await pump(tester, feed: feed);
    expect(byKey('comment-add-picture'), findsNothing);
    expect(byKey('comment-add-voice'), findsNothing);
  });

  testWidgets('a small phone with its keyboard up still fits', (tester) async {
    await pump(tester, size: const Size(320, 568));
    recorded = files.draft();
    picker.pictures = [for (var i = 0; i < 4; i++) files.file('$i.jpg')];
    await press(tester, 'comment-add-voice');
    await press(tester, 'comment-add-picture');
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.enterText(find.byType(TextField), 'one\ntwo\nthree\nfour');
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  });
}
