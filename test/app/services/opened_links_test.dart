import 'dart:convert';

import 'package:egy_akin/app/services/deep_link_handler.dart';
import 'package:egy_akin/app/services/doctor_leftovers.dart';
import 'package:egy_akin/app/utilities/lunch_url.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_centers/data/center_invite_link.dart';
import 'package:egy_akin/features/v4_invites/data/doctor_invite_link.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _events = 'com.llfbandit.app_links/events';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  testWidgets('the newest opened post waits for Home, not the first', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    messenger
      ..setMockMethodCallHandler(
        const MethodChannel('com.llfbandit.app_links/messages'),
        (_) async => null,
      )
      ..setMockMethodCallHandler(const MethodChannel(_events), (_) async => null);
    await tester.pumpWidget(const SizedBox());
    DeepLinkHandler().initialize(tester.element(find.byType(SizedBox)));
    await tester.pump();

    Future<void> open(String link) async {
      await messenger.handlePlatformMessage(
        _events,
        const StandardMethodCodec().encodeSuccessEnvelope(link),
        (_) {},
      );
      await tester.pump();
    }

    await open('https://test.egyakin.com/post/1');
    await open('https://test.egyakin.com/post/2');
    expect(await DeepLinkHandler().getPendingPostIdAsync(), '2');
    expect(await DeepLinkHandler().getPendingPostIdAsync(), isNull);
    await tester.pump(const Duration(seconds: 4));
  });

  test('signing out on purpose forgets every opened link', () async {
    const links = [
      AppLocalStrings.pendingInviteToken,
      AppLocalStrings.pendingInviteConsultationId,
      CenterInviteLink.prefsKey,
      DoctorInviteLink.prefsKey,
      'pending_post_id',
    ];
    SharedPreferences.setMockInitialValues({
      for (final key in links) key: 'x',
      'selected_language': 'ar',
    });
    await DoctorLeftovers.clearPendingLinks();
    final settings = await SharedPreferences.getInstance();
    expect(settings.getKeys(), {'selected_language'});
  });

  test('a file nothing opens: no outside viewer, no address shown', () async {
    final asked = <String>[];
    Future<Object?> refuse(MethodCall call) async {
      asked.add(jsonEncode(call.arguments));
      return false;
    }

    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      refuse,
    );
    const file = 'https://test.egyakin.com/storage/pdfs/secret.pdf';
    // Android's own plugin answers on an Android phone only.
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    for (final outside in [true, false]) {
      String? problem;
      await launchURL(
        url: file,
        onError: (message) => problem = message,
        externalBrowserOnly: outside,
      );
      expect(problem, 'No app can open this file.');
    }
    debugDefaultTargetPlatformOverride = null;
    expect(asked, isNotEmpty);
    expect(asked.where((call) => !call.contains(file)), isEmpty);
  });
}
