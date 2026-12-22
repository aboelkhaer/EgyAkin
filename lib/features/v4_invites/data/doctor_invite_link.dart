import 'package:shared_preferences/shared_preferences.dart';

import '../../v4_patient_api/patient_api_exception.dart';
import 'doctor_invite_api.dart';

/// The invite of a colleague that was opened on this device, kept until the
/// new account is made. It shares `/invite/…` with consultation invites; its
/// token starts with `dr-`.
abstract final class DoctorInviteLink {
  static const prefsKey = 'pending_doctor_invite_token';

  static bool isToken(String token) => token.startsWith('dr-');

  static Future<void> store(String token) async =>
      (await SharedPreferences.getInstance()).setString(prefsKey, token);

  static Future<String?> pending() async {
    final token = (await SharedPreferences.getInstance()).getString(prefsKey);
    return token == null || token.isEmpty ? null : token;
  }

  static Future<void> clear() async =>
      (await SharedPreferences.getInstance()).remove(prefsKey);

  /// Tells the server who invited this account. Answers its thanks, or null
  /// when there is nothing to say: no invite, one that is not for this
  /// account, or no answer now (kept for the next start).
  static Future<String?> accept(DoctorInviteApi api) async {
    final token = await pending();
    if (token == null) return null;
    try {
      final thanks = await api.accept(token);
      await clear();
      return thanks.isEmpty ? null : thanks;
    } on PatientApiException catch (e) {
      switch (e.failure) {
        case PatientApiFailure.offline ||
            PatientApiFailure.signedOut ||
            PatientApiFailure.throttled ||
            PatientApiFailure.failed:
          break;
        default:
          await clear();
      }
      return null;
    }
  }
}
