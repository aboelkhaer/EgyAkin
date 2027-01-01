import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../exports.dart';

/// Which patient screens open, when the settings could not be read at start:
/// the ones of the last time they were. They are asked for again with Home.
abstract final class PatientVersionAtStart {
  static const prefsKey = 'last_patient_api_version';

  static bool _unread = false;
  static bool _asking = false;

  /// The server answered: [version] counts now, and next time it does not.
  static Future<void> answered(int? version) async {
    _unread = false;
    PatientApiSwitch.apply(version);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(prefsKey, PatientApiSwitch.version);
  }

  /// The server did not answer.
  static Future<void> failed() async {
    _unread = true;
    final prefs = await SharedPreferences.getInstance();
    PatientApiSwitch.apply(prefs.getInt(prefsKey));
  }

  /// Asks again when the start could not. True when other screens open from
  /// now on, so the open page has to be drawn again.
  static Future<bool> askAgain() async {
    if (!_unread || _asking || !sl.isRegistered<GetAppSettingsUsecase>()) {
      return false;
    }
    _asking = true;
    try {
      final before = PatientApiSwitch.useV4;
      final result = await sl<GetAppSettingsUsecase>().execute(NoParams());
      final settings = result.fold((_) => null, (settings) => settings);
      if (settings == null) return false;
      SupportContact.apply(settings.supportEmail);
      await answered(settings.patientApiVersion);
      return PatientApiSwitch.useV4 != before;
    } finally {
      _asking = false;
    }
  }
}
