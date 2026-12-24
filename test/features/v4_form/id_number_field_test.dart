import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/id_number_field.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/latin_digits_formatter.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _phone = IdentifierType(
  key: 'phone',
  name: 'Phone',
  regex: r'^[0-9]{7,15}$',
  minLength: 7,
  maxLength: 15,
);
const _passport = IdentifierType(
  key: 'passport',
  name: 'Passport',
  regex: r'^[A-Z0-9]{5,20}$',
  minLength: 5,
  maxLength: 20,
);

Future<List<String>> _pump(
  WidgetTester tester,
  IdentifierType type, {
  String? error,
}) async {
  final typed = <String>[];
  await tester.pumpWidget(
    BlocProvider<LocalizationBloc>(
      create: (_) => LocalizationBloc(),
      child: MaterialApp(
        home: Scaffold(
          body: IdNumberField.of(
            type,
            label: type.name,
            error: error,
            onChanged: typed.add,
          ),
        ),
      ),
    ),
  );
  return typed;
}

final _message = find.byKey(const ValueKey('id-number-message'));

Future<void> _leave(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

void main() {
  test('digits only, with the cursor kept in its place', () {
    const formatter = LatinDigitsFormatter();
    final out = formatter.formatEditUpdate(
      const TextEditingValue(text: '290'),
      const TextEditingValue(
        text: '٢٩x0',
        selection: TextSelection.collapsed(offset: 3),
      ),
    );
    expect(out.text, '290');
    expect(out.selection.extentOffset, 2);
  });

  testWidgets('phone: a range of lengths, no count', (tester) async {
    final typed = await _pump(tester, _phone);
    await tester.enterText(find.byType(TextField), '+20 100');
    await tester.pumpAndSettle();
    expect(typed, ['20100']);
    expect(find.byKey(const ValueKey('id-number-count')), findsNothing);
    expect(_message, findsNothing);
    await _leave(tester);
    expect(
      find.text('This number is too short. It has at least 7 digits.'),
      findsOneWidget,
    );
    await tester.enterText(find.byType(TextField), '+20 100 123 4567');
    await _leave(tester);
    expect(typed.last, '201001234567');
    expect(_message, findsNothing);
  });

  testWidgets('passport keeps its letters', (tester) async {
    final typed = await _pump(tester, _passport);
    await tester.enterText(find.byType(TextField), 'A1234567');
    await _leave(tester);
    expect(typed, ['A1234567']);
    expect(_message, findsNothing);
  });

  testWidgets('an empty field says nothing; the server is shown first', (
    tester,
  ) async {
    await _pump(tester, _phone);
    await tester.tap(find.byType(TextField));
    await _leave(tester);
    expect(_message, findsNothing);
    await _pump(tester, _phone, error: 'Taken');
    expect(find.text('Taken'), findsOneWidget);
  });
}
