import 'package:shared_preferences/shared_preferences.dart';

/// Center invite links (P2-F8, 18g). Kept apart from the consultation
/// invite (`/invite/{token}` → `invite_token`): a center invite only ever
/// fills `center_token` at sign-up.
abstract final class CenterInviteLink {
  static const prefsKey = 'pending_center_invite_token';

  static const _hosts = {'egyakin.com', 'www.egyakin.com', 'test.egyakin.com'};

  /// `https://egyakin.com/tools/invite/{token}` or
  /// `egyakin://center-invite/{token}`; null for any other link.
  static String? extractToken(Uri uri) {
    final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (uri.scheme == 'https' || uri.scheme == 'http') {
      if (!_hosts.contains(uri.host)) return null;
      if (segments.length >= 3 &&
          segments[0] == 'tools' &&
          segments[1] == 'invite') {
        return _clean(segments[2]);
      }
      return null;
    }
    if (uri.scheme == 'egyakin') {
      if (uri.host == 'center-invite') {
        return segments.isEmpty ? null : _clean(segments.first);
      }
      if (segments.length >= 2 && segments[0] == 'center-invite') {
        return _clean(segments[1]);
      }
    }
    return null;
  }

  static String? _clean(String raw) {
    final t = raw.trim();
    return RegExp(r'^[A-Za-z0-9_-]{4,128}$').hasMatch(t) ? t : null;
  }

  static Future<void> store(String token) async =>
      (await SharedPreferences.getInstance()).setString(prefsKey, token);

  static Future<String?> pending() async {
    final t = (await SharedPreferences.getInstance()).getString(prefsKey);
    return t == null || t.isEmpty ? null : t;
  }

  static Future<void> clear() async =>
      (await SharedPreferences.getInstance()).remove(prefsKey);
}
