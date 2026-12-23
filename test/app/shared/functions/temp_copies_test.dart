import 'dart:io';

import 'package:egy_akin/app/shared/functions/clean_old_temp_files.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory root;
  late Directory temp;

  setUp(() {
    root = Directory.systemTemp.createTempSync('egyakin_temp_copies');
    temp = Directory('${root.path}/cache')..createSync();
  });
  tearDown(() => root.deleteSync(recursive: true));

  File file(String name) => File('${root.path}/$name')
    ..createSync(recursive: true)
    ..writeAsStringSync('x');

  test('sign-out removes recordings, photos and picked copies', () async {
    final own = [
      file('cache/record_1.m4a'),
      file('cache/ai_case_1.m4a'),
      file('cache/ai_read_1_lab.jpg'),
      file('cache/image_picker_1.jpg'),
      file('cache/chat_doc_1.pdf'),
      file('cache/file_picker/1700000000000/lab.pdf'),
      file('cache/3f2504e0-4f89-41d3-9a0c-0305e82c3301/lab.jpg'),
      file('cache/3F2504E0-4F89-41D3-9A0C-0305E82C3301/lab.pdf'),
    ];
    final others = [
      file('cache/libCachedImageData/a.png'),
      file('cache/WebView/x'),
      file('cache/something.db'),
    ];
    await clearTempFilesOnSignOut(directory: temp);
    expect(own.where((f) => f.existsSync()), isEmpty);
    expect(others.every((f) => f.existsSync()), isTrue);
  });

  test('the weekly clean-up leaves a pick of today alone', () async {
    final today = file('cache/3f2504e0-4f89-41d3-9a0c-0305e82c3301/lab.jpg');
    final recording = file('cache/record_1.m4a');
    expect(await cleanOldTempFiles(directory: temp), 0);
    expect(today.existsSync() && recording.existsSync(), isTrue);
    expect(
      await cleanOldTempFiles(
        directory: temp,
        now: DateTime.now().add(const Duration(days: 8)),
      ),
      2,
    );
  });

  test('only copies in the temporary folder are deleted', () async {
    final copy = file('cache/record_1.m4a');
    final original = file('Documents/scan.pdf');
    final sneaky = File('${temp.path}/../Documents/scan.pdf');
    await deleteTempCopies([
      copy,
      original,
      sneaky,
      null,
      File('${temp.path}/gone.m4a'),
    ], directory: temp);
    expect(copy.existsSync(), isFalse);
    expect(original.existsSync(), isTrue);
  });
}
