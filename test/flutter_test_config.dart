import 'dart:async';

import 'package:egy_akin/features/agreements/agreements.dart';

/// Screens behind an agreement (AI, community rules) are tested as a doctor
/// who agreed before; test/features/agreements tests the asking itself.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  Agreements.assumeAgreed = true;
  await testMain();
}
