import 'dart:async';

import 'package:egy_akin/app/constants/local_storage_key.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Where secrets are written: the iOS Keychain, or an encrypted file whose key
/// lives in the Android Keystore. An interface so that tests can break it.
abstract class SecretStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
  Future<Map<String, String>> readAll();

  /// Empties the store, also when its contents cannot be decrypted any more.
  Future<void> reset();
}

/// [SecretStore] on the phone. Each [name] is a store of its own.
class PhoneSecretStore implements SecretStore {
  PhoneSecretStore(String name)
    : _store = _open(name, resetOnError: false),
      _resetting = _open(name, resetOnError: true);

  /// A read that fails must not wipe the store, which is the plugin's default:
  /// it would sign the doctor out.
  final FlutterSecureStorage _store;
  final FlutterSecureStorage _resetting;

  static const _wait = Duration(seconds: 4);

  static FlutterSecureStorage _open(
    String name, {
    required bool resetOnError,
  }) => FlutterSecureStorage(
    aOptions: AndroidOptions(
      storageNamespace: name,
      resetOnError: resetOnError,
    ),
    // Readable while the phone is locked, for the delivery receipt a push
    // sends; not before the first unlock after a restart.
    iOptions: IOSOptions(
      accountName: name,
      accessibility: KeychainAccessibility.first_unlock,
    ),
  );

  @override
  Future<String?> read(String key) => _store.read(key: key).timeout(_wait);

  @override
  Future<void> write(String key, String value) =>
      _store.write(key: key, value: value).timeout(_wait);

  @override
  Future<void> delete(String key) => _store.delete(key: key).timeout(_wait);

  @override
  Future<Map<String, String>> readAll() => _store.readAll().timeout(_wait);

  @override
  Future<void> reset() => _resetting.deleteAll().timeout(_wait);
}

/// Keeps the session (token, the doctor's profile, sign-outs still to be sent)
/// encrypted on phones. It used to be plain text in the app's settings file.
///
/// The one rule everything here serves: an app update, or a phone whose secure
/// storage misbehaves, must not sign a doctor out.
///
/// * A plain copy in the settings, when there is one, is always the newest and
///   wins. Old versions wrote it, and it is what a failed secure write falls
///   back to.
/// * The first start of this version copies it into the store and leaves it
///   where it is. Only a later start, which could read back what the first one
///   wrote, removes the plain copy ([_provenState]).
/// * A read that fails is not "signed out": it is asked again next time.
class SessionVault {
  SessionVault(this._prefs, this._store, {this.onFreshInstall});

  /// The vault the app uses. [onFreshInstall] runs when there was no session
  /// here at all, see [_setUp].
  factory SessionVault.onPhone(
    SharedPreferences prefs, {
    void Function()? onFreshInstall,
  }) => SessionVault(
    prefs,
    PhoneSecretStore(storeName),
    onFreshInstall: onFreshInstall,
  );

  final SharedPreferences _prefs;
  final SecretStore _store;
  final void Function()? onFreshInstall;

  static const storeName = 'egyakin_session';

  static const keys = {
    AppLocalStrings.keyToken,
    AppLocalStrings.doctorData,
    AppLocalStrings.pendingSignOuts,
  };

  static const stateKey = 'session_vault_state';
  static const _setUpState = 1;
  static const _provenState = 2;

  /// Written by the first start and looked for by the next one.
  static const _probeKey = 'probe';
  static const _removedPrefix = 'session_vault_removed_';

  final Map<String, String?> _known = {};
  Future<void> _queue = Future.value();
  Future<void>? _opening;

  int get _state => _prefs.getInt(stateKey) ?? 0;

  /// The value of [key], or null. Also null when the store cannot be read now;
  /// that is not remembered, so the next call asks again.
  Future<String?> read(String key) => _inTurn(() async {
    if (_known.containsKey(key)) return _known[key];
    // The plain copy wins whatever the store holds, so the first start after
    // an update does not wait for a store that is slow or never answers.
    final plain = _prefs.getString(key);
    if (plain != null) {
      unawaited(_open());
      return _known[key] = plain;
    }
    await _open();
    for (var left = 2; ; left--) {
      try {
        return _known[key] = await _lookUp(_prefs, _store, key);
      } catch (e) {
        debugPrint('Session vault read failed: ${e.runtimeType}');
        // A second look: an empty answer sends the doctor to sign-in.
        if (left == 1) return null;
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
  });

  Future<void> write(String key, String value) => _inTurn(() async {
    await _open();
    _known[key] = value;
    // Someone may still read an older plain copy, which wins: renew it first.
    if (_state != _provenState || _prefs.containsKey(key)) {
      await _prefs.setString(key, value);
    }
    if (await _writeSecure(key, value)) {
      await _prefs.remove('$_removedPrefix$key');
      if (_state == _provenState) await _prefs.remove(key);
    } else {
      await _prefs.setString(key, value);
    }
  });

  Future<void> remove(String key) => _inTurn(() async {
    await _open();
    _known[key] = null;
    // Stays until the next start: a delete the phone loses, or refuses, must
    // not bring the session back.
    await _prefs.setBool('$_removedPrefix$key', true);
    await _prefs.remove(key);
    try {
      await _store.delete(key);
    } catch (e) {
      debugPrint('Session vault delete failed: ${e.runtimeType}');
    }
  });

  /// Reads [key] outside the app's own process state, without moving anything:
  /// for the background isolate a push starts.
  static Future<String?> peek(
    SharedPreferences prefs,
    String key, {
    SecretStore? store,
  }) async {
    final plain = prefs.getString(key);
    if (plain != null || kIsWeb || (prefs.getInt(stateKey) ?? 0) == 0) {
      return plain;
    }
    try {
      return await _lookUp(prefs, store ?? PhoneSecretStore(storeName), key);
    } catch (e) {
      debugPrint('Session vault peek failed: ${e.runtimeType}');
      return null;
    }
  }

  static Future<String?> _lookUp(
    SharedPreferences prefs,
    SecretStore store,
    String key,
  ) async {
    final plain = prefs.getString(key);
    if (plain != null) return plain;
    if ((prefs.getInt(stateKey) ?? 0) == 0) return null;
    if (prefs.getBool('$_removedPrefix$key') ?? false) return null;
    return store.read(key);
  }

  /// One at a time: a write must not overtake a delete.
  Future<T> _inTurn<T>(Future<T> Function() work) {
    final result = _queue.then((_) => work());
    _queue = result.then((_) {}, onError: (_) {});
    return result;
  }

  Future<void> _open() => _opening ??= _prepare().catchError((Object e) {
    debugPrint('Session vault did not open: ${e.runtimeType}');
  });

  Future<void> _prepare() async {
    if (_state == 0) return _setUp();
    // Only a start after the one that wrote it can tell that the store keeps
    // what it is given.
    if (_state == _setUpState && await _canReadProbe()) {
      await _prefs.setInt(stateKey, _provenState);
    }
    await _finishRemovals();
    await _movePlainCopies();
  }

  /// First start of this version, or of the app.
  Future<void> _setUp() async {
    // A store that does not work yet (iOS before the first unlock) or at all:
    // stay with the plain settings and look again at the next start.
    if (!await _writeSecure(_probeKey, _probeKey) && !await _repair()) return;
    // The iOS Keychain outlives the app. Without this, deleting the app and
    // installing it again would open the old doctor's account.
    for (final key in keys) {
      await _store.delete(key);
      await _prefs.remove('$_removedPrefix$key');
    }
    if (!keys.any(_prefs.containsKey)) onFreshInstall?.call();
    await _prefs.setInt(stateKey, _setUpState);
    for (final key in keys) {
      final plain = _prefs.getString(key);
      if (plain != null) await _writeSecure(key, plain);
    }
  }

  Future<void> _finishRemovals() async {
    for (final key in keys) {
      final mark = '$_removedPrefix$key';
      if (!(_prefs.getBool(mark) ?? false)) continue;
      try {
        await _store.delete(key);
        await _prefs.remove(mark);
      } catch (e) {
        debugPrint('Session vault delete failed: ${e.runtimeType}');
      }
    }
  }

  Future<void> _movePlainCopies() async {
    var repaired = false;
    for (final key in keys) {
      final plain = _prefs.getString(key);
      if (plain == null) continue;
      var saved = await _writeSecure(key, plain);
      if (!saved && !repaired) {
        repaired = true;
        saved = await _repair() && await _writeSecure(key, plain);
      }
      if (!saved) continue;
      await _prefs.remove('$_removedPrefix$key');
      if (_state == _provenState) await _prefs.remove(key);
    }
  }

  Future<bool> _canReadProbe() async {
    try {
      return await _store.read(_probeKey) == _probeKey;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _writeSecure(String key, String value) async {
    try {
      await _store.write(key, value);
      return await _store.read(key) == value;
    } catch (e) {
      debugPrint('Session vault write failed: ${e.runtimeType}');
      return false;
    }
  }

  /// Empties a store that refuses writes (Android can lose the key that
  /// encrypts it), after saving what can still be read from it.
  Future<bool> _repair() async {
    try {
      for (final key in keys) {
        if (_state == 0 || _prefs.containsKey(key)) continue;
        try {
          final value = await _lookUp(_prefs, _store, key);
          if (value != null) await _prefs.setString(key, value);
        } catch (_) {
          // Unreadable: the reset loses nothing.
        }
      }
      await _store.reset();
      return await _writeSecure(_probeKey, _probeKey);
    } catch (e) {
      debugPrint('Session vault reset failed: ${e.runtimeType}');
      return false;
    }
  }
}
