import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Smoke test for the translation files every screen reads its text from.
void main() {
  Map<String, dynamic> load(String language) =>
      jsonDecode(File('assets/translations/$language.json').readAsStringSync())
          as Map<String, dynamic>;

  test('English and Arabic translations load and have no empty text', () {
    for (final language in ['en', 'ar']) {
      final strings = load(language);
      expect(strings, isNotEmpty, reason: language);
      final empty = strings.entries
          .where((entry) => entry.value.toString().trim().isEmpty)
          .map((entry) => entry.key);
      expect(empty, isEmpty, reason: '$language has empty text');
    }
  });

  test('every English text has an Arabic one', () {
    final arabic = load('ar');
    // Arabic writes "one" in the plain key and adds extra plural forms.
    final missing = load('en').keys.where(
      (key) => !arabic.containsKey(key) && !key.endsWith('_one'),
    );
    expect(missing, isEmpty);
  });
}
