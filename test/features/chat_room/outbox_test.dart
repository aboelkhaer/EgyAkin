import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart' hide State;
import 'package:dio/dio.dart' show CancelToken;
import 'package:egy_akin/app/services/doctor_leftovers.dart';
import 'package:egy_akin/exports.dart' hide Order;
import 'package:egy_akin/features/chat/data/models/chat_api_models.dart';
import 'package:egy_akin/features/chat/data/services/chat_drafts.dart';
import 'package:egy_akin/features/chat/data/services/chat_outbox.dart';
import 'package:egy_akin/features/chat/data/services/chat_session_cleanup.dart';
import 'package:egy_akin/features/chat/data/services/kept_chats.dart';
import 'package:egy_akin/features/chat_room/domain/repositories/chat_room_repo.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_message_item.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_pending_send_store.dart';
import 'package:egy_akin/features/v4_mentions/data/mention.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../app/services/session_vault_test.dart' show FakeSecretStore;

class _Network extends Fake implements NetworkInfo {
  bool online = true;
  final changes = StreamController<bool>.broadcast();

  @override
  Future<bool> get isConnected async => online;

  @override
  Stream<bool> get onConnectivityChanged => changes.stream;
}

class _Server extends Fake implements ChatRoomRepository {
  final sent =
      <({String type, int chat, String? text, String? id, int files})>[];
  final deleted = <int>[];
  Failure? failure;
  Completer<void>? hold;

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
    sent.add((
      type: chatType,
      chat: contextId,
      text: content,
      id: clientId,
      files: images.length + voices.length + files.length,
    ));
    await hold?.future;
    if (failure case final failure?) return Left(failure);
    return Right(
      ChatMessageEnvelopeModelResponse(
        value: true,
        data: ChatMessageModel(id: sent.length, conversationId: contextId),
      ),
    );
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
}

const _private = ChatApiType.private;
const _group = ChatApiType.group;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final queue = ChatPendingSendStore.instance;
  late FakeSecretStore device;
  late Directory support;
  late _Network network;
  late _Server server;
  late ChatOutbox outbox;
  late DateTime now;
  int? doctor;

  Future<void> settle([int ms = 40]) =>
      Future<void>.delayed(Duration(milliseconds: ms));

  void write(
    String text, {
    String type = _private,
    int chat = 12,
    String? id,
    List<File> images = const [],
    ChatMessageStatus status = ChatMessageStatus.pending,
    int minute = 0,
  }) => queue.save(
    chatType: type,
    contextId: chat,
    entry: ChatPendingSendEntry(
      tempId: id ?? 'local_$text',
      previewText: text,
      timeLabel: '',
      status: status,
      createdAt: DateTime(2026, 12, 25, 10, minute),
      text: text,
      images: images,
    ),
  );

  List<ChatPendingSendEntry> unsent([String type = _private, int chat = 12]) =>
      queue.entriesFor(chatType: type, contextId: chat);

  ChatOutbox start() =>
      ChatOutbox(server, network, doctorId: () async => doctor);

  /// The app is killed and opened again.
  Future<void> restart() async {
    await settle();
    await outbox.close();
    queue.forget();
    ChatDrafts.instance.forget();
    outbox = start();
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    support = Directory.systemTemp.createTempSync('chats');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => support.path,
        );
    device = FakeSecretStore();
    network = _Network();
    server = _Server();
    now = DateTime(2026, 12, 25, 12);
    doctor = 5;
    GetIt.I.registerSingleton<KeptChats>(
      KeptChats(store: device, doctorId: () async => doctor, now: () => now),
    );
    outbox = start();
    await queue.ensureLoaded();
    await ChatDrafts.instance.ensureLoaded();
  });

  tearDown(() async {
    await outbox.close();
    await queue.clearAll();
    ChatDrafts.instance.forget(keep: false);
    await GetIt.I.reset();
    await settle();
    support.deleteSync(recursive: true);
  });

  group('one place sends every chat', () {
    test('written offline in two chats, sent after the app is opened again '
        'with no chat open, in order and under the same ids', () async {
      network.online = false;
      write('Second', minute: 2);
      write('First', minute: 1);
      write('To the group', type: _group, chat: 9);
      await outbox.submit(_private, 12, 'local_First');
      expect(server.sent, isEmpty);
      await restart();

      network.online = true;
      await outbox.flush();
      expect(
        [
          for (final m in server.sent)
            if (m.chat == 12) m.text,
        ],
        ['First', 'Second'],
      );
      expect(server.sent.map((m) => m.id).toSet(), {
        'local_First',
        'local_Second',
        'local_To the group',
      });
      await settle();
      expect(unsent(), isEmpty);
      expect(device.values, isEmpty);
    });

    test('the browser asks before the tab closes while a message is unsent, '
        'on its way or given back, not for a draft', () async {
      ChatDrafts.instance.keep(_private, 3, const ChatDraft('Half'));
      expect(queue.hasUnsent, isFalse);
      network.online = false;
      write('Hi');
      await outbox.flush();
      expect(queue.hasUnsent, isTrue);
      network.online = true;
      server.hold = Completer<void>();
      final sending = outbox.flush();
      await settle();
      expect(server.sent, hasLength(1));
      expect(queue.hasUnsent, isTrue);
      server.hold!.complete();
      await sending;
      expect(queue.hasUnsent, isFalse);

      server.failure = Failure(422, 'No.');
      write('Refused');
      await outbox.flush();
      expect(queue.hasUnsent, isTrue);
      outbox.discard(_private, 12, 'local_Refused');
      expect(queue.hasUnsent, isFalse);
    });

    test('the connection coming back sends them by itself', () async {
      network.online = false;
      write('Hi');
      await outbox.flush();
      expect(server.sent, isEmpty);
      network.online = true;
      network.changes.add(true);
      await settle();
      expect(server.sent.single.text, 'Hi');
      // Nothing waits: nothing watches the connection.
      expect(network.changes.hasListener, isFalse);
    });

    test('two calls at once send a message once', () async {
      write('Hi');
      await Future.wait([
        outbox.flush(),
        outbox.send(_private, 12, 'local_Hi'),
      ]);
      expect(server.sent, hasLength(1));
    });

    test('one that cannot leave holds back the ones after it', () async {
      server.failure = Failure(ResponseCode.sendTimeOut, 'x');
      write('First', minute: 1);
      write('Second', minute: 2);
      await outbox.flush();
      expect(server.sent.map((m) => m.text), ['First']);
      expect(unsent(), hasLength(2));
    });

    test('a refusal keeps its reason, after a restart too, and is not '
        'offered again', () async {
      server.failure = Failure(422, 'You are not in this chat any more.');
      write('Hi');
      await outbox.flush();
      await restart();
      await queue.ensureLoaded();
      final entry = unsent().single;
      expect(entry.status, ChatMessageStatus.failed);
      expect(entry.problem, 'You are not in this chat any more.');
      final shown = entry.toMessageItem();
      expect(shown.isNotSent, isTrue);
      expect(shown.canResend, isFalse);
      // It does not go by itself.
      await outbox.flush();
      expect(server.sent, hasLength(1));
    });

    test('a fault of the server says nothing and can be sent again', () async {
      server.failure = Failure(500, 'Server Error');
      write('Hi');
      await outbox.flush();
      expect(unsent().single.problem, isNull);
      expect(unsent().single.toMessageItem().canResend, isTrue);
    });

    test('a session that ended or too many requests: it waits', () async {
      for (final code in [401, 429, 503]) {
        server.failure = Failure(code, 'x');
        write('$code');
        await outbox.send(_private, 12, 'local_$code');
        expect(
          unsent().firstWhere((e) => e.text == '$code').status,
          ChatMessageStatus.pending,
        );
      }
    });

    test('a connection lost without a name is tried three times', () async {
      server.failure = Failure(ResponseCode.defaultError, 'x');
      write('Hi');
      for (var i = 0; i < 2; i++) {
        await outbox.send(_private, 12, 'local_Hi');
        expect(unsent().single.status, ChatMessageStatus.pending);
      }
      await outbox.send(_private, 12, 'local_Hi');
      expect(unsent().single.status, ChatMessageStatus.failed);
    });

    test('cancelled with its chat closed: the copy the server got is deleted, '
        'and the next try has a new id', () async {
      server.hold = Completer<void>();
      write('Look');
      final sending = outbox.send(_private, 12, 'local_Look');
      await settle();
      outbox.cancel(_private, 12, 'local_Look');
      server.hold!.complete();
      await sending;
      await settle();
      expect(server.deleted, [1]);
      server.hold = null;
      await outbox.submit(_private, 12, 'local_Look');
      expect(server.sent.map((m) => m.id).toSet(), hasLength(2));
      expect(unsent(), isEmpty);
    });
  });

  group('what is kept belongs to one doctor', () {
    setUp(() => network.online = false);

    test('a sign-out on purpose removes messages, files and drafts', () async {
      final picture = File('${support.path}/a.jpg')..writeAsStringSync('x');
      write('Hi', images: [picture]);
      ChatDrafts.instance.keep(_private, 3, const ChatDraft('Half a mess'));
      ChatDrafts.instance.flush();
      await settle();
      expect(device.values, hasLength(2));
      final folder = Directory('${support.path}/chat_pending_sends');
      expect(folder.listSync(recursive: true).whereType<File>(), isNotEmpty);

      ChatDrafts.instance.keep(_private, 3, const ChatDraft('Half a message'));
      await DoctorLeftovers.clearDrafts();
      await clearChatSessionOnSignOut();
      await settle(500);
      expect(device.values, isEmpty);
      expect(folder.existsSync(), isFalse);
      expect(unsent(), isEmpty);
      expect(ChatDrafts.instance.of(_private, 3), isNull);
    });

    test('a session that ended leaves them for the same doctor', () async {
      write('Hi');
      await settle();
      ChatDrafts.instance.keep(_private, 3, const ChatDraft('Half'));
      await clearChatSessionOnSignOut();
      doctor = null;
      await settle();
      await queue.ensureLoaded();
      expect(unsent(), isEmpty);

      doctor = 5;
      await queue.ensureLoaded();
      await ChatDrafts.instance.ensureLoaded();
      expect(unsent().single.text, 'Hi');
      expect(ChatDrafts.instance.of(_private, 3)!.text, 'Half');
    });

    test('a session that ends while a message is on its way deletes nothing, '
        'and the message goes again under the same id', () async {
      network.online = true;
      server.hold = Completer<void>();
      write('Hi');
      await settle();
      final sending = outbox.flush();
      await settle();
      expect(server.sent, hasLength(1));
      await clearChatSessionOnSignOut(); // No outbox is registered here.
      outbox.stop();
      server.hold!.complete();
      await sending;
      await settle();
      expect(server.deleted, isEmpty);

      await queue.ensureLoaded();
      await outbox.flush();
      expect(server.sent.map((m) => m.id), ['local_Hi', 'local_Hi']);
    });

    test('another doctor never sees or sends them', () async {
      write('Hi');
      ChatDrafts.instance.keep(_private, 3, const ChatDraft('Half'));
      ChatDrafts.instance.flush();
      await settle();
      // The website moved this browser to another account.
      doctor = 6;
      network.online = true;
      await outbox.flush();
      await ChatDrafts.instance.ensureLoaded();
      expect(server.sent, isEmpty);
      expect(unsent(), isEmpty);
      expect(ChatDrafts.instance.of(_private, 3), isNull);

      final settings = await SharedPreferences.getInstance();
      await DoctorLeftovers.claim(settings, 5);
      await DoctorLeftovers.claim(settings, 6);
      expect(device.values, isEmpty);
    });

    test('after seven days they are gone', () async {
      write('Hi');
      await restart();
      now = now.add(const Duration(days: 8));
      await queue.ensureLoaded();
      expect(unsent(), isEmpty);
      await GetIt.I<KeptChats>().purge();
      expect(device.values, isEmpty);
    });
  });

  group('files', () {
    test(
      'are kept beside the message, also when the app folder moved',
      () async {
        network.online = false;
        final picture = File('${support.path}/a.jpg')..writeAsStringSync('x');
        write('Look', images: [picture]);
        await settle();
        picture.deleteSync();
        await restart();

        // What an iOS update does.
        final moved = Directory('${support.path}/new')..createSync();
        Directory(
          '${support.path}/chat_pending_sends',
        ).renameSync('${moved.path}/chat_pending_sends');
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              const MethodChannel('plugins.flutter.io/path_provider'),
              (_) async => moved.path,
            );
        await queue.clearRootForTest();
        network.online = true;
        await outbox.flush();
        expect(server.sent.single.files, 1);
      },
    );

    test('that are gone are said, and the words stay', () async {
      network.online = false;
      final picture = File('${support.path}/a.jpg')..writeAsStringSync('x');
      write('Look', images: [picture]);
      await restart();
      Directory(
        '${support.path}/chat_pending_sends',
      ).deleteSync(recursive: true);
      network.online = true;
      await outbox.flush();
      expect(server.sent, isEmpty);
      final shown = unsent().single.toMessageItem();
      expect(shown.filesLost, isTrue);
      expect(shown.canResend, isFalse);
      expect(shown.text, 'Look');
    });
  });

  test('the queue of an older version is taken over once', () async {
    await settle();
    queue.forget();
    SharedPreferences.setMockInitialValues({
      'chat_pending_sends_v1': jsonEncode({
        'group:9': [
          {
            'tempId': 'local_1',
            'previewText': 'Old',
            'text': 'Old',
            'status': 'pending',
            'createdAt': '2026-12-25T09:00:00',
          },
        ],
      }),
    });
    await outbox.flush();
    expect(server.sent.single.text, 'Old');
    final settings = await SharedPreferences.getInstance();
    expect(settings.containsKey('chat_pending_sends_v1'), isFalse);
  });

  test('a draft comes back with its picked doctors and goes when it is '
      'empty', () async {
    const mona = Mention(userId: 71, text: '@Mona', start: 3);
    ChatDrafts.instance.keep(
      'case_group',
      4,
      const ChatDraft('Hi @Mona', [mona]),
    );
    await restart();
    await ChatDrafts.instance.ensureLoaded();
    final draft = ChatDrafts.instance.of(ChatApiType.caseGroup, 4)!;
    expect(draft.text, 'Hi @Mona');
    expect(draft.mentions, [mona]);
    ChatDrafts.instance.keep('case_group', 4, const ChatDraft(''));
    await settle();
    expect(device.values, isEmpty);
  });
}
