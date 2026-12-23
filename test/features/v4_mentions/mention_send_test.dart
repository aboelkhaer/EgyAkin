import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart' hide State;
import 'package:dio/dio.dart' show CancelToken;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/features/chat/data/models/chat_api_models.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_pending_send_store.dart';
import 'package:egy_akin/features/chat/data/services/chat_realtime_service.dart';
import 'package:egy_akin/features/chat_room/domain/repositories/chat_room_repo.dart';
import 'package:egy_akin/features/chat_room/presentation/cubit/chat_room_cubit.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_message_item.dart';
import 'package:egy_akin/features/show_single_feed/domain/usecases/get_post_by_id_usecase.dart';
import 'package:egy_akin/features/v4_invites/data/my_invite_store.dart';
import 'package:egy_akin/features/v4_mentions/data/mention.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../desktop_harness.dart';
import 'mention_fakes.dart';

const _mona = Mention(userId: 71, text: '@Mona Fathy', start: 7);

Map<String, dynamic> _contract(String name) =>
    jsonDecode(
          File('test/fixtures/api/v4/contract/$name.json').readAsStringSync(),
        )
        as Map<String, dynamic>;

class _TextPost extends Fake implements CreatePostWithTextInCommunityUsecase {
  final sent = <String>[];

  @override
  Future<Either<Failure, CreatePostInCommunityModelResponse>> execute(
    CreatePostWithTextInCommunityUsecaseInput input,
  ) async {
    sent.add(input.postContent);
    return Left(Failure(500, 'No'));
  }
}

class _ImagePost extends Fake
    implements CreatePostWithImageInCommunityUsecase {}

class _EditImage extends Fake implements EditPostWithImageInCommunityUsecase {}

class _EditText extends Fake implements EditPostWithTextInCommunityUsecase {}

class _Comments extends Fake implements GetCommentsInCommunityUsecase {
  @override
  Future<Either<Failure, GetCommentsInCommunityModelResponse>> execute(
    GetCommentsInCommunityUsecaseInput input,
  ) async => const Right(
    GetCommentsInCommunityModelResponse(
      data: PostCommentsData(currentPage: 1, lastPage: 1, data: []),
    ),
  );
}

class _CreateComment extends Fake
    implements CreateCommentOnPostInCommunityUsecase {
  final sent = <String>[];

  @override
  Future<Either<Failure, CreateCommentOnPostInCommunityModelResponse>> execute(
    CreateCommentOnPostInCommunityUsecaseInput input,
  ) async {
    sent.add(input.comment);
    return Right(
      CreateCommentOnPostInCommunityModelResponse.fromJson(
        _contract('mention-in-comment'),
      ),
    );
  }
}

class _LikeComment extends Fake
    implements AddLikeOrUnlikeOnCommentInCommunityUsecase {}

class _DeleteComment extends Fake
    implements DeleteCommentOnPostInCommunityUsecase {}

class _Reply extends Fake implements CreateReplyOnCommentInCommunityUsecase {}

class _Vote extends Fake implements AddVoteAndUnvoteUsecase {}

class _Option extends Fake implements AddOptionOnPollUsecase {}

class _Post extends Fake implements GetPostByIdUsecase {}

class _Realtime extends Fake implements ChatRealtimeService {
  final live = StreamController<ChatRealtimeEvent>.broadcast();

  @override
  Stream<ChatRealtimeEvent> get events => live.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      invocation.memberName == #isUserAppOnline ||
          invocation.memberName == #isViewingConversation
      ? false
      : invocation.memberName == #subscribedConversationId
      ? null
      : Future<void>.value();
}

class _Network extends Fake implements NetworkInfo {
  bool online = true;

  @override
  Future<bool> get isConnected async => online;

  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}

class _Repo extends Fake implements ChatRoomRepository {
  final sent = <String?>[];
  final edited = <String>[];

  @override
  Future<Either<Failure, ChatMessagesListModelResponse>> getMessages({
    required int contextId,
    required String chatType,
    int? before,
  }) async => const Right(
    ChatMessagesListModelResponse(value: true, data: [], conversationId: 5),
  );

  @override
  Future<Either<Failure, ChatMessageEnvelopeModelResponse>> sendMessage({
    required int contextId,
    required String chatType,
    String? content,
    int? replyToId,
    bool isForwarded = false,
    List<File> images = const [],
    List<File> voices = const [],
    List<int> voiceDurationsSeconds = const [],
    List<File> files = const [],
    String? clientId,
    CancelToken? cancelToken,
  }) async {
    sent.add(content);
    return _answer();
  }

  @override
  Future<Either<Failure, ChatMessageEnvelopeModelResponse>> editMessage({
    required int conversationId,
    required String chatType,
    required int messageId,
    required String content,
  }) async {
    edited.add(content);
    return _answer();
  }

  Either<Failure, ChatMessageEnvelopeModelResponse> _answer() {
    final json = _contract('mention-in-message');
    (json['data'] as Map<String, dynamic>).addAll({
      'conversation_id': 5,
      'sender': {'id': 7, 'name': 'Sara', 'lname': 'Elhosary'},
    });
    return Right(ChatMessageEnvelopeModelResponse.fromJson(json));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<Either<Failure, Never>>.value(Left(Failure(500, 'Not here')));
}

void main() {
  setUpAll(initializeDateFormatting);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pick(WidgetTester tester, Finder field) async {
    await tester.enterText(field, 'Thanks @Mo');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('mention-71')));
    await tester.pump();
    expect(
      tester
          .widget<EditableText>(
            find.descendant(of: field, matching: find.byType(EditableText)),
          )
          .controller
          .text,
      'Thanks @Mona Fathy ',
    );
  }

  group('names on the screen, tokens to the server:', () {
    setUp(() {
      sl
        ..registerSingleton<ChatRoomRepository>(FakeChatSearch())
        ..registerSingleton(MyInviteStore(FakeInviteApi()));
      PatientApiSwitch.apply(4);
    });
    tearDown(() async {
      PatientApiSwitch.apply(3);
      await sl.reset();
    });

    testWidgets('a post', (tester) async {
      final post = _TextPost();
      final cubit = CreatePostInCommunityCubit(
        _ImagePost(),
        post,
        _EditImage(),
        _EditText(),
      );
      addTearDown(cubit.close);
      await pumpDesktop(
        tester,
        const CreatePostInCommunityScreen(
          currentDoctorModel: DoctorModel(id: 7, firstName: 'Sara'),
          homeDataModel: HomeModelResponse(verified: true),
        ),
        providers: [
          BlocProvider<CreatePostInCommunityCubit>.value(value: cubit),
        ],
      );
      await pick(tester, find.byKey(const ValueKey('composer-text')));
      await cubit.createPostWithTextInCommunity(null, null);
      expect(post.sent.single.trim(), 'Thanks @[71]');
      expect(tester.takeException(), isNull);
    }, variant: desktopWidths);

    testWidgets('a comment', (tester) async {
      PermissionHelper.setGrantedForTest(AppPermissions.values.toSet());
      addTearDown(() => PermissionHelper.setGrantedForTest(const {}));
      final create = _CreateComment();
      final cubit = ShowSingleFeedCubit(
        _Comments(),
        _LikeComment(),
        create,
        _DeleteComment(),
        _Reply(),
        _Vote(),
        _Option(),
        _Post(),
      );
      addTearDown(cubit.close);
      await pumpDesktop(
        tester,
        const ShowSingleFeedScreen(
          homeDataModel: HomeModelResponse(verified: true),
          currentDoctorModel: DoctorModel(id: 7),
          feed: PostCommunityModel(id: 5, content: 'A post'),
          showPostFrom: 'community',
        ),
        providers: [BlocProvider<ShowSingleFeedCubit>.value(value: cubit)],
      );
      final bar = find.byType(WriteCommentInCommunity);
      await pick(
        tester,
        find.descendant(of: bar, matching: find.byType(TextField)),
      );
      await tester.tap(find.byIcon(Icons.send_rounded));
      await tester.pumpAndSettle();
      // The new comment is highlighted for a moment.
      await tester.pump(const Duration(seconds: 1));
      expect(create.sent, ['Thanks @[71]']);
      // The server's own text, which its mentions fit.
      expect(
        find.textContaining('please look', findRichText: true),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }, variant: desktopWidths);
  });

  group('a shown text', () {
    Future<List<InlineSpan>> spans(
      WidgetTester tester,
      List<Mention>? mentions,
    ) async {
      await pumpDesktop(
        tester,
        Scaffold(
          body: HashtagText(
            content: 'Thanks @Mona Fathy',
            mentions: mentions,
            currentDoctorModel: const DoctorModel(id: 7),
            homeDataModel: const HomeModelResponse(verified: true),
          ),
        ),
      );
      final found = <InlineSpan>[];
      for (final text in tester.widgetList<RichText>(find.byType(RichText))) {
        text.text.visitChildren((span) {
          found.add(span);
          return true;
        });
      }
      return found;
    }

    bool taps(InlineSpan span) =>
        span is TextSpan &&
        span.recognizer is TapGestureRecognizer &&
        span.toPlainText().contains('Mona Fathy');

    testWidgets('the name can be tapped only where the server names it', (
      tester,
    ) async {
      expect((await spans(tester, const [_mona])).any(taps), isTrue);
      // An older post or server: plain readable text.
      expect((await spans(tester, null)).any(taps), isFalse);
      expect(find.textContaining('@Mona', findRichText: true), findsWidgets);
      // A name that is not in the text links nothing.
      expect(
        (await spans(tester, const [
          Mention(userId: 72, text: '@Mona Adel', start: 7),
        ])).any(taps),
        isFalse,
      );
    }, variant: desktopWidths);
  });

  group('a group chat', () {
    late _Repo repo;
    late _Realtime realtime;
    late _Network network;
    late ChatRoomCubit cubit;

    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 60));

    ChatRoomCubit open() => ChatRoomCubit(repo, realtime, network)
      ..init(
        contextId: 5,
        chatType: ChatApiType.group,
        currentUserId: 7,
        conversationId: 5,
      );

    List<ChatMessageItem> messages() => cubit.state.maybeMap(
      loaded: (state) => state.messages,
      orElse: () => const [],
    );

    setUp(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      repo = _Repo();
      realtime = _Realtime();
      network = _Network();
      cubit = open();
      await settle();
    });
    tearDown(() async {
      await cubit.close();
      for (final entry in ChatPendingSendStore.instance.entriesFor(
        chatType: ChatApiType.group,
        contextId: 5,
      )) {
        ChatPendingSendStore.instance.remove(
          chatType: ChatApiType.group,
          contextId: 5,
          tempId: entry.tempId,
        );
      }
    });

    test('the bubble shows the name, the server gets the token', () async {
      final sending = cubit.sendMessage(
        text: 'Thanks @Mona Fathy',
        sentText: 'Thanks @[71]',
      );
      expect(messages().single.text, 'Thanks @Mona Fathy');
      await sending;
      await settle();
      expect(repo.sent, ['Thanks @[71]']);
      expect(messages().single.text, 'Thanks @Mona Fathy');
      expect(messages().single.mentions!.single.userId, 71);
    });

    test('a live edit leaves the names tappable', () async {
      await cubit.sendMessage(
        text: 'Thanks @Mona Fathy',
        sentText: 'Thanks @[71]',
      );
      await settle();
      realtime.live.add(
        const ChatMessageUpdatedEvent(
          ChatMessageModel(
            id: 9001,
            conversationId: 5,
            sender: ChatUserModel(id: 7),
            content: 'Thanks @Mona Fathy!',
          ),
        ),
      );
      await settle();
      expect(messages().single.text, 'Thanks @Mona Fathy!');
      expect(messages().single.mentions, hasLength(1));
    });

    test('an edit sends the token and keeps the name', () async {
      await cubit.sendMessage(text: 'Thanks');
      await settle();
      cubit.setEditing(messages().single);
      final error = await cubit.editMessage(
        'Thanks @Mona Fathy',
        sentText: 'Thanks @[71]',
      );
      expect(error, isNull);
      expect(repo.edited, ['Thanks @[71]']);
      expect(messages().single.text, 'Thanks @Mona Fathy');
      expect(messages().single.mentions, hasLength(1));
    });

    test('written offline: still a name after the chat is opened again, '
        'and a token once sent', () async {
      network.online = false;
      await cubit.sendMessage(
        text: 'Thanks @Mona Fathy',
        sentText: 'Thanks @[71]',
      );
      await settle();
      expect(repo.sent, isEmpty);
      await cubit.close();
      network.online = true;
      cubit = open();
      await settle();
      await settle();
      expect(messages().single.text, 'Thanks @Mona Fathy');
      expect(repo.sent, ['Thanks @[71]']);
    });
  });
}
