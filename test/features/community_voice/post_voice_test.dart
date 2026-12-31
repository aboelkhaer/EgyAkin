import 'dart:io';

import 'package:dartz/dartz.dart' hide State;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/data/community_media_files.dart';
import 'package:egy_akin/features/community/presentation/voice/voice_note_player.dart';
import 'package:egy_akin/features/create_post_in_community/presentation/cubit/create_post_in_community_state.dart';
import 'package:egy_akin/features/show_single_feed/presentation/widgets/comment_media.dart';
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
  });
}
