@TestOn('browser')
library;

import 'package:egy_akin/app/services/browser_storage.dart';
import 'package:egy_akin/app/services/idle_session.dart';
import 'package:egy_akin/app/services/kept_drafts.dart';
import 'package:flutter_test/flutter_test.dart';

/// Run with `flutter test --platform chrome`.
void main() {
  test('the last use is shared, drafts stay in the tab', () async {
    IdleSession().touch();
    expect(IdleSession().isOver, isFalse);
    expect(readBrowser('egyakin_last_active'), isNotNull);

    final store = TabDraftStore();
    writeTab('someone_else', 'x');
    await store.write('5|file:1', 'a');
    await store.write('5|file:12', 'b');
    expect(await store.read('5|file:1'), 'a');
    expect(await store.readAll(), {'5|file:1': 'a', '5|file:12': 'b'});
    await store.delete('5|file:1');
    expect(await store.read('5|file:1'), isNull);
    await store.reset();
    expect(await store.readAll(), isEmpty);
    expect(readTab('someone_else'), hasLength(1));
  });
}
