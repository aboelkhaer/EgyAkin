import 'package:egy_akin/app/services/site_arrival.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final service = LocalizationService.instance;

  Future<String> start(
    WidgetTester tester,
    Locale phone,
    Map<String, Object> stored,
  ) async {
    tester.platformDispatcher.localeTestValue = phone;
    addTearDown(tester.platformDispatcher.clearLocaleTestValue);
    SharedPreferences.setMockInitialValues(stored);
    service.resetForTest();
    await tester.runAsync(service.initialize);
    return service.currentLanguageCode;
  }

  const egypt = Locale('ar', 'EG');

  testWidgets('a new install follows an Arabic phone and stays so', (
    tester,
  ) async {
    expect(await start(tester, egypt, {}), 'ar');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('selected_language'), 'ar');
  });

  testWidgets('other phone languages open in English', (tester) async {
    expect(await start(tester, const Locale('fr', 'FR'), {}), 'en');
    expect(await start(tester, const Locale('en', 'US'), {}), 'en');
  });

  testWidgets('a doctor who already uses the app keeps English', (
    tester,
  ) async {
    expect(
      await start(tester, egypt, {AppLocalStrings.keyToken: 'session'}),
      'en',
    );
    expect(await start(tester, egypt, {AppLocalStrings.isWelcomed: true}), 'en');
  });

  testWidgets('the chosen language always wins', (tester) async {
    expect(await start(tester, egypt, {'selected_language': 'en'}), 'en');
  });

  group('coming from the website', () {
    const english = Locale('en', 'US');

    void from(String query) {
      SiteArrival.read(Uri.parse('https://egyakin.com/app/$query'), web: true);
      addTearDown(() => SiteArrival.read(Uri(), web: true));
    }

    testWidgets('the app opens in the language of the page', (tester) async {
      from('?lang=ar&from=site');
      expect(await start(tester, english, {}), 'ar');
      // Installed with the device's language, never changed since.
      expect(await start(tester, english, {'selected_language': 'en'}), 'ar');
      from('?lang=en&from=site');
      expect(await start(tester, egypt, {}), 'en');
    });

    testWidgets('and follows the site again when its language changes', (
      tester,
    ) async {
      from('?lang=en&from=site');
      expect(
        await start(tester, english, {
          'selected_language': 'ar',
          'language_chosen': false,
        }),
        'en',
      );
    });

    testWidgets('a language picked in the app stays', (tester) async {
      from('?lang=ar&from=site');
      await start(tester, english, {'selected_language': 'en'});
      await tester.runAsync(() => service.changeLanguage('en'));
      service.resetForTest();
      await tester.runAsync(service.initialize);
      expect(service.currentLanguageCode, 'en');
      // Picked before the app marked the choice.
      from('?lang=en&from=site');
      expect(await start(tester, english, {'selected_language': 'ar'}), 'ar');
    });

    testWidgets('picking the language already shown counts as well', (
      tester,
    ) async {
      await start(tester, english, {'selected_language': 'en'});
      await tester.runAsync(() => service.changeLanguage('en'));
      from('?lang=ar&from=site');
      service.resetForTest();
      await tester.runAsync(service.initialize);
      expect(service.currentLanguageCode, 'en');
    });

    test('only a link of the website counts, and only on the web', () {
      from('?lang=ar');
      expect((SiteArrival.fromSite, SiteArrival.language), (false, null));
      from('?lang=fr&from=site');
      expect((SiteArrival.fromSite, SiteArrival.language), (true, null));
      SiteArrival.read(Uri.parse('https://x/?lang=ar&from=site'), web: false);
      expect((SiteArrival.fromSite, SiteArrival.language), (false, null));
    });
  });
}
