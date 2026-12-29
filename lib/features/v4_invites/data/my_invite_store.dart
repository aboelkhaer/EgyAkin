import 'package:flutter/foundation.dart';

import '../../v4_patient_api/patient_api_exception.dart';
import '../../v4_patient_api/patient_api_switch.dart';
import 'doctor_invite.dart';
import 'doctor_invite_api.dart';

/// My invite link, kept for the session. Its answer is also how the app knows
/// that the server is v4.1, which writing mentions needs. Null until it
/// answers, and always on an older server.
class MyInviteStore extends ValueNotifier<DoctorInvite?> {
  MyInviteStore(this._api) : super(null);

  final DoctorInviteApi _api;

  bool _tooOld = false;
  Future<void>? _loading;
  int _session = 0;

  /// No link yet, and the server may still give one.
  bool get isWaiting => value == null && PatientApiSwitch.useV4 && !_tooOld;

  /// Asks the server unless it answered before. [refresh] brings new counts.
  Future<void> load({bool refresh = false}) {
    if (!PatientApiSwitch.useV4 || _tooOld) return Future.value();
    if (value != null && !refresh) return Future.value();
    return _loading ??= _load(_session);
  }

  Future<void> _load(int session) async {
    try {
      final invite = await _api.mine();
      if (session == _session) value = invite;
    } on PatientApiException catch (e) {
      // Anything else may pass: the next call asks again.
      if (session == _session && e.failure == PatientApiFailure.notFound) {
        _tooOld = true;
      }
    } finally {
      if (session == _session) _loading = null;
    }
  }

  Future<bool> hasV41() async {
    await load();
    return value != null;
  }

  /// The link belongs to one doctor: signing out forgets it.
  void clear() {
    _session++;
    _loading = null;
    _tooOld = false;
    value = null;
  }
}
