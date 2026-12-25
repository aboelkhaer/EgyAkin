import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../features/desktop_harness.dart';

void main() {
  test('a typed date is day, month, year, never the other way round', () {
    final day = DateTime(2026, 12, 24);
    for (final typed in [
      '24/12/2026',
      '24-12-2026',
      '24.12.2026',
      '2026-12-24',
      '٢٤/١٢/٢٠٢٦',
      ' 24 / 12 / 2026 ',
      '\u206624/12/2026\u2069',
    ]) {
      expect(DayFirstDate.parse(typed), day, reason: typed);
    }
    for (final typed in [
      '12/24/2026',
      '31/02/2026',
      '24/12/26',
      '24/12',
      'today',
      '',
      null,
    ]) {
      expect(DayFirstDate.parse(typed), isNull, reason: '$typed');
    }
    expect(DayFirstDate.format(DateTime(2026, 3, 4)), '04/03/2026');
    expect(DayFirstDate.stored(DateTime(2026, 3, 4)), '2026-03-04');
  });

  for (final rtl in [false, true]) {
    testWidgets('the box takes a typed day${rtl ? ', in Arabic' : ''}', (
      tester,
    ) async {
      DateTime? day;
      await pumpDesktop(
        tester,
        Scaffold(
          body: StatefulBuilder(
            builder: (_, setState) => NLDateField(
              label: 'Date',
              value: day,
              onPicked: (d) => setState(() => day = d),
            ),
          ),
        ),
        rtl: rtl,
      );
      await tester.tap(find.byType(NLDateField));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.edit_outlined));
      await tester.pumpAndSettle();
      expect(find.text(DayFirstDate.pattern), findsWidgets);
      final box = find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.byType(EditableText),
      );
      // Month first is said, not guessed.
      await tester.enterText(box, '12/24/2020');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(day, isNull);
      expect(
        find.text('Write the day, the month, then the year: 24/12/2026.'),
        findsOneWidget,
      );
      await tester.enterText(box, '٢٤/١٢/٢٠٢٠');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(day, DateTime(2020, 12, 24));
      expect(
        find.textContaining(rtl ? '24 ديسمبر 2020' : '24 Dec 2020'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }, variant: desktopWidths);
  }

  testWidgets('a day after today is refused', (tester) async {
    DateTime? day;
    await pumpDesktop(
      tester,
      Scaffold(
        body: NLDateField(
          label: 'Date',
          value: null,
          onPicked: (d) => day = d,
        ),
      ),
    );
    await tester.tap(find.byType(NLDateField));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.byType(EditableText),
      ),
      DayFirstDate.format(DateTime.now().add(const Duration(days: 2))),
    );
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(day, isNull);
    expect(find.text("This date can't be used here."), findsOneWidget);
  }, variant: desktopWidths);
}
