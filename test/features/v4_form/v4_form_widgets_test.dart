import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/data/national_id_repository.dart';
import 'package:egy_akin/features/v4_form/domain/national_id.dart';
import 'package:egy_akin/features/v4_form/domain/number_range.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/national_id_field.dart';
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

class _IdRepo implements NationalIdRepository {
  _IdRepo(this.result);
  final NationalIdResult result;
  int calls = 0;

  @override
  Future<NationalIdResult?> parse(String nationalId) async {
    calls++;
    return result;
  }
}

void main() {
  testWidgets('number field normalises while typing and shows unit and hint',
      (tester) async {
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

  testWidgets('unlikely value warns, impossible value shows danger',
      (tester) async {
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
    expect(find.text('Unlikely value. Check it before saving.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '900');
    await tester.pump();
    expect(find.text('This value is not possible. Check it.'), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('server 422 message shows until the value is edited',
      (tester) async {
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

  testWidgets('national ID at 14 digits fills only empty questions',
      (tester) async {
    final repo = _IdRepo(const NationalIdResult(
      valid: true,
      age: 36,
      gender: 'Male',
      governorate: 'Cairo',
    ));
    Map<String, String>? filled;
    await pumpDesktop(
      tester,
      Scaffold(
        body: NationalIdField(
          label: 'National ID',
          repository: repo,
          currentAnswers: () => {'7': '40'},
          onChanged: (_) {},
          onFill: (f) => filled = f,
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), '2900101012345');
    await tester.pump();
    expect(repo.calls, 0);
    await tester.enterText(find.byType(TextField), '٢٩٠٠١٠١٠١٢٣٤٥٦');
    await tester.pump();
    expect(repo.calls, 1);
    expect(filled, {'8': 'Male', '11': 'Cairo'});
  }, variant: desktopWidths);

  testWidgets('invalid national ID shows the danger line', (tester) async {
    await pumpDesktop(
      tester,
      Scaffold(
        body: NationalIdField(
          label: 'National ID',
          repository: _IdRepo(const NationalIdResult(valid: false)),
          currentAnswers: () => {},
          onChanged: (_) {},
          onFill: (_) => fail('must not fill'),
        ),
      ),
    );
    await tester.enterText(find.byType(TextField), '12345678901234');
    await tester.pump();
    expect(find.text('This national ID is not valid.'), findsOneWidget);
  }, variant: desktopWidths);
}
