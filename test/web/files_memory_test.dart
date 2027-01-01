@TestOn('browser')
library;

import 'dart:typed_data';

import 'package:egy_akin/app/utilities/local_files.dart';
import 'package:egy_akin/app/utilities/page_language.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web/web.dart' as web;

void main() {
  test('a freed file leaves the memory, the others stay', () async {
    final before = LocalFiles.heldCount;
    final sent = LocalFiles.fromBytes(Uint8List.fromList([1, 2, 3]));
    final kept = LocalFiles.fromBytes(Uint8List.fromList([4, 5]));
    expect(LocalFiles.heldCount, before + 2);
    LocalFiles.free([sent, null]);
    expect(LocalFiles.heldCount, before + 1);
    expect(await LocalFiles.readBytes(kept), [4, 5]);
    LocalFiles.freeAll();
    expect(LocalFiles.heldCount, 0);
  });

  test('the page names its language', () {
    setPageLanguage('ar');
    expect(web.document.documentElement?.getAttribute('lang'), 'ar');
  });
}
