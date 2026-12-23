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
}
