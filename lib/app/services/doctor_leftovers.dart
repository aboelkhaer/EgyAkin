import 'package:egy_akin/app/constants/local_storage_key.dart';
import 'package:egy_akin/app/services/kept_drafts.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What the app remembers for a doctor between visits: calculator history, AI
/// drafts to review, answers not saved yet. It stays through a session that
/// ended, for the same doctor, and never reaches another one.
class DoctorLeftovers {
  DoctorLeftovers._();

  static const _ownerKey = 'leftovers_doctor_id';
  static const _aiDraftPrefix = 'v4_ai_draft_';

  /// [doctorId] is signed in here: clears what another doctor left.
  static Future<void> claim(SharedPreferences settings, int? doctorId) async {
    if (doctorId == null) return;
    final owner = settings.getInt(_ownerKey);
    if (owner == doctorId) return;
    if (owner != null) {
      await settings.remove(AppLocalStrings.gfrCalculatorHistory);
      for (final key in settings.getKeys().toList()) {
        if (key.startsWith(_aiDraftPrefix)) await settings.remove(key);
      }
      await clearDrafts();
    }
    await settings.setInt(_ownerKey, doctorId);
  }

  /// The doctor signed out on purpose: no patient answers stay behind.
  static Future<void> clearDrafts() async {
    final sl = GetIt.instance;
    if (sl.isRegistered<KeptDrafts>()) await sl<KeptDrafts>().clear();
  }
}
