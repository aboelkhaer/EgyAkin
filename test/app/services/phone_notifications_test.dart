import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/services/phone_notifications.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const channel = MethodChannel('com.incode.EgyAkin/settings');

  testWidgets("Android opens this app's notifications page in the settings", (
    tester,
  ) async {
    final calls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call.method);
      return null;
    });
    await const PhoneNotifications().turnOn();
    expect(calls, ['openNotificationSettings']);

    // An older build without the channel: nothing breaks.
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      null,
    );
    await tester.runAsync(() => const PhoneNotifications().turnOn());
    expect(tester.takeException(), isNull);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets(
    'no warning where the phone cannot answer',
    (tester) async {
      final off = await tester.runAsync(
        () => const PhoneNotifications().areOff(),
      );
      expect(off, isFalse);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  test('the native side answers the same channel and method', () {
    final kotlin = File(
      'android/app/src/main/kotlin/com/incode/EgyAkin/MainActivity.kt',
    ).readAsStringSync();
    expect(kotlin, contains('"${channel.name}"'));
    expect(kotlin, contains('"openNotificationSettings"'));
  });

  test('both texts are translated', () {
    final arabic =
        jsonDecode(File('assets/translations/ar.json').readAsStringSync())
            as Map<String, dynamic>;
    for (final text in [
      'Notifications are off on this phone, so nothing reaches you here, '
          'whatever you choose below.',
      'Turn on notifications',
    ]) {
      expect(arabic[text], isNotNull);
      expect(arabic[text], isNot(text));
    }
  });
}
