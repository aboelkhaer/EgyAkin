import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/domain/number_range.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/smart_number_field.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

/// What the number box says about a value that can't be right (D4).
void main() {
  Future<List<(String, String?)>> pump(
    WidgetTester tester,
    NumberRange range, {
    List<UnitOption> units = const [],
  }) async {
    final entries = <(String, String?)>[];
    await pumpDesktop(
      tester,
      Scaffold(
        body: SmartNumberField(
          questionId: 'x',
          label: 'Value',
          range: range,
          units: units,
          unit: range.unit,
          onEntry: (text, unit) => entries.add((text, unit)),
        ),
      ),
    );
    return entries;
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(EditableText), text);
    await tester.pumpAndSettle();
  }

  const message = ValueKey('smart-number-message-x');

  testWidgets('a value that fits another unit offers that unit', (
    tester,
  ) async {
    final entries = await pump(
      tester,
      const NumberRange(
        unit: 'mg/dL',
        refMin: 0.6,
        refMax: 1.3,
        warnMax: 15,
        hardMin: 0,
        hardMax: 50,
      ),
      units: const [
        UnitOption(unit: 'mg/dL', isMain: true),
        UnitOption(unit: 'µmol/L', factor: 0.0113),
      ],
    );
    await type(tester, '120');
    expect(find.text('Did you mean µmol/L?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('use-unit-x')));
    await tester.pumpAndSettle();
    expect(entries.last, ('120', 'µmol/L'));
    expect(find.byKey(message), findsNothing);

    await type(tester, '1.1');
    expect(entries.last, ('1.1', 'µmol/L'));
  }, variant: desktopWidths);

  testWidgets('a counted value is a whole number', (tester) async {
    await pump(
      tester,
      const NumberRange(unit: 'bpm', hardMin: 0, hardMax: 300, wholeOnly: true),
    );
    await type(tester, '72.5');
    expect(find.text('Write a whole number.'), findsOneWidget);
    await type(tester, '72');
    expect(find.byKey(message), findsNothing);
  }, variant: desktopWidths);

  testWidgets('a temperature in °F is named, others are only refused', (
    tester,
  ) async {
    await pump(
      tester,
      const NumberRange(
        unit: '°C',
        warnMin: 34,
        warnMax: 41,
        hardMin: 25,
        hardMax: 45,
      ),
    );
    await type(tester, '98.6');
    expect(find.text('Is it in °F? Write it in °C.'), findsOneWidget);
    await type(tester, '60');
    expect(
      find.text('This value is not possible. Check it.'),
      findsOneWidget,
    );
    await type(tester, '42');
    expect(find.text('Unusual value. Please check it.'), findsOneWidget);
    await type(tester, '37');
    expect(find.byKey(message), findsNothing);
  }, variant: desktopWidths);
}
