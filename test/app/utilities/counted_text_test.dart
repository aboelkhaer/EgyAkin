import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Arabic has a word for 1, for 2, for 3 to 10 and for the rest', () {
    CountForm form(int n) => countForm(n, arabic: true);

    expect(form(1), CountForm.one);
    expect(form(2), CountForm.two);
    expect([3, 10, 103, 110].map(form), everyElement(CountForm.few));
    expect([0, 11, 20, 100, 101, 102].map(form), everyElement(CountForm.other));
  });

  test('English has a word for 1 and one for the rest', () {
    expect(countForm(1, arabic: false), CountForm.one);
    expect(
      [0, 2, 5, 11].map((n) => countForm(n, arabic: false)),
      everyElement(CountForm.other),
    );
  });

  test('a counted text is never shown without its number words', () {
    final keys =
        (jsonDecode(File('assets/translations/ar.json').readAsStringSync())
                as Map<String, dynamic>)
            .keys
            .toSet();
    final counted = [
      for (final key in keys)
        if (key.endsWith(' (few)')) key.substring(0, key.length - 6),
    ];
    expect(counted, isNotEmpty);

    final missing = [
      for (final key in counted)
        for (final form in ['', ' (one)', ' (two)'])
          if (!keys.contains('$key$form')) '$key$form',
    ];
    expect(missing, isEmpty);

    // context.tr() of such a key would say "5 مريضًا".
    final plain = <String>[];
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final code = file.readAsStringSync();
      for (final key in counted) {
        if (RegExp(r"\.tr\(\s*'" + RegExp.escape(key) + "'").hasMatch(code)) {
          plain.add('${file.path}: $key');
        }
      }
    }
    // An age such as 0.5 has no word of its own.
    plain.removeWhere((line) => line.endsWith(': {n} years'));
    expect(plain, isEmpty, reason: 'use context.trCount()');
  });
}
