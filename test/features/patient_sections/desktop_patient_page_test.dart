import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/patient_sections/presentation/widgets/desktop/desktop_patient_page.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeSectionsCubit extends Fake implements PatientSectionsCubit {
  final calls = <String>[];

  @override
  Future<void> downloadPatientReport(String patientId) async =>
      calls.add('report $patientId');
}

const _response = GetPatientSectionsModelResponse(
  submitStatus: false,
  patientName: 'Mona Adel',
  doctorId: '7',
  isMarked: false,
  bmi: 26.1,
  bmiCategory: 'Overweight',
  gfr: GFRModel(
    ckd: EquationModel(
      currentGFR: EquationDataModel(value: '18'),
      basalCreatinine: EquationDataModel(value: '25'),
    ),
    sobh: EquationModel(currentGFR: EquationDataModel(value: '21')),
    mdrd: EquationModel(currentGFR: EquationDataModel(value: '19')),
  ),
  data: [
    SectionModel(
      sectionId: 1,
      sectionName: 'Patient History',
      sectionStatus: true,
    ),
    SectionModel(sectionId: 2, sectionName: 'Complaint', sectionStatus: false),
    SectionModel(sectionId: 3, sectionName: 'Outcome', sectionStatus: false),
  ],
);

Future<List<String>> _pump(
  WidgetTester tester, {
  double width = 1440,
  GetPatientSectionsModelResponse response = _response,
  FooterButtons Function(PatientSectionsCubit cubit)? footer,
}) async {
  tester.view.physicalSize = Size(width, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final calls = <String>[];
  final cubit = _FakeSectionsCubit();
  await tester.pumpWidget(
    BlocProvider<LocalizationBloc>(
      create: (_) => LocalizationBloc(),
      child: MaterialApp(
        home: Scaffold(
          body: DesktopPatientPage(
            response: response,
            patientId: '101',
            patientName: 'Mona Adel',
            savedLabel: '6h ago',
            canConsult: true,
            footer: footer?.call(cubit),
            isDownloadingReport: false,
            onBack: () => calls.add('back'),
            onAskDoctor: () => calls.add('askDoctor'),
            onAskAi: () => calls.add('askAi'),
            onCaseChat: () => calls.add('caseChat'),
            onBookmark: () => calls.add('bookmark'),
            sectionEditor: (section, subtitle) =>
                Text('editor ${section.sectionId} | $subtitle'),
            discussion: const Text('discussion'),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return calls;
}

void main() {
  testWidgets('opens the first pending section and switches on tap', (
    tester,
  ) async {
    await _pump(tester);
    expect(find.text('editor 2 | Section 2 of 3 · Pending'), findsOneWidget);

    await tester.tap(find.text('Patient History'));
    await tester.pump();
    expect(find.text('editor 1 | Section 1 of 3 · Completed'), findsOneWidget);
    expect(find.text('1 of 3 done'), findsOneWidget);
    expect(find.text('Draft · 1 of 3'), findsOneWidget);
  });

  testWidgets('header actions call the screen handlers', (tester) async {
    final calls = await _pump(tester);
    await tester.tap(find.text('Ask a doctor'));
    await tester.tap(find.text('Ask AI'));
    await tester.tap(find.text('Case chat'));
    await tester.tap(find.byTooltip('Mark patient'));
    await tester.tap(find.text('Patients'));
    expect(calls, ['askDoctor', 'askAi', 'caseChat', 'bookmark', 'back']);
    // No footer rules: no final submit and no delete menu.
    expect(find.text('Final Submit'), findsNothing);
    expect(find.byTooltip('More actions'), findsNothing);
  });

  testWidgets('submitted patient owner gets the report button', (tester) async {
    late _FakeSectionsCubit fake;
    await _pump(
      tester,
      response: _response.copyWith(submitStatus: true),
      footer: (cubit) {
        fake = cubit as _FakeSectionsCubit;
        return FooterButtons(
          doctorId: '7',
          currentDoctorId: '7',
          patientName: 'Mona Adel',
          cubit: cubit,
          patientId: '101',
          finalSubmit: true,
          currentDoctorRole: '',
          currentDoctorPoints: 0,
        );
      },
    );
    expect(find.text('Submitted'), findsOneWidget);
    // Report needs the PDF permission, which the test user lacks.
    final report = tester.widget<AppButton>(
      find.widgetWithText(AppButton, 'Request report'),
    );
    expect(report.onPressed, isNull);
    // Submitted with under 200 points: delete is hidden, as on the phone.
    expect(find.byTooltip('More actions'), findsNothing);
    expect(fake.calls, isEmpty);
  });

  testWidgets('draft owner can open delete from the more menu', (tester) async {
    await _pump(
      tester,
      footer: (cubit) => FooterButtons(
        doctorId: '7',
        currentDoctorId: '7',
        patientName: 'Mona Adel',
        cubit: cubit,
        patientId: '101',
        finalSubmit: false,
        currentDoctorRole: '',
        currentDoctorPoints: 0,
      ),
    );
    final submit = tester.widget<AppButton>(
      find.widgetWithText(AppButton, 'Final Submit'),
    );
    expect(submit.onPressed, isNotNull);
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsOneWidget);
  });

  testWidgets('kidney function shows eGFR and BMI', (tester) async {
    await _pump(tester);
    expect(find.text('Kidney function'), findsOneWidget);
    expect(find.text('18'), findsOneWidget);
    expect(find.text('25'), findsOneWidget);
    expect(find.text('26.1'), findsOneWidget);
    expect(find.text('Overweight'), findsOneWidget);
  });

  testWidgets('narrow content stacks side cards under the sections', (
    tester,
  ) async {
    await _pump(tester, width: 1000);
    final sections = tester.getTopLeft(find.text('Patient History'));
    final kidney = tester.getTopLeft(find.text('Kidney function'));
    expect(kidney.dy, greaterThan(sections.dy));
    expect((kidney.dx - sections.dx).abs(), lessThan(60));
    expect(tester.takeException(), isNull);
  });
}
