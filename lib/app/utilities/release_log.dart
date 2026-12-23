import 'package:flutter/foundation.dart';

/// Turns [debugPrint] off in release builds.
///
/// Unlike `dart:developer`'s `log`, [debugPrint] still writes to the device
/// log in a release build, where other tools on the phone or a computer
/// plugged into it can read patient names and links. Each isolate has its own
/// [debugPrint], so the push background handler calls this too.
void silenceReleaseLogs({bool release = kReleaseMode}) {
  if (!release) return;
  debugPrint = (String? message, {int? wrapWidth}) {};
}
