import '../../app/constants/api_end_point.dart';

/// `patient_api_version` from the v4 settings (set by an admin): 3 opens
/// today's patient screens, 4 opens the v4 patient file. Read at start-up;
/// stays 3 when the setting is absent, the call fails, or the app talks v3.
abstract final class PatientApiSwitch {
  static int _version = 3;

  static int get version => _version;

  static void apply(int? version) => _version = version == 4 ? 4 : 3;

  static bool get useV4 => _version == 4 && ApiEndPoint.versioning != 'v3';
}
