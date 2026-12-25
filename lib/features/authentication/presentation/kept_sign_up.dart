import 'dart:convert';

import 'package:egy_akin/app/services/browser_storage.dart';

/// What was typed in the sign-up form, so that opening Sign in and coming
/// back, or a refresh in the browser, does not empty it. It stays while the
/// app (or the browser tab) is open and goes once somebody is signed in. The
/// passwords are never in it.
abstract final class KeptSignUp {
  static const _key = 'egyakin_sign_up';
  static const secret = {'password', 'password_confirmation'};

  static Map<String, dynamic> _kept = const {};

  static Map<String, dynamic> read() {
    if (_kept.isNotEmpty) return _kept;
    try {
      final stored = readTab(_key)[_key];
      return stored == null
          ? const {}
          : Map<String, dynamic>.from(jsonDecode(stored) as Map);
    } catch (_) {
      return const {};
    }
  }

  static void write(Map<String, dynamic> values) {
    _kept = {
      for (final e in values.entries)
        if (!secret.contains(e.key)) e.key: e.value,
    };
    try {
      writeTab(_key, jsonEncode(_kept, toEncodable: (o) => '$o'));
    } catch (_) {
      // The browser blocks it: it stays while the page is open.
    }
  }

  static void clear() {
    _kept = const {};
    try {
      removeTab(_key);
    } catch (_) {
      // Nothing was stored.
    }
  }
}
