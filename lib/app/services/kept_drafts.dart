import 'dart:convert';

import 'package:egy_akin/app/services/browser_storage.dart';
import 'package:egy_akin/app/services/session_vault.dart';
import 'package:flutter/foundation.dart';

/// Answers a doctor typed and could not save, kept on the device until the
/// same doctor opens the same file again: encrypted on phones, in the browser
/// tab on web.
///
/// They go when they are saved, when the doctor leaves the file without
/// saving or signs out, when another doctor signs in, and after [maxAge]. A
/// session that ended by itself leaves them.
class KeptDrafts {
  KeptDrafts({
    required this.store,
    required this.doctorId,
    this.now = DateTime.now,
    this.limit = maxFiles,
  });

  factory KeptDrafts.onDevice(Future<int?> Function() doctorId) => KeptDrafts(
    store: kIsWeb ? TabDraftStore() : PhoneSecretStore(storeName),
    doctorId: doctorId,
  );

  final SecretStore store;
  final Future<int?> Function() doctorId;
  final DateTime Function() now;

  /// How many are kept, the newest first.
  final int limit;

  static const storeName = 'egyakin_drafts';
  static const maxAge = Duration(days: 7);
  static const maxFiles = 20;
  static const _maxLength = 300000;

  /// Goes up at every [clear], so a file still open cannot write back what a
  /// sign-out just removed.
  int _clears = 0;

  /// The place of one form, for example `file:12`. Null when nobody is signed
  /// in.
  Future<KeptDraftSlot?> slot(String scope) async {
    final clears = _clears;
    try {
      final id = await doctorId();
      return id == null ? null : KeptDraftSlot._(this, id, scope, clears);
    } catch (_) {
      return null;
    }
  }

  /// Everything kept for the doctor signed in, by its scope.
  Future<Map<String, Map<String, dynamic>>> readAll() async {
    try {
      final id = await doctorId();
      if (id == null) return const {};
      final prefix = '$id|';
      return {
        for (final e in (await store.readAll()).entries)
          if (e.key.startsWith(prefix))
            if (_timeOf(e.value) case final at? when _isFresh(at))
              if ((jsonDecode(e.value) as Map)['answers'] case final Map kept)
                e.key.substring(prefix.length): Map<String, dynamic>.from(kept),
      };
    } catch (e) {
      debugPrint('Kept drafts not read: ${e.runtimeType}');
      return const {};
    }
  }

  Future<void> clear() async {
    _clears++;
    try {
      await store.reset();
    } catch (e) {
      debugPrint('Kept drafts not cleared: ${e.runtimeType}');
    }
  }

  /// Removes what is too old, too many, or another doctor's.
  Future<void> purge() async {
    try {
      final id = await doctorId();
      final kept = <({String key, DateTime at})>[];
      for (final e in (await store.readAll()).entries) {
        final at = _timeOf(e.value);
        final foreign = id != null && !e.key.startsWith('$id|');
        if (foreign || at == null || !_isFresh(at)) {
          await store.delete(e.key);
        } else {
          kept.add((key: e.key, at: at));
        }
      }
      kept.sort((a, b) => b.at.compareTo(a.at));
      for (final old in kept.skip(limit)) {
        await store.delete(old.key);
      }
    } catch (e) {
      debugPrint('Kept drafts not checked: ${e.runtimeType}');
    }
  }

  bool _isFresh(DateTime at) => now().difference(at) < maxAge;

  static DateTime? _timeOf(String stored) {
    try {
      return DateTime.tryParse('${(jsonDecode(stored) as Map)['at']}');
    } catch (_) {
      return null;
    }
  }
}

class KeptDraftSlot {
  KeptDraftSlot._(this._drafts, this._doctorId, this._scope, this._clears);

  final KeptDrafts _drafts;
  final int _doctorId;
  final String _scope;
  final int _clears;

  int get doctorId => _doctorId;

  String get _key => '$_doctorId|$_scope';
  bool get _ended => _clears != _drafts._clears;

  Future<Map<String, dynamic>?> read() async {
    if (_ended) return null;
    try {
      final stored = await _drafts.store.read(_key);
      if (stored == null) return null;
      final at = KeptDrafts._timeOf(stored);
      if (at == null || !_drafts._isFresh(at)) {
        await remove();
        return null;
      }
      final answers = (jsonDecode(stored) as Map)['answers'];
      return answers is Map ? Map<String, dynamic>.from(answers) : null;
    } catch (e) {
      debugPrint('Kept draft not read: ${e.runtimeType}');
      return null;
    }
  }

  Future<void> write(Map<String, dynamic> answers) async {
    if (_ended) return;
    final text = jsonEncode({
      'at': _drafts.now().toIso8601String(),
      'answers': answers,
    }, toEncodable: (o) => o is DateTime ? o.toIso8601String() : '$o');
    if (text.length > KeptDrafts._maxLength) return;
    try {
      await _drafts.store.write(_key, text);
      // Signed out while it was being written.
      if (_ended) await _drafts.store.delete(_key);
    } catch (e) {
      debugPrint('Draft not kept: ${e.runtimeType}');
    }
  }

  Future<void> remove() async {
    if (_ended) return;
    try {
      await _drafts.store.delete(_key);
    } catch (e) {
      debugPrint('Kept draft not removed: ${e.runtimeType}');
    }
  }
}

/// Web: this tab's storage. It survives a refresh and signing in again, and
/// ends with the tab, since the browser may be a shared one.
class TabDraftStore implements SecretStore {
  TabDraftStore([this._prefix = 'egyakin_draft:']);

  final String _prefix;

  @override
  Future<String?> read(String key) async =>
      readTab('$_prefix$key')['$_prefix$key'];

  @override
  Future<void> write(String key, String value) async =>
      writeTab('$_prefix$key', value);

  @override
  Future<void> delete(String key) async => removeTab('$_prefix$key');

  @override
  Future<Map<String, String>> readAll() async => {
    for (final e in readTab(_prefix).entries)
      e.key.substring(_prefix.length): e.value,
  };

  @override
  Future<void> reset() async => readTab(_prefix).keys.forEach(removeTab);
}
