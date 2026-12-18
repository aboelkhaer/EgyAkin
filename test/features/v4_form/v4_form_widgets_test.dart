import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/domain/number_range.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/smart_number_field.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

const _creatinine = NumberRange(
  unit: 'mg/dL',
  refMin: 0.7,
  refMax: 1.3,
  warnMin: 0.2,
  warnMax: 12,
  hardMin: 0,
  hardMax: 40,
);
void main() {
  testWidgets('number field normalises while typing and shows unit and hint', (
    tester,
  ) async {
    String? sent;
    await pumpDesktop(
      tester,
      Scaffold(
        body: SmartNumberField(
          questionId: '80',
          label: 'Creatinine',
          range: _creatinine,
          onChanged: (v) => sent = v,
        ),
      ),
      rtl: true,
    );
    await tester.enterText(find.byType(TextField), '١٫٥');
    await tester.pump();
    expect(sent, '1.5');
    expect(find.text('1.5'), findsOneWidget);
    expect(find.text('mg/dL'), findsOneWidget);
    expect(find.textContaining('0.7–1.3'), findsOneWidget);
    expect(find.byKey(const ValueKey('smart-number-message-80')), findsNothing);
  }, variant: desktopWidths);

  testWidgets('unlikely value warns, impossible value shows danger', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      Scaffold(
        body: SmartNumberField(
          questionId: '80',
          label: 'Creatinine',
          range: _creatinine,
          onChanged: (_) {},
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), '15');
    await tester.pump();
    expect(
      find.text('Unlikely value. Check it before saving.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), '900');
    await tester.pump();
    expect(find.text('This value is not possible. Check it.'), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('server 422 message shows until the value is edited', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      Scaffold(
        body: SmartNumberField(
          questionId: '95',
          label: 'Potassium',
          range: const NumberRange(unit: 'mEq/L'),
          initialValue: '40',
          serverMessage: 'Potassium 40 mEq/L is not possible.',
          serverRefused: true,
          onChanged: (_) {},
        ),
      ),
    );
    expect(find.text('Potassium 40 mEq/L is not possible.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '4');
    await tester.pump();
    expect(find.text('Potassium 40 mEq/L is not possible.'), findsNothing);
  }, variant: desktopWidths);
}
