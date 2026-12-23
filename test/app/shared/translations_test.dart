import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Every text the app asks for in Arabic must be in the Arabic file: a
/// missing one shows in English.
void main() {
  Map<String, dynamic> read(String name) =>
      jsonDecode(File('assets/translations/$name.json').readAsStringSync())
          as Map<String, dynamic>;

  test('every English text has its Arabic', () {
    final en = read('en').keys.toSet();
    final ar = read('ar').keys.toSet();
    expect(en.difference(ar), isEmpty);
  });

  test('every text written in context.tr has its Arabic', () {
    final ar = read('ar');
    final call = RegExp(
      r"""\.tr\(\s*(?:'((?:[^'\\$]|\\.)+)'|"((?:[^"\\$]|\\.)+)")\s*,?\s*\)""",
    );
    final missing = <String>{};
    for (final file in Directory('lib').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      for (final m in call.allMatches(file.readAsStringSync())) {
        final key = (m[1] ?? m[2])!
            .replaceAll(r"\'", "'")
            .replaceAll(r'\"', '"')
            .replaceAll(r'\n', '\n');
        if (!ar.containsKey(key)) missing.add('${file.path}: $key');
      }
    }
    expect(missing, isEmpty);
  });
}
