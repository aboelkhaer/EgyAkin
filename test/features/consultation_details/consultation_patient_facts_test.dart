import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/consultation_details/presentation/widgets/consultation_patient_facts.dart';
import 'package:egy_akin/features/consultation_details/presentation/widgets/desktop/desktop_consultation_details_pane.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

DesktopConsultationDetailsPane _pane(PatientHomeDataModel? patient) =>
    DesktopConsultationDetailsPane(
      details: GetConsultationDetailsModelResponse(
        id: '1',
        consultMessage: 'Is it time to start dialysis?',
        isOpen: true,
        patientModel: patient,
        consultationDoctors: const [],
      ),
      patientName: 'Hoda',
      currentDoctorId: '7',
      canManageLock: false,
      showAddDoctors: false,
      isLocking: false,
      isSending: false,
      replyController: TextEditingController(),
      onReplyChanged: (_) {},
      onSend: () {},
      onToggleLock: () {},
      onAddDoctors: () {},
      onClose: () {},
      onOpenPatient: null,
      onOutcome: null,
      onAddComment: null,
      onDoctorTap: (_) {},
      asPage: true,
    );

void main() {
  testWidgets('the asked doctor sees the numbers beside the question', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      Scaffold(
        body: _pane(
          PatientHomeDataModel.fromJson(const {
            'id': 9,
            'age': 61,
            'gender': 'female',
            'registries': ['CKD · G4'],
            'creatinine': 3.6,
            'egfr': 13.4,
            'egfr_previous': 32,
            'egfr_delta': -18.6,
            'egfr_date': '2026-12-23',
          }),
        ),
      ),
    );
    expect(find.text('61'), findsOneWidget);
    expect(find.text('Female'), findsOneWidget);
    expect(find.text('CKD · G4'), findsOneWidget);
    expect(find.text('3.6 mg/dL'), findsOneWidget);
    expect(
      find.text('13 mL/min/1.73 m² · was 32 · 23 Dec 2026'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('nothing to say shows nothing', (tester) async {
    await pumpDesktop(
      tester,
      Scaffold(body: _pane(const PatientHomeDataModel(id: 9))),
    );
    expect(find.byType(ConsultationPatientFacts), findsOneWidget);
    expect(
      find.byKey(const ValueKey('consultation-patient-facts')),
      findsNothing,
    );
  }, variant: desktopWidths);
}
