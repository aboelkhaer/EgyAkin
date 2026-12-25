import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/data/national_id_repository.dart';
import 'package:egy_akin/features/v4_form/domain/national_id.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/national_id_field.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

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
  testWidgets('national ID at 14 digits fills only empty questions', (
    tester,
  ) async {
    final repo = _IdRepo(
      const NationalIdResult(
        valid: true,
        age: 36,
        gender: 'Male',
        governorate: 'Cairo',
      ),
    );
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
    expect(
      find.text("This ID isn't right. Check the birth date digits."),
      findsOneWidget,
    );
  }, variant: desktopWidths);
}
