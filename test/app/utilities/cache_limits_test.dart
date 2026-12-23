import 'dart:io';

import 'package:egy_akin/app/shared/functions/clean_old_temp_files.dart';
import 'package:egy_akin/app/utilities/trim_oldest.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('trimOldest drops the first ones in', () {
    final cache = {'a': 1, 'b': 2, 'c': 3};
    expect(trimOldest(cache, 2), [1]);
    expect(cache.keys, ['b', 'c']);
    expect(trimOldest(cache, 2), isEmpty);
  });

  test('trimOldest copes with null values', () {
    final cache = <String, int?>{'a': null, 'b': 2};
    expect(trimOldest(cache, 1), [null]);
    expect(cache, {'b': 2});
  });

  test('only the app\'s own old files leave the temp folder', () async {
    final dir = await Directory.systemTemp.createTemp('clean_test');
    addTearDown(() => dir.delete(recursive: true));
    final now = DateTime(2026, 12, 23);
    File file(String name, Duration age) => File('${dir.path}/$name')
      ..writeAsStringSync('x')
      ..setLastModifiedSync(now.subtract(age));

    final old = file('notif_1.jpg', const Duration(days: 8));
    final oldImage = file('optimized_image_1.jpg', const Duration(days: 30));
    final recent = file('chat_voice_2.m4a', const Duration(days: 1));
    final foreign = file('something_else.db', const Duration(days: 90));

    expect(await cleanOldTempFiles(directory: dir, now: now), 2);
    expect(old.existsSync(), isFalse);
    expect(oldImage.existsSync(), isFalse);
    expect(recent.existsSync(), isTrue);
    expect(foreign.existsSync(), isTrue);
  });

  test('a missing folder is not an error', () async {
    expect(
      await cleanOldTempFiles(directory: Directory('/nowhere/at/all')),
      0,
    );
  });
}
