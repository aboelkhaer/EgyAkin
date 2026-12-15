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
}
