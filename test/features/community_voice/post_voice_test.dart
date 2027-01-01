import 'dart:io';

import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/data/community_media_files.dart';
import 'package:egy_akin/features/community/presentation/voice/voice_note_player.dart';
import 'package:egy_akin/features/create_post_in_community/presentation/cubit/create_post_in_community_state.dart';
import 'package:egy_akin/features/show_single_feed/domain/usecases/get_post_by_id_usecase.dart';
import 'package:egy_akin/features/show_single_feed/presentation/widgets/comment_media.dart';
import 'package:egy_akin/features/show_single_feed/presentation/widgets/images_in_single_post.dart';
import 'package:egy_akin/features/show_single_feed/presentation/widgets/reply_widget_in_community.dart';
import 'package:flutter_test/flutter_test.dart';

import '../community_moderation/moderation_harness.dart';
import '../v4_cases/cases_harness.dart' hide doctor;
import 'voice_harness.dart';

Failure? _failure;
final _uploads = <String, CommunityUpload>{};
Either<Failure, T> _answer<T>(String name, CommunityUpload upload, T value) {
  _uploads[name] = upload;
  return _failure == null ? Right(value) : Left(_failure!);
}

class _Image extends Fake implements CreatePostWithImageInCommunityUsecase {
  @override
  Future<Either<Failure, CreatePostInCommunityModelResponse>> execute(
    CreatePostWithImageInCommunityUsecaseInput input,
  ) async => _answer(
    'image',
    input.upload,
    const CreatePostInCommunityModelResponse(),
  );
}

class _Text extends Fake implements CreatePostWithTextInCommunityUsecase {
  PollModel? poll;

  @override
  Future<Either<Failure, CreatePostInCommunityModelResponse>> execute(
    CreatePostWithTextInCommunityUsecaseInput input,
  ) async {
    poll = input.pollModel;
    return _answer(
      'text',
      input.upload,
      const CreatePostInCommunityModelResponse(),
    );
  }
}

class _EditImage extends Fake implements EditPostWithImageInCommunityUsecase {
  @override
  Future<Either<Failure, EditPostInCommunityModelResponse>> execute(
    EditPostWithImageInCommunityUsecaseInput input,
  ) async => _answer(
    'edit image',
    input.upload,
    const EditPostInCommunityModelResponse(),
  );
}

class _EditText extends Fake implements EditPostWithTextInCommunityUsecase {
  @override
  Future<Either<Failure, EditPostInCommunityModelResponse>> execute(
    EditPostWithTextInCommunityUsecaseInput input,
  ) async => _answer(
    'edit text',
    input.upload,
    const EditPostInCommunityModelResponse(),
  );
}

class _Feeds extends Fake implements GetAllFeedsUsecase {}

class _Like extends Fake implements AddLikeOnPostUsecase {}

class _Save extends Fake implements SaveOrUnsavePostUsecase {}

class _Delete extends Fake implements DeletePostInFeedsUsecase {}

const _saved = PostCommunityModel(
  id: 5,
  content: 'Listen to this',
  mediaPath: [],
  voiceNote: voiceNote,
  doctor: DoctorModel(id: 7, firstName: 'Mona', lastName: 'Fathy'),
);

void main() {
  late _Text text;
  late CreatePostInCommunityCubit cubit;

  setUp(() {
    registerModerationFakes();
    _failure = null;
    _uploads.clear();
    text = _Text();
    cubit = CreatePostInCommunityCubit(
      _Image(),
      text,
      _EditImage(),
      _EditText(),
    );
  });
  tearDown(() async {
    await cubit.close();
    await sl.reset();
  });

  group('sending', () {
    test('words, a picture or a poll each go with the voice note', () async {
      final files = TempFiles();
      cubit.postContent = 'Words';
      cubit.setVoice(files.draft());
      await cubit.createPostWithTextInCommunity(null, const PollModel());
      expect(fieldsOf(_uploads['text']!).keys, ['voice_duration', 'voice']);
      expect(cubit.voice, isNull, reason: 'it was sent');

      cubit.setVoice(files.draft('poll.m4a'));
      const poll = PollModel(question: 'Which?', options: ['A', 'B']);
      await cubit.createPostWithTextInCommunity(null, poll);
      expect(text.poll, poll);
      expect(_uploads['text']!.voice!.filename, 'poll.m4a');

      cubit.setVoice(files.draft('picture.m4a'));
      cubit.uploadMode = PostImageUploadMode.fullQuality;
      cubit.imagesPicked = [files.file('a.jpg')];
      await cubit.createPostWithImageInCommunity(null);
      expect(_uploads['image']!.voice!.filename, 'picture.m4a');
    });

    test('without a voice note the request is the old one', () async {
      cubit.postContent = 'Words';
      await cubit.createPostWithTextInCommunity(null, const PollModel());
      expect(_uploads['text']!.isEmpty, isTrue);
    });

    test('a refused post keeps its voice note', () async {
      final draft = TempFiles().draft();
      _failure = Failure(422, 'No');
      cubit.postContent = 'Words';
      cubit.setVoice(draft);
      await cubit.createPostWithTextInCommunity(null, const PollModel());
      expect(cubit.voice, draft);
      expect(draft.file.existsSync(), isTrue);
      expect(cubit.uploadProgress.value, isNull);
    });

    test('a recording that is gone says so and sends nothing', () async {
      cubit.postContent = 'Words';
      cubit.setVoice(VoiceNoteDraft(File('/no/such.m4a'), Duration.zero));
      await cubit.createPostWithTextInCommunity(null, const PollModel());
      expect(_uploads, isEmpty);
      expect(
        cubit.state.maybeWhen(
          loaded: (_, _, _, sending, _, message) => (sending, message),
          orElse: () => null,
        ),
        (false, 'The files could not be read. Add them again.'),
      );
    });

    test('a voice note alone is not a post', () {
      cubit.setVoice(TempFiles().draft());
      expect(cubit.hasSomethingToPost(), isFalse);
    });

    test('an edit keeps, removes or replaces the saved one', () async {
      cubit.emitLoadedStateForEditPost(_saved);
      expect(cubit.savedVoice, voiceNote);
      await cubit.editPostWithTextInCommunity(null, 'text', const PollModel());
      expect(_uploads['edit text']!.isEmpty, isTrue);

      cubit.removeVoice();
      expect(cubit.savedVoice, isNull);
      await cubit.editPostWithTextInCommunity(null, 'text', const PollModel());
      expect(fieldsOf(_uploads['edit text']!), {'remove_voice': '1'});

      cubit.setVoice(TempFiles().draft());
      await cubit.editPostWithTextInCommunity(null, 'text', const PollModel());
      expect(fieldsOf(_uploads['edit text']!).keys, [
        'voice_duration',
        'voice',
      ]);
    });
  });

  group('composer', () {
    Future<void> pump(
      WidgetTester tester,
      Size size, {
      PostCommunityModel? feed,
      VoiceNoteDraft? recorded,
    }) async {
      await pumpCases(
        tester,
        CreatePostInCommunityScreen(
          currentDoctorModel: const DoctorModel(id: 7, firstName: 'Mona'),
          homeDataModel: home,
          feed: feed,
          record: (_) async => recorded,
        ),
        size: size,
        settle: false,
        providers: [
          BlocProvider<CreatePostInCommunityCubit>.value(value: cubit),
        ],
      );
      await tester.pump(const Duration(seconds: 1));
    }

    for (final size in const [
      Size(320, 640),
      Size(390, 844),
      Size(1200, 900),
    ]) {
      testWidgets('${size.width.toInt()}: records, shows and removes', (
        tester,
      ) async {
        final draft = TempFiles().draft();
        await pump(tester, size, recorded: draft);
        expect(byKey('voice-note'), findsNothing);
        await tester.tap(byKey('composer-voice'));
        await tester.pump(const Duration(milliseconds: 300));
        expect(cubit.voice, draft);
        expect(byKey('voice-note'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.ensureVisible(byKey('voice-note-remove'));
        await tester.pump();
        await tester.tap(byKey('voice-note-remove'));
        await tester.pump(const Duration(milliseconds: 300));
        expect(cubit.voice, isNull);
        expect(byKey('voice-note'), findsNothing);
      });
    }

    testWidgets('a published poll still takes a voice note', (tester) async {
      await pump(
        tester,
        const Size(390, 844),
        feed: _saved.copyWith(
          poll: const PollModelResponse(id: 1, question: 'Which?', options: []),
        ),
      );
      expect(byKey('composer-voice'), findsOneWidget);
      expect(find.text('Gallery'), findsNothing);
      await tester.scrollUntilVisible(
        byKey('voice-note'),
        100,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(byKey('voice-note'), findsOneWidget);
    });

    testWidgets('a case takes none', (tester) async {
      await pump(tester, const Size(390, 844), feed: casePost());
      expect(byKey('composer-voice'), findsNothing);
    });
  });

  group('cards', () {
    testWidgets('a post shows its voice note, an old one none', (tester) async {
      Widget card(PostCommunityModel feed) => Scaffold(
        body: ListView(
          children: [
            PostCard(
              feed: feed,
              homeDataModel: home,
              currentDoctorModel: _saved.doctor!,
              showPostFrom: 'feedsTab',
            ),
          ],
        ),
      );
      final community = CommunityCubit(_Feeds(), _Like(), _Save(), _Delete());
      addTearDown(community.close);
      final providers = [BlocProvider<CommunityCubit>.value(value: community)];
      await pumpPhone(tester, card(_saved), providers: providers);
      expect(find.byType(VoiceNotePlayer), findsOneWidget);
      expect(find.text('1:15'), findsOneWidget);
      await pumpPhone(
        tester,
        card(_saved.copyWith(voiceNote: null)),
        providers: providers,
      );
      expect(find.byType(VoiceNotePlayer), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a comment picture that fails can be asked for again', (
      tester,
    ) async {
      var asked = 0;
      await pumpCases(
        tester,
        onNewLook(
          CommentMedia(
            pictures: [picture(41)],
            voice: voiceNote,
            open: ({required id, required url, mimeType}) async {
              asked++;
              throw const SocketException('offline');
            },
          ),
        ),
      );
      expect(byKey('voice-note'), findsOneWidget);
      expect(asked, 1);
      await tester.tap(byKey('picture-retry'));
      await tester.pumpAndSettle();
      expect(asked, 2);
    });

    testWidgets('a comment without files takes no room', (tester) async {
      await pumpCases(
        tester,
        onNewLook(const CommentMedia(pictures: null, voice: null)),
      );
      expect(tester.getSize(find.byType(CommentMedia)).height, 0);
    });

    testWidgets('a post puts the voice note under the words, then the rest', (
      tester,
    ) async {
      final feed = _saved.copyWith(
        mediaPath: const ['https://test.egyakin.com/picture.jpg'],
        poll: const PollModelResponse(
          id: 1,
          question: 'Which?',
          options: [
            PollOptionsModelResponse(id: 1, optionText: 'A'),
            PollOptionsModelResponse(id: 2, optionText: 'B'),
          ],
        ),
      );
      final community = CommunityCubit(_Feeds(), _Like(), _Save(), _Delete());
      addTearDown(community.close);
      await pumpPhone(
        tester,
        Scaffold(
          body: ListView(
            children: [
              PostCard(
                feed: feed,
                homeDataModel: home,
                currentDoctorModel: _saved.doctor!,
                showPostFrom: 'feedsTab',
              ),
            ],
          ),
        ),
        providers: [BlocProvider<CommunityCubit>.value(value: community)],
      );
      final words = tester.getRect(
        find.text('Listen to this', findRichText: true),
      );
      final voice = tester.getRect(find.byKey(const ValueKey('post-voice-31')));
      final poll = tester.getRect(find.byType(ViewPollWidget));
      final pictures = tester.getRect(find.byType(ImagesInPostCard));
      expect(voice.top, greaterThan(words.bottom));
      expect(poll.top, greaterThan(voice.bottom));
      expect(pictures.top, greaterThan(voice.bottom));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the post page keeps the same order', (tester) async {
      final feed = _saved.copyWith(
        mediaPath: const ['https://test.egyakin.com/picture.jpg'],
        poll: const PollModelResponse(
          id: 1,
          question: 'Which?',
          options: [
            PollOptionsModelResponse(id: 1, optionText: 'A'),
            PollOptionsModelResponse(id: 2, optionText: 'B'),
          ],
        ),
      );
      final cubit = _comments(const []);
      addTearDown(cubit.close);
      await pumpPhone(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            child: FeedContentInCommunity(
              homeDataModel: home,
              currentDoctorModel: _saved.doctor!,
              feed: feed,
            ),
          ),
        ),
        providers: [BlocProvider<ShowSingleFeedCubit>.value(value: cubit)],
      );
      final words = tester.getRect(
        find.text('Listen to this', findRichText: true),
      );
      final voice = tester.getRect(find.byKey(const ValueKey('post-voice-31')));
      final poll = tester.getRect(find.byType(ViewPollWidget));
      final pictures = tester.getRect(find.byType(ImagesInSinglePost));
      expect(voice.top, greaterThan(words.bottom));
      expect(poll.top, greaterThan(voice.bottom));
      expect(pictures.top, greaterThan(voice.bottom));
      expect(tester.takeException(), isNull);
    });

    testWidgets('a comment keeps the voice note in the words bubble', (
      tester,
    ) async {
      await _pumpTalk(
        tester,
        comment: const CommentModelInCommunity(
          id: 10,
          comment: 'Listen here',
          doctor: DoctorModel(id: 7, firstName: 'Mona', lastName: 'Fathy'),
          voiceNote: voiceNote,
          images: [],
          replies: [],
        ),
      );
      final bubble = find.byKey(const ValueKey('comment-bubble-10'));
      expect(
        find.descendant(
          of: bubble,
          matching: find.text('Listen here', findRichText: true),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: bubble,
          matching: find.byKey(const ValueKey('comment-voice-31')),
        ),
        findsOneWidget,
      );
      final player = tester.widget<Container>(
        find.descendant(
          of: bubble,
          matching: find.byKey(const ValueKey('voice-note')),
        ),
      );
      expect(player.decoration, isNull);
      expect(
        tester.getRect(find.byKey(const ValueKey('comment-voice-31'))).top,
        greaterThan(
          tester.getRect(find.text('Listen here', findRichText: true)).bottom,
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a voice note alone still sits in the comment bubble', (
      tester,
    ) async {
      await _pumpTalk(
        tester,
        comment: const CommentModelInCommunity(
          id: 10,
          comment: '',
          doctor: DoctorModel(id: 7, firstName: 'Mona', lastName: 'Fathy'),
          voiceNote: voiceNote,
          replies: [],
        ),
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('comment-bubble-10')),
          matching: find.byKey(const ValueKey('comment-voice-31')),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a reply keeps the voice note in the words bubble', (
      tester,
    ) async {
      await _pumpTalk(
        tester,
        reply: true,
        comment: const CommentModelInCommunity(
          id: 12,
          comment: 'رد صوتي',
          doctor: DoctorModel(id: 7, firstName: 'Mona', lastName: 'Fathy'),
          voiceNote: voiceNote,
          replies: [],
        ),
        rtl: true,
        dark: true,
      );
      final bubble = find.byKey(const ValueKey('reply-bubble-12'));
      expect(
        find.descendant(
          of: bubble,
          matching: find.text('رد صوتي', findRichText: true),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: bubble,
          matching: find.byKey(const ValueKey('comment-voice-31')),
        ),
        findsOneWidget,
      );
      final player = tester.widget<Container>(
        find.descendant(
          of: bubble,
          matching: find.byKey(const ValueKey('voice-note')),
        ),
      );
      expect(player.decoration, isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a comment without a voice note keeps its bubble as it was', (
      tester,
    ) async {
      await _pumpTalk(
        tester,
        comment: const CommentModelInCommunity(
          id: 10,
          comment: 'Listen here',
          doctor: DoctorModel(id: 7, firstName: 'Mona', lastName: 'Fathy'),
          replies: [],
        ),
      );
      expect(find.byKey(const ValueKey('comment-bubble-10')), findsOneWidget);
      expect(find.byType(VoiceNotePlayer), findsNothing);
      expect(find.text('Listen here', findRichText: true), findsOneWidget);
    });
  });
}

class _NoComments extends Fake implements GetCommentsInCommunityUsecase {
  @override
  Future<Either<Failure, GetCommentsInCommunityModelResponse>> execute(
    GetCommentsInCommunityUsecaseInput input,
  ) async => const Right(
    GetCommentsInCommunityModelResponse(
      data: PostCommentsData(currentPage: 1, lastPage: 1, data: []),
    ),
  );
}

class _NoLike extends Fake
    implements AddLikeOrUnlikeOnCommentInCommunityUsecase {}

class _NoCreate extends Fake implements CreateCommentOnPostInCommunityUsecase {}

class _NoDelete extends Fake implements DeleteCommentOnPostInCommunityUsecase {}

class _NoReply extends Fake implements CreateReplyOnCommentInCommunityUsecase {}

class _NoPost extends Fake implements GetPostByIdUsecase {}

ShowSingleFeedCubit _comments(List<CommentModelInCommunity> comments) =>
    ShowSingleFeedCubit(
      _NoComments(),
      _NoLike(),
      _NoCreate(),
      _NoDelete(),
      _NoReply(),
      _NoPost(),
    );

Future<void> _pumpTalk(
  WidgetTester tester, {
  required CommentModelInCommunity comment,
  bool reply = false,
  bool rtl = false,
  bool dark = false,
}) async {
  final cubit = _comments([comment]);
  addTearDown(cubit.close);
  const post = _saved;
  await cubit.getCommentsInCommunity('5', post, false);
  await pumpPhone(
    tester,
    Directionality(
      textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: dark ? const Color(0xFF16131A) : null,
        body: SingleChildScrollView(
          child: reply
              ? ReplyWidgetInCommunity(
                  replyModel: comment,
                  homeDataModel: home,
                  currentDoctorModel: _saved.doctor!,
                  commentModel: comment.copyWith(id: 11, voiceNote: null),
                  replyIndex: 0,
                  updatedFeed: post,
                )
              : CommentWidgetInCommunity(
                  commentModel: comment,
                  homeDataModel: home,
                  currentDoctorModel: _saved.doctor!,
                  commentsResponse: const GetCommentsInCommunityModelResponse(),
                  index: 0,
                  updatedFeed: post,
                ),
        ),
      ),
    ),
    providers: [BlocProvider<ShowSingleFeedCubit>.value(value: cubit)],
  );
  if (dark) {
    tester
        .element(find.byType(Scaffold))
        .read<ThemeBloc>()
        .add(SetThemeMode(ThemeMode.dark));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }
}
