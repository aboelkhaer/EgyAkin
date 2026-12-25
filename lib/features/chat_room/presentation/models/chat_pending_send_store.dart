import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/utilities/local_files.dart';
import 'package:egy_akin/features/chat/data/services/chat_drafts.dart';
import 'package:egy_akin/features/chat/data/services/kept_chats.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_message_item.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef ChatPendingSend = ({
  String chatType,
  int contextId,
  ChatPendingSendEntry entry,
});

/// The messages that did not reach the server yet, of every chat. They live in
/// [KeptChats], so they are there after the app or the page is closed, for the
/// same doctor only; `ChatOutbox` sends them.
///
/// Pictures, voice notes and files are copied beside them on phones. A browser
/// cannot keep them past a refresh: the words stay and the message says so.
class ChatPendingSendStore extends ChangeNotifier {
  ChatPendingSendStore._();
  static final ChatPendingSendStore instance = ChatPendingSendStore._();

  /// Where versions before the outbox kept the queue, unencrypted.
  static const _oldPrefsKey = 'chat_pending_sends_v1';
  static const _folder = 'chat_pending_sends';

  final Map<String, Map<String, ChatPendingSendEntry>> _byChat = {};

  /// The last save of each message. A slower, older save must not put back a
  /// message that was changed or sent in the meantime.
  final Map<String, int> _lastSave = {};
  int _saves = 0;

  /// Goes up when a session ends: what was being read or written for it stops.
  int _session = 0;
  int? _doctorId;
  Future<void>? _loading;
  Directory? _rootDir;

  static KeptChats? get _kept => GetIt.instance.isRegistered<KeptChats>()
      ? GetIt.instance<KeptChats>()
      : null;

  static String _scope(String chatKey, String tempId) =>
      '${KeptChats.sendScope}$chatKey:$tempId';

  /// Whose messages these are; null before [ensureLoaded] found a doctor.
  int? get doctorId => _doctorId;

  Future<void> ensureLoaded() =>
      _loading ??= _load().whenComplete(() => _loading = null);

  Future<void> _load() async {
    final kept = _kept;
    if (kept == null) return;
    final session = _session;
    try {
      final id = await kept.doctorId();
      if (id == null || id == _doctorId || session != _session) return;
      // Another account took over without a sign-out.
      if (_doctorId != null) _forgetMemory();
      final now = _session;
      await _takeOldQueue(kept);
      final all = await kept.readAll();
      final root = kIsWeb ? null : await _ensureRoot();
      if (now != _session) return;
      _doctorId = id;
      final folders = <String>{};
      for (final e in all.entries) {
        final chat = _chatOf(e.key);
        if (chat == null) continue;
        final entry = ChatPendingSendEntry.fromJson(
          e.value,
          root: root == null ? null : '${root.path}/',
        );
        if (entry == null) continue;
        folders.add('$chat/${entry.tempId}');
        // One written while this was being read is newer.
        (_byChat[chat] ??= {}).putIfAbsent(entry.tempId, () => entry);
      }
      if (root != null) unawaited(_dropFolders(root, keep: folders));
      notifyListeners();
    } catch (e) {
      debugPrint('ChatPendingSendStore load failed: ${e.runtimeType}');
    }
  }

  /// `send:private:12:local_1` is of the chat `private:12`.
  static String? _chatOf(String scope) {
    if (!scope.startsWith(KeptChats.sendScope)) return null;
    final parts = scope.split(':');
    return parts.length == 4 && int.tryParse(parts[2]) != null
        ? '${parts[1]}:${parts[2]}'
        : null;
  }

  /// An older version emptied its queue at every sign-out, so what it left is
  /// the signed-in doctor's.
  Future<void> _takeOldQueue(KeptChats kept) async {
    if (kIsWeb) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_oldPrefsKey);
    if (raw == null) return;
    try {
      final chats = jsonDecode(raw) as Map;
      for (final chat in chats.entries) {
        for (final item in chat.value as List) {
          final json = Map<String, dynamic>.from(item as Map);
          final slot = await kept.slot(
            _scope('${chat.key}', '${json['tempId']}'),
          );
          await slot?.write(json);
        }
      }
    } catch (e) {
      debugPrint('Old chat queue not read: ${e.runtimeType}');
    }
    await prefs.remove(_oldPrefsKey);
  }

  Future<Directory> _ensureRoot() async {
    if (_rootDir != null) return _rootDir!;
    final support = await getApplicationSupportDirectory();
    final root = Directory('${support.path}/$_folder');
    if (!await root.exists()) await root.create(recursive: true);
    return _rootDir = root;
  }

  /// Files of messages that are gone (too old, or removed while it failed).
  Future<void> _dropFolders(Directory root, {required Set<String> keep}) async {
    try {
      await for (final chat in root.list()) {
        if (chat is! Directory) continue;
        await for (final message in chat.list()) {
          final name = message.path.substring(root.path.length + 1);
          final tempId = name.split('/').last;
          if (keep.contains(name) || _lastSave.containsKey(tempId)) continue;
          await message.delete(recursive: true);
        }
      }
    } catch (e) {
      debugPrint('Old chat files not removed: ${e.runtimeType}');
    }
  }

  Future<List<File>> _copyFiles({
    required String chatKey,
    required String tempId,
    required String kind,
    required List<File> sources,
  }) async {
    if (sources.isEmpty) return const [];
    final root = await _ensureRoot();
    final dir = Directory('${root.path}/$chatKey/$tempId/$kind');
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final out = <File>[];
    for (var i = 0; i < sources.length; i++) {
      final src = sources[i];
      if (!await src.exists()) continue;
      // Already under our durable folder — reuse path.
      if (src.path.startsWith(dir.path)) {
        out.add(src);
        continue;
      }
      final name = src.path.split(RegExp(r'[\\/]')).last;
      final destPath = '${dir.path}/${i}_$name';
      final dest = await src.copy(destPath);
      out.add(dest);
    }
    return out;
  }

  void save({
    required String chatType,
    required int contextId,
    required ChatPendingSendEntry entry,
  }) {
    final key = ChatDrafts.keyOf(chatType, contextId);
    final before = _byChat[key]?[entry.tempId];
    (_byChat[key] ??= {})[entry.tempId] = entry;
    notifyListeners();
    // "Being sent" is kept as "waiting", so there is nothing new to write.
    if (before != null &&
        jsonEncode(before.toJson()) == jsonEncode(entry.toJson())) {
      return;
    }
    final save = _lastSave[entry.tempId] = ++_saves;
    unawaited(_saveDurable(key: key, entry: entry, save: save));
  }

  Future<void> _saveDurable({
    required String key,
    required ChatPendingSendEntry entry,
    required int save,
  }) async {
    final kept = _kept;
    if (kept == null) return;
    final session = _session;
    try {
      await ensureLoaded();
      bool stale() => session != _session || _lastSave[entry.tempId] != save;
      if (stale()) return;
      var durable = entry;
      if (!kIsWeb && entry.hasFiles) {
        Future<List<File>> copies(String kind, List<File> sources) =>
            _copyFiles(
              chatKey: key,
              tempId: entry.tempId,
              kind: kind,
              sources: sources,
            );
        durable = entry.copyWithFiles(
          images: await copies('images', entry.images),
          voices: await copies('voices', entry.voices),
          files: await copies('files', entry.files),
        );
        if (stale()) return;
        // Whatever happened to it meanwhile that is not worth a save of its
        // own (being sent) stays.
        final now = _byChat[key]?[entry.tempId];
        if (now == null) return;
        _byChat[key]![entry.tempId] = now.copyWithFiles(
          images: durable.images,
          voices: durable.voices,
          files: durable.files,
        );
      }
      final slot = await kept.slot(_scope(key, entry.tempId));
      if (slot == null || slot.doctorId != _doctorId || stale()) return;
      await slot.write(durable.toJson());
      // Sent or removed while it was being written.
      if (session == _session && !_lastSave.containsKey(entry.tempId)) {
        await slot.remove();
      }
    } catch (e) {
      debugPrint('ChatPendingSendStore save failed: ${e.runtimeType}');
    }
  }

  void remove({
    required String chatType,
    required int contextId,
    required String tempId,
  }) {
    final key = ChatDrafts.keyOf(chatType, contextId);
    final gone = _byChat[key]?.remove(tempId);
    _lastSave.remove(tempId);
    if (gone == null) return;
    notifyListeners();
    unawaited(_removeDurable(chatKey: key, tempId: tempId));
  }

  Future<void> _removeDurable({
    required String chatKey,
    required String tempId,
  }) async {
    final kept = _kept;
    if (kept == null) return;
    try {
      await (await kept.slot(_scope(chatKey, tempId)))?.remove();
      if (kIsWeb) return;
      final root = await _ensureRoot();
      final dir = Directory('${root.path}/$chatKey/$tempId');
      if (await dir.exists()) await dir.delete(recursive: true);
    } catch (e) {
      debugPrint('ChatPendingSendStore remove failed: ${e.runtimeType}');
    }
  }

  ChatPendingSendEntry? entry(String chatType, int contextId, String tempId) =>
      _byChat[ChatDrafts.keyOf(chatType, contextId)]?[tempId];

  /// Oldest first.
  List<ChatPendingSendEntry> entriesFor({
    required String chatType,
    required int contextId,
  }) {
    final map = _byChat[ChatDrafts.keyOf(chatType, contextId)];
    if (map == null || map.isEmpty) return const [];
    return map.values.toList(growable: false)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  /// Whether any message has not reached the server: waiting, on its way, or
  /// given back to the doctor.
  bool get hasUnsent => _byChat.values.any((chat) => chat.isNotEmpty);

  /// The messages waiting to be sent by themselves, by chat, oldest first.
  Iterable<List<ChatPendingSend>> get waiting sync* {
    for (final chat in _byChat.entries.toList()) {
      final at = chat.key.lastIndexOf(':');
      final chatType = chat.key.substring(0, at);
      final contextId = int.parse(chat.key.substring(at + 1));
      final list = [
        for (final entry in entriesFor(
          chatType: chatType,
          contextId: contextId,
        ))
          if (entry.status == ChatMessageStatus.pending)
            (chatType: chatType, contextId: contextId, entry: entry),
      ];
      if (list.isNotEmpty) yield list;
    }
  }

  /// The app starts anew, where the system put its folder this time.
  @visibleForTesting
  Future<void> clearRootForTest() async => _rootDir = null;

  /// The session is over: nothing stays in memory. What is on the device
  /// waits there for the same doctor.
  void forget() {
    _forgetMemory();
    notifyListeners();
  }

  void _forgetMemory() {
    _session++;
    _doctorId = null;
    _byChat.clear();
    _lastSave.clear();
  }

  /// The doctor signed out on purpose, or another one signed in: the files go
  /// too. ([KeptChats.clear] removes the words.)
  Future<void> clearAll() async {
    forget();
    if (kIsWeb) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_oldPrefsKey);
      final root = await _ensureRoot();
      _rootDir = null;
      if (await root.exists()) await root.delete(recursive: true);
    } catch (e) {
      debugPrint('ChatPendingSendStore clearAll failed: ${e.runtimeType}');
    }
  }
}

class ChatPendingSendEntry {
  final String tempId;

  /// What the server knows this message by: every copy sent with the same
  /// id is kept as one message.
  final String clientId;
  final String previewText;
  final String timeLabel;
  final ChatMessageStatus status;
  final String? text;
  final List<File> images;
  final List<File> voices;
  final List<File> files;
  final List<int> voiceDurationsMs;
  final int? replyToId;
  final DateTime createdAt;

  /// Why it was not sent, when the server said so.
  final String? problem;

  /// The same message would be refused again.
  final bool refused;

  /// It had pictures or files that are not on the device any more.
  final bool filesLost;

  const ChatPendingSendEntry({
    required this.tempId,
    required this.previewText,
    required this.timeLabel,
    required this.status,
    required this.createdAt,
    this.text,
    this.images = const [],
    this.voices = const [],
    this.files = const [],
    this.voiceDurationsMs = const [],
    this.replyToId,
    this.problem,
    this.refused = false,
    this.filesLost = false,
    String? clientId,
  }) : clientId = clientId ?? tempId;

  bool get hasFiles =>
      images.isNotEmpty || voices.isNotEmpty || files.isNotEmpty;

  /// The words as the doctor wrote them; null for pictures or files alone.
  String? get shownText => text == null ? null : previewText;

  /// A new [status] also drops the reason of the last try, unless one comes
  /// with it.
  ChatPendingSendEntry copyWithStatus(
    ChatMessageStatus status, {
    String? problem,
    bool refused = false,
  }) => _copy(status: status, problem: problem, refused: refused);

  ChatPendingSendEntry copyWith({
    ChatMessageStatus? status,
    String? timeLabel,
    DateTime? createdAt,
    String? clientId,
  }) => _copy(
    status: status,
    timeLabel: timeLabel,
    createdAt: createdAt,
    clientId: clientId,
    problem: problem,
    refused: refused,
  );

  ChatPendingSendEntry copyWithFiles({
    List<File>? images,
    List<File>? voices,
    List<File>? files,
  }) => _copy(
    images: images,
    voices: voices,
    files: files,
    problem: problem,
    refused: refused,
  );

  ChatPendingSendEntry _copy({
    ChatMessageStatus? status,
    String? timeLabel,
    DateTime? createdAt,
    String? clientId,
    List<File>? images,
    List<File>? voices,
    List<File>? files,
    required String? problem,
    required bool refused,
  }) => ChatPendingSendEntry(
    tempId: tempId,
    previewText: previewText,
    timeLabel: timeLabel ?? this.timeLabel,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    text: text,
    images: images ?? this.images,
    voices: voices ?? this.voices,
    files: files ?? this.files,
    voiceDurationsMs: voiceDurationsMs,
    replyToId: replyToId,
    problem: problem,
    refused: refused,
    filesLost: filesLost,
    clientId: clientId ?? this.clientId,
  );

  Map<String, dynamic> toJson() => {
    'tempId': tempId,
    'clientId': clientId,
    'previewText': previewText,
    'timeLabel': timeLabel,
    // Nothing is being sent any more when this is read again.
    'status':
        (status == ChatMessageStatus.sending
                ? ChatMessageStatus.pending
                : status)
            .name,
    'text': text,
    'images': images.map((f) => f.path).toList(),
    'voices': voices.map((f) => f.path).toList(),
    'files': files.map((f) => f.path).toList(),
    'voiceDurationsMs': voiceDurationsMs,
    'replyToId': replyToId,
    'createdAt': createdAt.toIso8601String(),
    'problem': problem,
    'refused': refused,
    'filesLost': filesLost,
  };

  /// [root] is where the files are kept now, with a slash at its end: an iOS
  /// update moves the app's folder, so the saved paths point to the old one.
  /// Null in a browser, where no file outlives the page.
  static ChatPendingSendEntry? fromJson(
    Map<String, dynamic> json, {
    String? root,
  }) {
    final tempId = json['tempId'] as String?;
    if (tempId == null || tempId.isEmpty) return null;
    const folder = '/${ChatPendingSendStore._folder}/';
    var lost = json['filesLost'] == true;
    List<File> filesOf(dynamic raw) {
      if (raw is! List) return const [];
      final found = <File>[];
      for (final path in raw.whereType<String>()) {
        final at = path.indexOf(folder);
        final file = File(
          root == null || at < 0
              ? path
              : '$root${path.substring(at + folder.length)}',
        );
        if (!kIsWeb && file.existsSync()) {
          found.add(file);
        } else {
          lost = true;
        }
      }
      return found;
    }

    final images = filesOf(json['images']);
    final voices = filesOf(json['voices']);
    final files = filesOf(json['files']);
    return ChatPendingSendEntry(
      tempId: tempId,
      previewText: json['previewText'] as String? ?? '',
      timeLabel: json['timeLabel'] as String? ?? '',
      status: lost || json['status'] == ChatMessageStatus.failed.name
          ? ChatMessageStatus.failed
          : ChatMessageStatus.pending,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      text: json['text'] as String?,
      images: images,
      voices: voices,
      files: files,
      voiceDurationsMs:
          (json['voiceDurationsMs'] as List?)
              ?.whereType<num>()
              .map((n) => n.toInt())
              .toList(growable: false) ??
          const [],
      replyToId: (json['replyToId'] as num?)?.toInt(),
      problem: json['problem'] as String?,
      refused: json['refused'] == true,
      filesLost: lost,
      clientId: json['clientId'] as String?,
    );
  }

  ChatMessageItem toMessageItem() {
    final attachments = <ChatAttachmentItem>[
      ...images.map((f) => ChatAttachmentItem(localFile: f, type: 'image')),
      for (var i = 0; i < voices.length; i++)
        ChatAttachmentItem(
          localFile: voices[i],
          type: 'voice',
          mimeType: 'audio/mp4',
          durationMs: i < voiceDurationsMs.length && voiceDurationsMs[i] > 0
              ? voiceDurationsMs[i]
              : null,
        ),
      ...files.map(
        (f) => ChatAttachmentItem(
          localFile: f,
          type: 'file',
          originalName: LocalFiles.name(f),
        ),
      ),
    ];

    return ChatMessageItem(
      id: tempId,
      text: previewText,
      timeLabel: timeLabel,
      createdAt: createdAt,
      isOutgoing: true,
      status: status,
      clientTempId: tempId,
      problem: problem,
      refused: refused,
      filesLost: filesLost,
      attachments: attachments,
      uploadProgress:
          attachments.isNotEmpty &&
              (status == ChatMessageStatus.sending ||
                  status == ChatMessageStatus.pending)
          ? 0.0
          : null,
    );
  }
}
