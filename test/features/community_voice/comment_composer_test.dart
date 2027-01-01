import 'dart:io';

import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/exports.dart';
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
  late FakeRecorder recorder;
  late TempFiles files;

  setUp(() {
    PermissionHelper.setGrantedForTest(AppPermissions.values.toSet());
    comments = CommentStub();
    replies = ReplyStub();
    picker = FakePicker(const []);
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
    recorder = FakeRecorder(file: files.file('voice.m4a'));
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
            recorder: () => recorder,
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

  Future<void> record(WidgetTester tester) async {
    await press(tester, 'comment-add-voice');
    expect(byKey('comment-recording'), findsOneWidget);
    await press(tester, 'comment-record-stop');
    expect(byKey('comment-voice-preview'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
    expect(byKey('comment-add-picture'), findsOneWidget);
    final box = tester.widget<Container>(byKey('voice-note'));
    expect(box.decoration, isNull);
  }

  Future<void> send(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.send_rounded));
    await settleFiles(tester);
  }

  testWidgets('a voice note alone is a comment', (tester) async {
    await pump(tester);
    final decoration = tester
        .widget<TextField>(find.byType(TextField))
        .decoration!;
    expect(decoration.filled, isFalse);
    expect(decoration.border, InputBorder.none);
    expect(decoration.enabledBorder, InputBorder.none);
    expect(decoration.focusedBorder, InputBorder.none);
    expect(decoration.errorBorder, InputBorder.none);
    expect(find.byIcon(Icons.mic_none_rounded), findsOneWidget);
    expect(find.byIcon(Icons.send_rounded), findsNothing);
    await record(tester);
    expect(byKey('voice-note'), findsOneWidget);

    await send(tester);
    final input = comments.sent.single;
    expect(input.comment, '');
    expect(fieldsOf(input.upload), {
      'voice_duration': '0',
      'voice': 'voice.m4a',
    });
    expect(byKey('voice-note'), findsNothing);
    final shown = cubit.state.maybeMap(
      loaded: (s) => s.commentsResponse.data!.data!.first,
      orElse: () => null,
    );
    expect(shown!.voiceNote, voiceNote);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('pictures alone can be sent', (tester) async {
    await pump(tester);
    picker.pictures = [files.file('a.jpg'), files.file('b.jpg')];
    await press(tester, 'comment-add-picture');
    expect(byKey('remove-picture'), findsNWidgets(2));
    expect(byKey('comment-needs-words'), findsNothing);
    expect(byKey('comment-add-voice'), findsOneWidget);
    await send(tester);
    final input = comments.sent.single;
    expect(input.comment, '');
    expect(input.upload.images.map((f) => f.filename), ['a.jpg', 'b.jpg']);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('the mic stays after words or pictures, until a recording', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'Look');
    await tester.pump();
    expect(find.byIcon(Icons.send_rounded), findsOneWidget);
    expect(byKey('comment-add-voice'), findsOneWidget);
    await record(tester);
    expect(byKey('comment-add-voice'), findsNothing);
  });

  testWidgets('send during recording posts the voice note', (tester) async {
    await pump(tester);
    await tester.enterText(find.byType(TextField), 'Listen');
    await tester.pump();
    await press(tester, 'comment-add-voice');
    expect(byKey('comment-record-stop'), findsOneWidget);
    await send(tester);
    expect(comments.sent.single.comment, 'Listen');
    expect(comments.sent.single.upload.voice, isNotNull);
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
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'My answer');
    await tester.pump();
    await record(tester);
    await send(tester);
    expect(replies.sent.single.parentId, 9);
    expect(replies.sent.single.comment, 'My answer');
    expect(replies.sent.single.upload.voice, isNotNull);
    expect(find.byType(TextField), findsOneWidget);
    expect(byKey('comment-add-picture'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('what was not sent stays, words and files', (tester) async {
    comments
      ..failure = Failure(0, 'No internet connection')
      ..hold = Completer();
    await pump(tester, rtl: true);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(seconds: 2)),
    );
    await tester.enterText(find.byType(TextField), 'Listen');
    await tester.pump();
    picker.pictures = [files.file('a.jpg')];
    await press(tester, 'comment-add-picture');
    await record(tester);
    await tester.tap(find.byIcon(Icons.send_rounded));
    await settleFiles(tester);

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

    comments.hold!.complete();
    await settleFiles(tester);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Listen',
    );
    expect(byKey('voice-note'), findsOneWidget);
    expect(byKey('remove-picture'), findsOneWidget);
    expect(recorder.file!.existsSync(), isTrue);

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
    PopScope<Object?> guard() => tester.widget(
      find
          .descendant(
            of: find.byType(WriteCommentInCommunity),
            matching: find.byWidgetPredicate((w) => w is PopScope<Object?>),
          )
          .first,
    );
    expect(guard().canPop, isTrue);
    await record(tester);
    expect(guard().canPop, isFalse);
  });

  testWidgets('one picture shares the pill until the words need another line', (
    tester,
  ) async {
    await pump(tester, size: const Size(390, 844));
    picker.pictures = [files.file('a.jpg')];
    await press(tester, 'comment-add-picture');
    final picture = tester.getRect(byKey('remove-picture'));
    final field = tester.getRect(find.byType(TextField));
    expect(picture.right, lessThanOrEqualTo(field.left + 1));
    expect((picture.center.dy - field.center.dy).abs(), lessThan(28));

    await tester.enterText(find.byType(TextField), 'one\ntwo');
    await tester.pump();
    final stacked = tester.getRect(byKey('remove-picture'));
    final words = tester.getRect(find.byType(TextField));
    expect(stacked.bottom, lessThanOrEqualTo(words.top + 1));
  });

  testWidgets('Arabic puts the picture and the icons on the other side', (
    tester,
  ) async {
    await pump(tester, size: const Size(390, 844), rtl: true);
    final hint = tester.getCenter(find.text('Write comment'));
    final image = tester.getCenter(find.byIcon(Icons.image_outlined));
    final mic = tester.getCenter(find.byIcon(Icons.mic_none_rounded));
    expect(image.dx, lessThan(hint.dx));
    expect(mic.dx, lessThan(image.dx));
  });

  testWidgets('the preview stays above the field, with its own delete', (
    tester,
  ) async {
    await pump(tester);
    picker.pictures = [files.file('a.jpg')];
    await press(tester, 'comment-add-picture');
    await record(tester);
    expect(byKey('voice-note-remove'), findsOneWidget);
    final picture = tester.getRect(byKey('remove-picture'));
    final preview = tester.getRect(byKey('comment-voice-preview'));
    final field = tester.getRect(find.byType(TextField));
    expect(picture.bottom, lessThanOrEqualTo(preview.top + 1));
    expect(preview.bottom, lessThanOrEqualTo(field.top + 1));
    final pill = tester.getRect(
      find.ancestor(
        of: find.byType(TextField),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Container &&
              widget.decoration is BoxDecoration &&
              (widget.decoration! as BoxDecoration).borderRadius ==
                  BorderRadius.circular(24),
        ),
      ),
    );
    expect(preview.top, greaterThanOrEqualTo(pill.top));
    expect(preview.bottom, lessThanOrEqualTo(pill.bottom));
    await tester.enterText(find.byType(TextField), 'Look and listen');
    await tester.pump();
    await send(tester);
    final input = comments.sent.single;
    expect(input.comment, 'Look and listen');
    expect(input.upload.images.map((f) => f.filename), ['a.jpg']);
    expect(input.upload.voice, isNotNull);
    // The highlight timer starts after the send, once the new comment is shown.
    for (var i = 0; i < 40; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  });

  testWidgets('deleting the preview keeps the words and the pictures', (
    tester,
  ) async {
    await pump(tester);
    picker.pictures = [files.file('a.jpg')];
    await press(tester, 'comment-add-picture');
    await tester.enterText(find.byType(TextField), 'Keep me');
    await tester.pump();
    await record(tester);
    await press(tester, 'voice-note-remove');
    expect(byKey('comment-voice-preview'), findsNothing);
    expect(byKey('remove-picture'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Keep me',
    );
  });

  testWidgets('a reply keeps the field after the recording', (tester) async {
    await pump(tester);
    cubit.commentToReply = const CommentModelInCommunity(id: 9, comment: 'Q');
    await tester.pump();
    await record(tester);
    await tester.enterText(find.byType(TextField), 'Heard you');
    await tester.pump();
    await send(tester);
    expect(replies.sent.single.parentId, 9);
    expect(replies.sent.single.comment, 'Heard you');
    expect(replies.sent.single.upload.voice, isNotNull);
    await tester.pump(const Duration(seconds: 6));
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
    picker.pictures = [for (var i = 0; i < 4; i++) files.file('$i.jpg')];
    await press(tester, 'comment-add-picture');
    tester.view.viewInsets = const FakeViewPadding(bottom: 260);
    await tester.enterText(find.byType(TextField), 'one\ntwo\nthree\nfour');
    await tester.pump(const Duration(milliseconds: 300));
    await record(tester);
    expect(tester.takeException(), isNull);
  });
}
