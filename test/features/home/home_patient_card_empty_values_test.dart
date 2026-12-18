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
  }, variant: desktopWidths);
}
