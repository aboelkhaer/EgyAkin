import 'package:flutter/foundation.dart';

/// Use instead of `dart:io` [Platform], which throws on web.
abstract final class AppPlatform {
  static bool get isWeb => kIsWeb;

  static bool get isIOS =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  static bool get isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Native iOS / Android build (not the browser).
  static bool get isMobileApp => isIOS || isAndroid;
}
