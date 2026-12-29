import 'dart:io';

import 'package:dartz/dartz.dart' hide State;
import 'package:dio/dio.dart' show CancelToken;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat/data/models/chat_api_models.dart';
import 'package:egy_akin/features/chat/data/services/chat_drafts.dart';
import 'package:egy_akin/features/chat/data/services/chat_realtime_service.dart';
import 'package:egy_akin/features/chat_room/domain/repositories/chat_room_repo.dart';
import 'package:egy_akin/features/chat_room/presentation/cubit/chat_room_cubit.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_message_item.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_pending_send_store.dart';
import 'package:egy_akin/features/chat_room/presentation/pages/chat_room_screen.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_emoji_panel.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_input_bar.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_message_list.dart';
import 'package:egy_akin/features/chat_room/presentation/widgets/chat_reply_banner.dart';
import 'package:egy_akin/features/inbox/data/models/inbox_thread.dart';
import 'package:egy_akin/features/inbox/presentation/widgets/desktop/desktop_inbox_list.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../desktop_harness.dart';

class _Server extends Fake implements ChatRoomRepository {
  final sent = <String?>[];
  final edited = <String>[];
  Failure? failure;

  @override
  Future<Either<Failure, ChatMessagesListModelResponse>> getMessages({
    required int contextId,
    required String chatType,
    int? before,
  }) async => Right(
    ChatMessagesListModelResponse(
      value: true,
      conversationId: 5,
      data: before != null
          ? const []
          : [
              ChatMessageModel(
                id: 1,
                conversationId: 5,
                content: 'Potassium is 6.1',
                createdAt: DateTime.now().toUtc().toIso8601String(),
                sender: const ChatUserModel(id: 7, name: 'Sara'),
              ),
            ],
    ),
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
    if (failure case final failure?) return Left(failure);
    return Right(
      ChatMessageEnvelopeModelResponse(
        value: true,
        data: ChatMessageModel(
          id: 100 + sent.length,
          conversationId: 5,
          content: content,
          createdAt: DateTime.now().toUtc().toIso8601String(),
          sender: const ChatUserModel(id: 7, name: 'Sara'),
        ),
      ),
    );
  }

  @override
  Future<Either<Failure, ChatMessageEnvelopeModelResponse>> editMessage({
    required int conversationId,
    required String chatType,
    required int messageId,
    required String content,
  }) async {
    edited.add(content);
    if (failure case final failure?) return Left(failure);
    return const Right(ChatMessageEnvelopeModelResponse(value: true));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<Either<Failure, Never>>.value(Left(Failure(500, 'Not here')));
}

class _Realtime extends Fake implements ChatRealtimeService {
  @override
  Stream<ChatRealtimeEvent> get events => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      const {
        #isUserAppOnline,
        #isViewingConversation,
      }.contains(invocation.memberName)
      ? false
      : invocation.memberName == #subscribedConversationId
      ? null
      : Future<void>.value();
}

class _Network extends Fake implements NetworkInfo {
  @override
  Future<bool> get isConnected async => true;

  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}

const _group = ChatApiType.group;

void main() {
  late _Server server;
  late ChatRoomCubit cubit;

  final box = find.byType(TextField);
  String text(WidgetTester tester) =>
      tester.widget<TextField>(box).controller!.text;
  Future<void> send(WidgetTester tester) async {
    tester.widget<ChatInputBar>(find.byType(ChatInputBar)).onSendText();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> open(WidgetTester tester) async {
    cubit = ChatRoomCubit(server, _Realtime(), _Network())
      ..init(
        contextId: 5,
        chatType: _group,
        currentUserId: 7,
        conversationId: 5,
      );
    await pumpDesktop(
      tester,
      ChatRoomScreen(
        key: UniqueKey(),
        currentDoctorModel: const DoctorModel(id: 7),
        homeDataModel: const HomeModelResponse(verified: true),
        peerDisplayName: 'Mansoura Nephrology',
        chatType: _group,
        contextId: 5,
        conversationId: 5,
        onClose: () {},
      ),
      providers: [BlocProvider<ChatRoomCubit>.value(value: cubit)],
    );
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    // Its last steps wait for time to pass, which only a pump does here.
    unawaited(cubit.close());
    await tester.pump(const Duration(seconds: 2));
  }

  Future<void> edit(WidgetTester tester) async {
    await tester.longPress(
      find.textContaining('Potassium', findRichText: true).first,
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.text('Edit'));
    // The menu closes first.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  setUpAll(initializeDateFormatting);
  setUp(() => server = _Server());
  tearDown(() {
    ChatPendingSendStore.instance.forget();
    ChatDrafts.instance.forget(keep: false);
  });

  testWidgets('on a phone the emoji panel keeps a keyboard height after a '
      'wrong inset from the system', (tester) async {
    cubit = ChatRoomCubit(server, _Realtime(), _Network())
      ..init(
        contextId: 5,
        chatType: _group,
        currentUserId: 7,
        conversationId: 5,
      );
    const size = Size(390, 844);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          BlocProvider<ChatRoomCubit>.value(value: cubit),
        ],
        child: ScreenUtilInit(
          designSize: responsiveDesignSize(size),
          builder: (_, __) => const MaterialApp(
            home: ChatRoomScreen(
              currentDoctorModel: DoctorModel(id: 7),
              homeDataModel: HomeModelResponse(verified: true),
              peerDisplayName: 'Mansoura Nephrology',
              chatType: _group,
              contextId: 5,
              conversationId: 5,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    final bar = find.byType(ChatInputBar);
    final resting = tester.getRect(bar);
    final line =
        tester.getSize(find.byKey(const ValueKey('chat-emergency-line')));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pump();
    expect(tester.getSize(bar).height, closeTo(resting.height - line.height, 0.1));
    // On the way down the composer stops at its resting place.
    tester.view.viewInsets = FakeViewPadding(bottom: line.height / 2);
    await tester.pump();
    expect(tester.getRect(bar).top, closeTo(resting.top, 0.1));
    tester.view.resetViewInsets();
    await tester.pump();
    expect(tester.getRect(bar), resting);

    tester.view.viewInsets = const FakeViewPadding(bottom: 55000);
    tester.view.resetViewInsets();
    await tester.pump();

    tester.widget<ChatInputBar>(find.byType(ChatInputBar)).onEmoji!();
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    final panel = tester.getRect(find.byType(ChatEmojiPanel));
    expect(panel.height, lessThanOrEqualTo(size.height / 2));
    expect(panel.bottom, closeTo(size.height, 1));
    expect(tester.takeException(), isNull);
    await close(tester);
  });

  testWidgets('a half-written message is there when the chat opens again, '
      'and gone once sent', (tester) async {
    await open(tester);
    await tester.enterText(box, 'Give 10 ml of');
    await close(tester);
    await open(tester);
    expect(text(tester), 'Give 10 ml of');
    await send(tester);
    expect(server.sent, ['Give 10 ml of']);
    expect(text(tester), isEmpty);
    expect(ChatDrafts.instance.of(_group, 5), isNull);
    await close(tester);
  }, variant: desktopWidths);

  testWidgets('editing an old message gives the unfinished one back, after '
      'a save and after a cancel', (tester) async {
    await open(tester);
    await tester.enterText(box, 'Half');
    await edit(tester);
    expect(text(tester), 'Potassium is 6.1');
    expect(ChatDrafts.instance.of(_group, 5)!.text, 'Half');
    await tester.enterText(box, 'Potassium is 5.1');
    await send(tester);
    expect(server.edited, ['Potassium is 5.1']);
    expect(text(tester), 'Half');

    await edit(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(ChatReplyBanner),
        matching: find.byIcon(Icons.close_rounded),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(cubit.editingMessage, isNull);
    expect(server.edited, hasLength(1));
    expect(text(tester), 'Half');
    await close(tester);
  }, variant: desktopWidths);

  testWidgets('a swipe to answer during an edit ends the edit', (tester) async {
    await open(tester);
    await tester.enterText(box, 'Half');
    await edit(tester);
    final list = tester.widget<ChatMessageList>(find.byType(ChatMessageList));
    list.onSwipeToReply!(list.messages.single);
    await tester.pump(const Duration(seconds: 1));
    expect(cubit.editingMessage, isNull);
    expect(cubit.replyToMessage, isNotNull);
    expect(text(tester), 'Half');
    await close(tester);
  }, variant: desktopWidths);

  testWidgets('an edit that is not saved keeps its words', (tester) async {
    await open(tester);
    await edit(tester);
    server.failure = Failure(500, 'x');
    await tester.enterText(box, 'Potassium is 5.1');
    await send(tester);
    expect(text(tester), 'Potassium is 5.1');
    expect(cubit.editingMessage, isNotNull);
    await tester.pump(const Duration(seconds: 5));
    await close(tester);
  }, variant: desktopWidths);

  testWidgets('letters are counted near the limit, and a longer message '
      'stays in the box', (tester) async {
    await open(tester);
    final count = find.byKey(const ValueKey('chat-letter-count'));
    await tester.enterText(box, 'a' * 4500);
    await tester.pump();
    expect(count, findsNothing);
    // An emoji is one letter for the server and two for Dart.
    await tester.enterText(box, '${'a' * 4999}😀');
    await tester.pump();
    expect(find.text('5,000 / 5,000'), findsOneWidget);
    expect(find.text(AppStrings.chatMessageTooLong), findsNothing);
    await tester.enterText(box, 'a' * 5001);
    await tester.pump();
    expect(find.text(AppStrings.chatMessageTooLong), findsOneWidget);
    await send(tester);
    expect(server.sent, isEmpty);
    expect(text(tester), hasLength(5001));
    await close(tester);
  }, variant: desktopWidths);

  testWidgets('a refused message says why and gives its words back', (
    tester,
  ) async {
    server.failure = Failure(422, 'This message cannot be sent here.');
    await open(tester);
    await tester.enterText(box, 'Hello');
    await send(tester);
    expect(find.text('This message cannot be sent here.'), findsOneWidget);
    expect(find.text('Resend'), findsNothing);
    await tester.enterText(box, 'More');
    await tester.tap(find.text(AppStrings.chatWriteAgain));
    await tester.pump(const Duration(seconds: 1));
    expect(text(tester), 'Hello\nMore');
    expect(find.text('This message cannot be sent here.'), findsNothing);
    expect(
      ChatPendingSendStore.instance.entriesFor(chatType: _group, contextId: 5),
      isEmpty,
    );
    await close(tester);
  }, variant: desktopWidths);

  testWidgets('the chats list shows a draft, and before it a message that '
      'was not sent', (tester) async {
    await pumpDesktop(
      tester,
      Scaffold(
        body: DesktopInboxList(
          threads: const [
            InboxThread(
              id: 'chat-2',
              title: 'Mansoura Nephrology',
              subtitle: '',
              preview: 'New slides?',
              timeLabel: '14m',
              initials: 'MN',
              kind: InboxThreadKind.group,
              filter: InboxFilter.groups,
              source: 'chat',
              chatType: 'group',
              contextId: 5,
            ),
          ],
          selectedThreadId: null,
          filters: const [],
          onSearch: () {},
          onCompose: (_) {},
          onThreadTap: (_) {},
          onThreadMenu: (_, _) {},
          archivedCount: 0,
          onOpenArchived: () {},
        ),
      ),
    );
    final kept = find.byKey(const ValueKey('inbox-kept-line'));
    expect(kept, findsNothing);
    ChatDrafts.instance.keep(_group, 5, const ChatDraft('Give 10 ml'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('Draft: ', findRichText: true), findsOneWidget);
    expect(find.textContaining('New slides?'), findsNothing);

    ChatPendingSendStore.instance.save(
      chatType: _group,
      contextId: 5,
      entry: ChatPendingSendEntry(
        tempId: 'local_1',
        previewText: 'Hello',
        text: 'Hello',
        timeLabel: '',
        status: ChatMessageStatus.pending,
        createdAt: DateTime.now(),
      ),
    );
    await tester.pump();
    expect(
      find.textContaining('Not sent: ', findRichText: true),
      findsOneWidget,
    );
    ChatPendingSendStore.instance.remove(
      chatType: _group,
      contextId: 5,
      tempId: 'local_1',
    );
    ChatDrafts.instance.keep(_group, 5, const ChatDraft(''));
    await tester.pump(const Duration(milliseconds: 500));
    expect(kept, findsNothing);
  }, variant: desktopWidths);
}
