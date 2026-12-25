import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/patients/home_patient_widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

void main() {
  testWidgets('empty eGFR and BMI show "—", never 0', (tester) async {
    await pumpDesktop(
      tester,
      const Scaffold(
        body: SingleChildScrollView(
          child: HomePatientCard(
            isDark: false,
            patient: PatientHomeDataModel(
              id: 7,
              name: 'Case',
              sections: SectionHomeDataModel(submitStatus: false),
            ),
          ),
        ),
      ),
    );
    expect(find.textContaining('—'), findsAtLeastNWidgets(2));
    // Nor a lone "0" for a change nobody can know.
    expect(find.text('0'), findsNothing);
    expect(find.byKey(const ValueKey('egfr-change')), findsNothing);
  }, variant: desktopWidths);

  testWidgets('the change says what the eGFR was', (tester) async {
    await pumpDesktop(
      tester,
      const Scaffold(
        body: SingleChildScrollView(
          child: HomePatientCard(
            isDark: false,
            patient: PatientHomeDataModel(
              id: 7,
              name: 'Case',
              egfr: 13,
              egfrDelta: -49,
              egfrPrevious: 62,
              bmi: 24,
              sections: SectionHomeDataModel(submitStatus: false),
            ),
          ),
        ),
      ),
    );
    expect(find.text('was 62'), findsOneWidget);
    expect(find.text('eGFR'), findsOneWidget);
    // Only the eGFR takes the colour of the fall, not the BMI beside it.
    Color? ink(String text) =>
        tester.widget<Text>(find.text(text)).style?.color;
    expect(ink('24'), isNot(ink('was 62')));
  }, variant: desktopWidths);

  testWidgets('in My patients a shared case says who shared it', (
    tester,
  ) async {
    Future<void> pump(String? me) => pumpDesktop(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: HomePatientCard(
            isDark: false,
            myDoctorId: me,
            patient: const PatientHomeDataModel(
              id: 7,
              name: 'Case',
              doctor: DoctorModel(id: 9, firstName: 'Mona', lastName: 'Samir'),
            ),
          ),
        ),
      ),
    );
    await pump('5');
    expect(find.text('Shared by Mona Samir'), findsOneWidget);
    // The doctor's own case says nothing about its doctor.
    await pump('9');
    expect(find.textContaining('Mona Samir'), findsNothing);
    await pump(null);
    expect(find.text('Mona Samir'), findsOneWidget);
  }, variant: desktopWidths);
}
