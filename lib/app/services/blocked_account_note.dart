import 'package:shared_preferences/shared_preferences.dart';

/// Remembers that the server refused a blocked account, so the sign-in page
/// that follows says why the doctor is on it, also after a refresh.
class BlockedAccountNote {
  const BlockedAccountNote._();

  /// `code` of the server's 403.
  static const code = 'account_blocked';

  static const _key = 'account_blocked_note';

  static Future<void> keep() async =>
      (await SharedPreferences.getInstance()).setBool(_key, true);

  /// Read once: the next person on this device is not told.
  static Future<bool> take() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_key) != true) return false;
    await prefs.remove(_key);
    return true;
  }
}
