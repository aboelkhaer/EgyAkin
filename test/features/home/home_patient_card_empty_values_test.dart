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

  group('how complete the case is', () {
    Future<void> pump(
      WidgetTester tester, {
      int? percent,
      int? missing,
      String name = 'Case',
    }) => pumpDesktop(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: Center(
            child: SizedBox(
              width: 360,
              child: HomePatientCard(
                isDark: false,
                patient: PatientHomeDataModel(
                  id: 7,
                  name: name,
                  egfr: 13,
                  egfrDelta: -49,
                  egfrPrevious: 62,
                  bmi: 24.5,
                  completenessPercent: percent,
                  missingCount: missing,
                  sections: const SectionHomeDataModel(
                    submitStatus: true,
                    outcomeMissing: true,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    testWidgets('shows the percent and what is missing', (tester) async {
      await pump(tester, percent: 40, missing: 21);
      expect(find.text('Data'), findsOneWidget);
      expect(find.text('40%'), findsOneWidget);
      expect(find.text('21 missing'), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsNothing);
    }, variant: desktopWidths);

    testWidgets('a full case has a tick in place of the count', (tester) async {
      await pump(tester, percent: 100, missing: 0);
      expect(find.text('100%'), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      expect(find.textContaining('missing'), findsOneWidget); // the status
    }, variant: desktopWidths);

    testWidgets('the column is left out when the server does not say', (
      tester,
    ) async {
      await pump(tester);
      expect(find.byKey(const ValueKey('case-completeness')), findsNothing);
      expect(find.text('Data'), findsNothing);
    }, variant: desktopWidths);

    testWidgets('a long name takes a second line beside the status', (
      tester,
    ) async {
      const name = 'Abdelrahman Mohamed Ibrahim Elsayed';
      await pump(tester, name: 'Al');
      final one = tester.getSize(find.text('Al')).height;
      await pump(tester, name: name);
      expect(tester.getSize(find.text(name)).height, greaterThan(one * 1.5));
    }, variant: desktopWidths);
  });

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
    // The doctor's own case has the name alone, nobody shared it.
    await pump('9');
    expect(find.text('Mona Samir'), findsOneWidget);
    await pump(null);
    expect(find.text('Mona Samir'), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('Outcome and Add comment are buttons on the card', (
    tester,
  ) async {
    var outcomes = 0;
    var comments = 0;
    Future<void> pump({required bool submitted}) => pumpDesktop(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: HomePatientCard(
            isDark: false,
            patient: PatientHomeDataModel(
              id: 7,
              name: 'Case',
              sections: SectionHomeDataModel(submitStatus: submitted),
            ),
            onOutcomeTap: () => outcomes++,
            onAddCommentTap: () => comments++,
          ),
        ),
      ),
    );
    // Before the case is submitted, Outcome is there but does not open.
    await pump(submitted: false);
    await tester.tap(find.text('Outcome'), warnIfMissed: false);
    await tester.tap(find.text('Add comment'));
    expect((outcomes, comments), (0, 1));
    await pump(submitted: true);
    await tester.tap(find.text('Outcome'));
    expect((outcomes, comments), (1, 1));
  }, variant: desktopWidths);
}
