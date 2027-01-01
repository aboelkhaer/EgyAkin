import 'dart:io';

import 'package:dartz/dartz.dart' hide State;
import 'package:dio/dio.dart' show CancelToken;
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat/data/models/chat_api_models.dart';
import 'package:egy_akin/features/chat/data/services/chat_realtime_service.dart';
import 'package:egy_akin/features/chat_room/domain/repositories/chat_room_repo.dart';
import 'package:egy_akin/features/chat_room/presentation/cubit/chat_room_cubit.dart';
import 'package:egy_akin/features/chat_room/presentation/cubit/chat_room_state.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_message_item.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_pending_send_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Realtime extends Fake implements ChatRealtimeService {
  _Realtime([this.events = const Stream.empty()]);

  @override
  final Stream<ChatRealtimeEvent> events;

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
  @override
  Future<bool> get isConnected async => true;

  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}

/// A server that keeps one message per `client_id`, as the real one does, and
/// can lose its answer on the way back.
class _Server extends Fake implements ChatRoomRepository {
  final Map<String, ChatMessageModel> kept = {};
  final asked = <String?>[];
  final deleted = <int>[];

  /// Messages before those in [kept], and how many one answer holds.
  List<ChatMessageModel> older = const [];
  Completer<void>? holdEdit;
  Failure? lost;
  Completer<void>? hold;

  @override
  Future<Either<Failure, ChatMessagesListModelResponse>> getMessages({
    required int contextId,
    required String chatType,
    int? before,
  }) async => Right(
    ChatMessagesListModelResponse(
      value: true,
      data: before == null ? kept.values.toList() : older,
      hasMore: before == null && older.isNotEmpty,
      conversationId: 5,
    ),
  );

  @override
  Future<Either<Failure, ChatMessageEnvelopeModelResponse>> editMessage({
    required int conversationId,
    required String chatType,
    required int messageId,
    required String content,
  }) async {
    await holdEdit?.future;
    return Left(Failure(403, 'Too late to change it'));
  }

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
    asked.add(clientId);
    final message = kept.putIfAbsent(
      clientId!,
      () => ChatMessageModel(
        id: 100 + kept.length,
        conversationId: 5,
        content: content,
        createdAt: DateTime.now().toUtc().toIso8601String(),
        sender: const ChatUserModel(id: 7, name: 'Sara'),
      ),
    );
    await hold?.future;
    if (lost case final failure?) return Left(failure);
    return Right(ChatMessageEnvelopeModelResponse(value: true, data: message));
  }

  @override
  Future<Either<Failure, ChatEnvelopeModel>> deleteMessage({
    required int conversationId,
    required int messageId,
    bool forEveryone = false,
  }) async {
    deleted.add(messageId);
    return const Right(ChatEnvelopeModel(value: true));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<Either<Failure, Never>>.value(Left(Failure(500, 'Not here')));
}

void main() {
  late _Server server;
  late ChatRoomCubit cubit;

  Future<void> settle([int ms = 60]) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  late StreamController<ChatRealtimeEvent> live;

  ChatRoomCubit open() => ChatRoomCubit(
    server,
    _Realtime(live.stream),
    _Network(),
  )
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

  List<ChatPendingSendEntry> queued() => ChatPendingSendStore.instance
      .entriesFor(chatType: ChatApiType.group, contextId: 5);

  setUpAll(initializeDateFormatting);
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    server = _Server();
    live = StreamController.broadcast();
    addTearDown(live.close);
    cubit = open();
    await settle();
  });
  tearDown(() async {
    await cubit.close();
    for (final entry in queued()) {
      ChatPendingSendStore.instance.remove(
        chatType: ChatApiType.group,
        contextId: 5,
        tempId: entry.tempId,
      );
    }
  });

  test('an answer lost on the way: the app sends again by itself and the '
      'message is there once', () async {
    server.lost = Failure(ResponseCode.recieveTimeOut, 'Time out');
    await cubit.sendMessage(text: 'Potassium is 6.1');
    await settle();
    expect(messages().single.status, ChatMessageStatus.pending);

    // The list is read again before the second try, so it holds the message.
    await cubit.loadMessages(refresh: false);
    server.lost = null;
    await settle(2300);

    expect(server.asked, hasLength(2));
    expect(server.asked.toSet(), hasLength(1));
    expect(server.kept, hasLength(1));
    expect(messages().single.id, '100');
    expect(messages().single.text, 'Potassium is 6.1');
    expect(queued(), isEmpty);
  });

  test('a failed message sent again by hand keeps its id', () async {
    server.lost = Failure(500, 'No');
    await cubit.sendMessage(text: 'Hello');
    await settle();
    expect(messages().single.status, ChatMessageStatus.failed);
    server.lost = null;
    await cubit.resendMessage(messages().single.clientTempId!);
    expect(server.asked.toSet(), hasLength(1));
    expect(server.asked, hasLength(2));
    expect(messages(), hasLength(1));
  });

  test('the id survives closing the chat', () async {
    server.lost = Failure(500, 'No');
    await cubit.sendMessage(text: 'Hello');
    await settle();
    await cubit.close();
    server.lost = null;
    cubit = open();
    await settle();
    await cubit.resendMessage(
      messages().firstWhere((m) => m.clientTempId != null).clientTempId!,
    );
    await settle();
    expect(server.asked, hasLength(2));
    expect(server.asked.toSet(), hasLength(1));
    expect(messages(), hasLength(1));
  });

  test('two messages have two ids', () async {
    await cubit.sendMessage(text: 'Same');
    await settle();
    await cubit.sendMessage(text: 'Same');
    await settle();
    expect(server.asked.toSet(), hasLength(2));
    expect(messages(), hasLength(2));
  });

  test('sent again after a cancel it is a new message, because the first '
      'copy is deleted', () async {
    server.hold = Completer<void>();
    await cubit.sendMessage(text: 'Look', images: [File('/tmp/none.jpg')]);
    await settle();
    final tempId = messages().single.clientTempId!;
    cubit.cancelSend(tempId);
    server.hold!.complete();
    await settle();
    expect(server.deleted, [100]);

    server.hold = null;
    await cubit.resendMessage(tempId);
    expect(server.asked.toSet(), hasLength(2));
    expect(messages().single.id, '101');
  });

  test('after a cancel the next message with a picture is not taken for the '
      'cancelled one', () async {
    server.hold = Completer<void>();
    await cubit.sendMessage(text: 'First', images: [File('/tmp/none.jpg')]);
    await settle();
    final cancelled = server.asked.single!;
    cubit.cancelSend(messages().single.clientTempId!);
    await cubit.sendMessage(text: 'Second', images: [File('/tmp/two.jpg')]);
    await settle();

    void arrives(int id, String clientId) => live.add(
      ChatMessageSentEvent(
        ChatMessageModel(
          id: id,
          conversationId: 5,
          sender: const ChatUserModel(id: 7, name: 'Sara'),
          attachments: const [ChatAttachmentModel(id: 1, type: 'image')],
        ),
        clientId: clientId,
      ),
    );
    arrives(501, 'of_another_phone');
    await settle();
    expect(server.deleted, isEmpty);
    arrives(502, cancelled);
    await settle();
    expect(server.deleted, [502]);
    server.hold!.complete();
    await settle();
  });

  List<ChatMessageModel> texts(List<int> ids) => [
    for (final id in ids)
      ChatMessageModel(
        id: id,
        conversationId: 5,
        content: 'Message $id',
        // Young enough to be corrected.
        createdAt: DateTime.now()
            .toUtc()
            .subtract(Duration(seconds: 60 - id))
            .toIso8601String(),
        sender: const ChatUserModel(id: 7, name: 'Sara'),
      ),
  ];

  test('a quiet reload keeps the older page already read', () async {
    server
      ..kept.addAll({for (final m in texts([11, 12])) '${m.id}': m})
      ..older = texts([9, 10]);
    await cubit.loadMessages(refresh: false);
    await cubit.loadOlderMessages();
    expect(messages().map((m) => m.id), ['9', '10', '11', '12']);
    await cubit.loadMessages(refresh: false);
    expect(messages().map((m) => m.id), ['9', '10', '11', '12']);
  });

  test('a refused edit brings the old words back, also after the list was '
      'read again', () async {
    server.kept.addAll({for (final m in texts([11, 12])) '${m.id}': m});
    await cubit.loadMessages(refresh: false);
    cubit.setEditing(messages().first);
    server.holdEdit = Completer<void>();
    final saving = cubit.editMessage('Other words');
    await settle();
    expect(messages().first.text, 'Other words');
    server.kept.addAll({for (final m in texts([13])) '${m.id}': m});
    await cubit.loadMessages(refresh: false);
    server.holdEdit!.complete();
    expect(await saving, isNotNull);
    expect(messages().map((m) => m.text), [
      'Message 11',
      'Message 12',
      'Message 13',
    ]);
  });

  test('the saved queue keeps the id, and an older one gets its own', () {
    final entry = ChatPendingSendEntry(
      tempId: 'local_1',
      clientId: 'local_2',
      previewText: 'Hi',
      timeLabel: '',
      status: ChatMessageStatus.pending,
      createdAt: DateTime(2026),
    );
    expect(ChatPendingSendEntry.fromJson(entry.toJson())!.clientId, 'local_2');
    expect(
      entry.copyWithStatus(ChatMessageStatus.failed).clientId,
      'local_2',
    );
    expect(entry.copyWith(timeLabel: 'x').clientId, 'local_2');
    expect(entry.copyWithFiles().clientId, 'local_2');
    final old = entry.toJson()..remove('clientId');
    expect(ChatPendingSendEntry.fromJson(old)!.clientId, 'local_1');
  });
}
