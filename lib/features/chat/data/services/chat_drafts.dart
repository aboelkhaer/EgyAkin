import 'dart:async';

import 'package:egy_akin/features/chat/data/models/chat_api_models.dart';
import 'package:egy_akin/features/chat/data/services/kept_chats.dart';
import 'package:egy_akin/features/v4_mentions/data/mention.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

/// A message a doctor began and did not send.
class ChatDraft {
  const ChatDraft(this.text, [this.mentions = const []]);

  final String text;
  final List<Mention> mentions;

  bool get isEmpty => text.trim().isEmpty;

  Map<String, dynamic> toJson() => {
    'text': text,
    'mentions': Mention.listToJson(mentions),
  };

  static ChatDraft? fromJson(Map<String, dynamic> json) {
    final text = json['text'];
    if (text is! String) return null;
    return ChatDraft(text, Mention.listFromJson(json['mentions']) ?? const []);
  }
}

/// One unfinished message per chat. The chat puts it back in the box when it
/// opens and the chats list shows it as "Draft: …".
class ChatDrafts extends ChangeNotifier {
  ChatDrafts._();
  static final ChatDrafts instance = ChatDrafts._();

  static const _wait = Duration(milliseconds: 400);

  final Map<String, ChatDraft> _byChat = {};
  final Map<String, Timer> _writes = {};

  /// Chats changed since the last [forget]: a slower read must not put an
  /// older text over them.
  final Set<String> _touched = {};
  int? _doctorId;

  static KeptChats? get _kept => GetIt.instance.isRegistered<KeptChats>()
      ? GetIt.instance<KeptChats>()
      : null;

  static String keyOf(String chatType, int contextId) =>
      '${ChatApiType.fromApi(chatType) ?? chatType}:$contextId';

  Future<void> ensureLoaded() async {
    final kept = _kept;
    if (kept == null) return;
    final id = await kept.doctorId();
    if (id == null || id == _doctorId) return;
    if (_doctorId != null) forget(keep: false);
    final all = await kept.readAll();
    if (id == _doctorId) return;
    _doctorId = id;
    for (final e in all.entries) {
      if (!e.key.startsWith(KeptChats.draftScope)) continue;
      final chat = e.key.substring(KeptChats.draftScope.length);
      final draft = ChatDraft.fromJson(e.value);
      if (draft == null || draft.isEmpty || _touched.contains(chat)) continue;
      _byChat[chat] = draft;
    }
    notifyListeners();
  }

  ChatDraft? of(String chatType, int contextId) =>
      _byChat[keyOf(chatType, contextId)];

  /// Keeps what the box of a chat holds now; an empty one leaves no draft.
  void keep(String chatType, int contextId, ChatDraft draft) {
    final key = keyOf(chatType, contextId);
    final before = _byChat[key];
    if (draft.isEmpty
        ? before == null
        : before?.text == draft.text &&
              listEquals(before?.mentions, draft.mentions)) {
      return;
    }
    _touched.add(key);
    draft.isEmpty ? _byChat.remove(key) : _byChat[key] = draft;
    _writes.remove(key)?.cancel();
    // The browser's storage is quick, and a refresh gives no warning.
    if (kIsWeb || draft.isEmpty) {
      _write(key);
    } else {
      _writes[key] = Timer(_wait, () => _write(key));
    }
  }

  /// Writes what is still waiting: the chat closed or the app goes away.
  void flush() {
    for (final key in _writes.keys.toList()) {
      _writes[key]?.cancel();
      _write(key);
    }
  }

  void _write(String key) {
    _writes.remove(key);
    notifyListeners();
    unawaited(_store(key, _byChat[key]));
  }

  Future<void> _store(String key, ChatDraft? draft) async {
    final slot = await _kept?.slot('${KeptChats.draftScope}$key');
    if (slot == null) return;
    await (draft == null ? slot.remove() : slot.write(draft.toJson()));
  }

  /// The session is over: nothing stays in memory. What is on the device
  /// waits there for the same doctor; with [keep] false the last words are not
  /// written either.
  void forget({bool keep = true}) {
    if (keep) flush();
    for (final write in _writes.values) {
      write.cancel();
    }
    _writes.clear();
    _doctorId = null;
    _byChat.clear();
    _touched.clear();
    notifyListeners();
  }
}
