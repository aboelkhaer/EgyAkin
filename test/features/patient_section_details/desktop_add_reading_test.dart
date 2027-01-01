import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/patient_section_details/presentation/models/repeatable_reading_entry.dart';
import 'package:egy_akin/features/patient_section_details/presentation/widgets/add_repeatable_reading_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

void main() {
  testWidgets('add reading opens as a dialog and takes typed numbers', (
    tester,
  ) async {
    RepeatableReadingEntry? saved;
    await pumpDesktop(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              saved = await showAddRepeatableReadingSheet(
                context: context,
                keyboardType: 'number',
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byIcon(Icons.backspace_outlined), findsNothing);

    await tester.tap(find.text(AppStrings.fieldValue));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '12.5');
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();
    expect(saved?.value, '12.5');
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('a value that is no number stays in the sheet and says so', (
    tester,
  ) async {
    RepeatableReadingEntry? saved;
    await pumpDesktop(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              saved = await showAddRepeatableReadingSheet(
                context: context,
                keyboardType: 'number',
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.fieldValue));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '1.2.3');
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();

    expect(saved, isNull);
    expect(find.text('Enter a number, for example 1.5'), findsOneWidget);
  });

  testWidgets('an old reading of a day to come must get a real day first', (
    tester,
  ) async {
    var closed = false;
    await pumpDesktop(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              await showAddRepeatableReadingSheet(
                context: context,
                keyboardType: 'number',
                initialEntry: RepeatableReadingEntry(
                  dateTime: DateTime.now().add(const Duration(days: 40)),
                  value: '1.4',
                ),
              );
              closed = true;
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();
    expect(closed, isFalse);

    await tester.tap(find.text(AppStrings.today));
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppStrings.save));
    await tester.pumpAndSettle();
    expect(closed, isTrue);
  });
}
