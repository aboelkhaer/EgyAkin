import 'dart:async';

import 'package:dio/dio.dart' show CancelToken;
import 'package:egy_akin/app/network/network_info.dart';
import 'package:egy_akin/app/network/api_error_handler.dart';
import 'package:egy_akin/app/network/failure.dart';
import 'package:egy_akin/features/chat/data/models/chat_api_models.dart';
import 'package:egy_akin/features/chat/data/services/chat_drafts.dart';
import 'package:egy_akin/features/chat_room/domain/repositories/chat_room_repo.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_message_item.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_pending_send_store.dart';
import 'package:egy_akin/features/inbox/presentation/cubit/inbox_cubit.dart';
import 'package:egy_akin/features/v4_form/data/browser_leave_warning.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

enum ChatSendStep {
  sending,
  sent,

  /// Could not leave the device: it goes by itself later.
  waiting,

  /// The server refused it, or failed: it waits for the doctor.
  failed,
  cancelled,
}

/// What happened to one message on its way out.
class ChatSendEvent {
  ChatSendEvent(
    this.step, {
    required this.chatType,
    required this.contextId,
    required this.entry,
    this.response,
    this.failure,
  });

  final ChatSendStep step;
  final String chatType;
  final int contextId;
  final ChatPendingSendEntry entry;

  /// The server's answer to [ChatSendStep.sent], and to a cancelled message
  /// that reached it all the same.
  final ChatMessageEnvelopeModelResponse? response;
  final Failure? failure;

  /// Set by the open chat this message belongs to.
  bool handled = false;
}

/// The one place chat messages are sent from, whatever chat or page is open.
/// The queue is [ChatPendingSendStore]; an open chat shows what [events] tell.
///
/// Every try of a message carries the same id, so an answer lost on the way
/// does not send it twice; after a cancel it is a new message.
class ChatOutbox {
  ChatOutbox(
    this._repository,
    this._network, {
    Future<int?> Function()? doctorId,
  }) : _signedInDoctor = doctorId {
    // In a browser the queue lives in the tab: a refresh keeps it, closing
    // the tab does not. A draft alone does not ask.
    _leaving = BrowserLeaveWarning(() => !_closed && _store.hasUnsent);
  }

  late final BrowserLeaveWarning _leaving;

  final ChatRoomRepository _repository;
  final NetworkInfo _network;
  final Future<int?> Function()? _signedInDoctor;

  /// Letters in one message, as the server counts them.
  static const maxLetters = 5000;

  /// Pictures, voice notes and files in one message.
  static const maxFiles = 10;

  static int lettersOf(String text) => text.runes.length;

  static const _signedOut = 'signed_out';

  /// Waits between tries while the messages cannot leave the device.
  static const _waits = [2, 5, 15, 30, 60];

  /// A lost connection the app cannot name (browsers say no more) is tried
  /// this often before the message is given back to the doctor.
  static const _maxUnnamed = 3;

  // Sync: a chat has the news before the call that caused it returns.
  final _events = StreamController<ChatSendEvent>.broadcast(sync: true);
  Stream<ChatSendEvent> get events => _events.stream;

  final Map<String, Future<void>> _running = {};
  final Map<String, CancelToken> _tokens = {};
  final Map<String, int> _unnamed = {};
  StreamSubscription<bool>? _online;
  Timer? _again;
  int _tries = 0;
  Future<void>? _flushing;
  bool _closed = false;

  ChatPendingSendStore get _store => ChatPendingSendStore.instance;

  bool isSending(String tempId) => _running.containsKey(tempId);

  /// Sends everything that waits. Called at the start, when the app comes
  /// back, and by the connection itself.
  Future<void> flush() =>
      _flushing ??= _flush().whenComplete(() => _flushing = null);

  Future<void> _flush() async {
    await _store.ensureLoaded();
    if (_closed || _store.waiting.isEmpty) return _rest();
    if (await _network.isConnected) {
      // Chat by chat, so a large file holds back its own chat only.
      await Future.wait([
        for (final chat in _store.waiting) _sendInOrder(chat),
      ]);
    }
    _rest();
  }

  Future<void> _sendInOrder(List<ChatPendingSend> chat) async {
    for (final (:chatType, :contextId, :entry) in chat) {
      await send(chatType, contextId, entry.tempId);
      final now = _store.entry(chatType, contextId, entry.tempId);
      // Still no way out: the ones after it would overtake it.
      if (now?.status == ChatMessageStatus.pending) return;
    }
  }

  /// A message the doctor just wrote, or asked to be sent again.
  Future<void> submit(String chatType, int contextId, String tempId) async {
    if (!await _network.isConnected) {
      _settle(
        ChatSendStep.waiting,
        chatType,
        contextId,
        tempId,
        ChatMessageStatus.pending,
      );
      return _rest();
    }
    await send(chatType, contextId, tempId);
    // The connection works: whatever waited behind goes too.
    if (_store.entry(chatType, contextId, tempId) == null &&
        _store.waiting.isNotEmpty) {
      unawaited(flush());
    }
  }

  Future<void> send(String chatType, int contextId, String tempId) async {
    final running = _running[tempId];
    if (running != null) {
      // Sent again right after a cancel: once the cancelled try is over.
      if (!(_tokens[tempId]?.isCancelled ?? false)) return running;
      await running;
      if (_running[tempId] case final other?) return other;
    }
    final entry = _store.entry(chatType, contextId, tempId);
    if (entry == null || _closed) return;
    final token = _tokens[tempId] = CancelToken();
    final work = _running[tempId] = _send(chatType, contextId, entry, token);
    try {
      await work;
    } finally {
      _running.remove(tempId);
      _tokens.remove(tempId);
    }
  }

  Future<void> _send(
    String chatType,
    int contextId,
    ChatPendingSendEntry entry,
    CancelToken token,
  ) async {
    final tempId = entry.tempId;
    // Never one doctor's words under another one's name.
    final doctorId = _signedInDoctor;
    if (doctorId != null) {
      final id = await doctorId();
      if (id == null || (_store.doctorId ?? id) != id) return;
    }
    if (_store.entry(chatType, contextId, tempId) == null) return;
    _settle(
      ChatSendStep.sending,
      chatType,
      contextId,
      tempId,
      ChatMessageStatus.sending,
    );

    final result = await _repository.sendMessage(
      contextId: contextId,
      chatType: chatType,
      content: entry.text,
      replyToId: entry.replyToId,
      images: entry.images,
      voices: entry.voices,
      voiceDurationsSeconds: _seconds(entry),
      files: entry.files,
      clientId: entry.clientId,
      cancelToken: token,
    );

    // The session ended, the doctor cancelled nothing: a copy the server got
    // stays, and a kept message goes again under the same id.
    if (token.cancelError?.error == _signedOut) return;
    if (token.isCancelled) {
      _emit(
        ChatSendEvent(
          ChatSendStep.cancelled,
          chatType: chatType,
          contextId: contextId,
          entry: entry,
          response: result.fold((_) => null, (response) => response),
        ),
      );
      return;
    }

    await result.fold(
      (failure) => _failed(chatType, contextId, tempId, failure),
      (response) async {
        if (response.value == false) {
          _settle(
            ChatSendStep.failed,
            chatType,
            contextId,
            tempId,
            ChatMessageStatus.failed,
            problem: response.message,
          );
          return;
        }
        _tries = 0;
        _unnamed.remove(tempId);
        _store.remove(chatType: chatType, contextId: contextId, tempId: tempId);
        _emit(
          ChatSendEvent(
            ChatSendStep.sent,
            chatType: chatType,
            contextId: contextId,
            entry: entry,
            response: response,
          ),
        );
      },
    );
  }

  Future<void> _failed(
    String chatType,
    int contextId,
    String tempId,
    Failure failure,
  ) async {
    final code = failure.code;
    debugPrint('Chat message not sent: code=$code');
    var later = switch (code) {
      ResponseCode.noInternetConnection ||
      ResponseCode.connectTimeout ||
      ResponseCode.sendTimeOut ||
      ResponseCode.recieveTimeOut => true,
      // Too many at once, an update of the server, or a session that ended:
      // nothing is wrong with the message.
      429 || 401 || 502 || 503 || 504 => true,
      _ => false,
    };
    if (code == ResponseCode.defaultError) {
      final times = _unnamed[tempId] = (_unnamed[tempId] ?? 0) + 1;
      later = times < _maxUnnamed || !await _network.isConnected;
    }
    if (later) {
      _settle(
        ChatSendStep.waiting,
        chatType,
        contextId,
        tempId,
        ChatMessageStatus.pending,
        failure: failure,
      );
      return _rest();
    }
    _unnamed.remove(tempId);
    _settle(
      ChatSendStep.failed,
      chatType,
      contextId,
      tempId,
      ChatMessageStatus.failed,
      failure: failure,
      // A fault of the server's own is not a reason a doctor can act on.
      problem: code >= 400 && code < 500 ? failure.message : null,
      refused: code == 422 || code == 413,
    );
  }

  /// Stops the try that is running, if any. The next one is a new message:
  /// under the old id the server would answer with the copy of this one.
  void cancel(String chatType, int contextId, String tempId) {
    _tokens[tempId]?.cancel('upload_cancelled');
    final entry = _store.entry(chatType, contextId, tempId);
    if (entry == null) return;
    _store.save(
      chatType: chatType,
      contextId: contextId,
      entry: entry
          .copyWithStatus(ChatMessageStatus.failed)
          .copyWith(clientId: newId()),
    );
  }

  /// The doctor deleted a message that was not sent.
  void discard(String chatType, int contextId, String tempId) {
    _tokens[tempId]?.cancel('upload_cancelled');
    _unnamed.remove(tempId);
    _store.remove(chatType: chatType, contextId: contextId, tempId: tempId);
  }

  static String newId() => 'local_${DateTime.now().microsecondsSinceEpoch}';

  /// The session is over: what was on its way stops here.
  void stop() {
    for (final token in _tokens.values.toList()) {
      token.cancel(_signedOut);
    }
    _unnamed.clear();
    _tries = 0;
    _quiet();
  }

  Future<void> close() async {
    _closed = true;
    _leaving.dispose();
    _quiet();
    await _events.close();
  }

  void _settle(
    ChatSendStep step,
    String chatType,
    int contextId,
    String tempId,
    ChatMessageStatus status, {
    Failure? failure,
    String? problem,
    bool refused = false,
  }) {
    final entry = _store
        .entry(chatType, contextId, tempId)
        ?.copyWithStatus(status, problem: problem, refused: refused);
    // Deleted, or signed out, in the meantime.
    if (entry == null) return;
    _store.save(chatType: chatType, contextId: contextId, entry: entry);
    _emit(
      ChatSendEvent(
        step,
        chatType: chatType,
        contextId: contextId,
        entry: entry,
        failure: failure,
      ),
    );
  }

  void _emit(ChatSendEvent event) {
    if (_events.isClosed) return;
    _events.add(event);
    if (event.handled) return;
    switch (event.step) {
      case ChatSendStep.sent:
        _refreshChatsList();
      case ChatSendStep.cancelled:
        unawaited(_takeBack(event.response?.data));
      case _:
    }
  }

  /// A cancelled message that reached the server while its chat was closed.
  Future<void> _takeBack(ChatMessageModel? message) async {
    final id = message?.id;
    final conversationId = message?.conversationId;
    if (id == null || conversationId == null) return;
    await _repository.deleteMessage(
      conversationId: conversationId,
      messageId: id,
      forEveryone: true,
    );
  }

  void _refreshChatsList() {
    try {
      if (!GetIt.I.isRegistered<InboxCubit>()) return;
      unawaited(GetIt.I<InboxCubit>().silentRefresh(bypassThrottle: true));
    } catch (_) {}
  }

  /// While something waits, the connection and a clock are watched; with
  /// nothing to send there is nothing to watch.
  void _rest() {
    if (_closed || _store.waiting.isEmpty) return _quiet();
    _online ??= _network.onConnectivityChanged.listen((online) {
      if (!online) return;
      _tries = 0;
      unawaited(flush());
    }, onError: (_) {});
    if (_again?.isActive ?? false) return;
    final wait = _waits[_tries < _waits.length ? _tries : _waits.length - 1];
    _tries++;
    _again = Timer(Duration(seconds: wait), () {
      _again = null;
      unawaited(flush());
    });
  }

  void _quiet() {
    _again?.cancel();
    _again = null;
    unawaited(_online?.cancel());
    _online = null;
  }

  /// API expects whole seconds per voice file (`voice_durations[]=15`).
  static List<int> _seconds(ChatPendingSendEntry entry) {
    final durations = entry.voiceDurationsMs;
    return [
      for (var i = 0; i < entry.voices.length; i++)
        switch (i < durations.length
            ? durations[i]
            : durations.firstOrNull ?? 0) {
          <= 0 => 0,
          final ms => ms < 1500 ? 1 : (ms / 1000).round(),
        },
    ];
  }

  /// Same chat, however its type is written.
  static bool sameChat(ChatSendEvent event, String? chatType, int? contextId) =>
      chatType != null &&
      contextId != null &&
      ChatDrafts.keyOf(event.chatType, event.contextId) ==
          ChatDrafts.keyOf(chatType, contextId);
}
