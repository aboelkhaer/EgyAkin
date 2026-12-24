import 'package:egy_akin/app/utilities/app_platform.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// The phone's own switch for this app's notifications. While it is off
/// nothing arrives, whatever the switches inside the app say.
class PhoneNotifications {
  const PhoneNotifications();

  static const _settingsChannel = MethodChannel('com.incode.EgyAkin/settings');

  /// True only when the phone says so: a browser, or an answer that does not
  /// come, never shows a warning.
  Future<bool> areOff() async {
    final status = await _status();
    return status == AuthorizationStatus.denied ||
        status == AuthorizationStatus.notDetermined;
  }

  /// Asks when the phone was never asked. After a refusal it shows no
  /// question again, so the app's page in the phone's settings opens.
  Future<void> turnOn() async {
    if (!AppPlatform.isMobileApp) return;
    try {
      if (AppPlatform.isAndroid) {
        await _settingsChannel.invokeMethod<void>('openNotificationSettings');
      } else if (await _status() == AuthorizationStatus.notDetermined) {
        await FirebaseMessaging.instance.requestPermission();
      } else {
        await launchUrl(Uri.parse('app-settings:'));
      }
    } catch (_) {
      // The notice stays on the page and says what is off.
    }
  }

  Future<AuthorizationStatus?> _status() async {
    if (!AppPlatform.isMobileApp) return null;
    try {
      final settings = await FirebaseMessaging.instance
          .getNotificationSettings();
      return settings.authorizationStatus;
    } catch (_) {
      return null;
    }
  }
}
