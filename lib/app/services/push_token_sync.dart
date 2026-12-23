import 'package:egy_akin/app/constants/local_storage_key.dart';
import 'package:egy_akin/app/services/local_storage.dart';
import 'package:flutter/foundation.dart';

/// Keeps the server's copy of this phone's push token up to date while a
/// doctor is signed in.
///
/// The token used to go up only with a sign-in, so a phone whose token
/// changed later (app moved to a new phone, data restored) got no
/// notifications until the next sign-in.
class PushTokenSync {
  PushTokenSync({
    required this.preferences,
    required this.readToken,
    required this.send,
    this.enabled = !kIsWeb,
    this.now = DateTime.now,
  });

  final AppPreferences preferences;

  /// The phone's token, or null / `No fcmToken` when there is none.
  final Future<String?> Function() readToken;

  /// Stores the token for the signed-in doctor; throws when it did not.
  final Future<void> Function(String token) send;

  /// Push is mobile-only.
  final bool enabled;
  final DateTime Function() now;

  /// The same token is sent again after this long, because the server also
  /// drops tokens on its own.
  static const resendAfter = Duration(days: 7);

  bool _running = false;

  /// Sends the token when the server may not have it. Never throws: the next
  /// app start tries again. [changedTo] is a token the phone just received.
  Future<void> sync({String? changedTo}) async {
    if (!enabled || _running) return;
    _running = true;
    try {
      final session = await _session();
      if (session.isEmpty) return;
      final token = changedTo ?? await readToken() ?? '';
      if (token.isEmpty || token == 'No fcmToken') return;

      final doctorId = (await preferences.getDoctorData())?.id;
      final entry = '$doctorId|$token';
      if (_isFresh(
        await preferences.getString(AppLocalStrings.lastSentPushToken) ?? '',
        entry,
      )) {
        return;
      }

      await send(token);
      // Signed out, or another doctor signed in, while it was on its way.
      if (await _session() != session) return;
      await preferences.setData(
        AppLocalStrings.lastSentPushToken,
        '$entry|${now().millisecondsSinceEpoch}',
      );
    } catch (e) {
      debugPrint('Push token not sent: ${e.runtimeType}');
    } finally {
      _running = false;
    }
  }

  Future<String> _session() async =>
      await preferences.getString(AppLocalStrings.keyToken) ?? '';

  bool _isFresh(String saved, String entry) {
    if (!saved.startsWith('$entry|')) return false;
    final sentAt = int.tryParse(saved.substring(entry.length + 1));
    if (sentAt == null) return false;
    final age = now().millisecondsSinceEpoch - sentAt;
    return age >= 0 && age < resendAfter.inMilliseconds;
  }
}
