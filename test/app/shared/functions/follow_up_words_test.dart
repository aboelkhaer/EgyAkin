import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/shared/functions/follow_up_words.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../features/desktop_harness.dart';

void main() {
  testWidgets('a follow-up says when it is due, then how late it is', (
    tester,
  ) async {
    await pumpDesktop(tester, const Scaffold(body: SizedBox(key: Key('at'))));
    final context = tester.element(find.byKey(const Key('at')));
    final now = DateTime(2026, 12, 25, 23, 30);
    String words(DateTime date) => followUpWords(context, date, now: now)!.text;

    expect(followUpWords(context, null), isNull);
    expect(words(DateTime(2026, 12, 29)), 'Due on 29 Dec');
    expect(words(DateTime(2026, 12, 26)), 'Due on 26 Dec');
    expect(words(DateTime(2026, 12, 25)), 'Due today');
    expect(words(DateTime(2026, 12, 24)), 'Overdue by 1 day');
    expect(words(DateTime(2026, 12, 22)), 'Overdue by 3 days');
    expect(
      followUpWords(context, DateTime(2026, 12, 22), now: now)!.when,
      FollowUpWhen.overdue,
    );
  }, variant: desktopWidths);

  test('more than ten days late reads well in both languages', () {
    String text(String language) => (jsonDecode(
              File('assets/translations/$language.json').readAsStringSync(),
            )
            as Map)['Overdue by more than ten: {n} days'] as String;
    expect(text('en'), 'Overdue by {n} days');
    expect(text('ar'), 'متأخرة {n} يومًا');
  });
}
