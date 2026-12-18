import 'package:egy_akin/features/record/domain/voice_language.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Auto sends an empty language so the server detects it', () {
    expect(VoiceLanguage.auto.code, '');
    expect(VoiceLanguage.arabic.code, 'ar');
    expect(VoiceLanguage.english.code, 'en');
  });

  test('analytics values are fixed codes', () {
    expect(
      VoiceLanguage.values.map((l) => l.analyticsValue),
      ['auto', 'ar', 'en'],
    );
  });
}
