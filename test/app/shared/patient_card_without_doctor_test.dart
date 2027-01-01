import 'package:egy_akin/app/shared/patient_card.dart';
import 'package:egy_akin/exports.dart' hide PatientCard;
import 'package:flutter_test/flutter_test.dart';

import '../../features/desktop_harness.dart';

Widget _card({String firstName = '', String? image}) => Scaffold(
  body: PatientCard(
    patientName: 'Case',
    drFirstName: firstName,
    drLastName: '',
    isAllDataOpen: false,
    onAddCommentTap: () {},
    isOutcomeStatus: false,
    hospital: 'Kasr Alainy',
    onOutcomeTap: () {},
    submitStatus: false,
    updatedAt: '',
    onTap: () {},
    doctorImage: image,
    doctorId: '',
    currentDoctorModel: const DoctorModel(id: 1),
    isSyndicateCardRequired: '',
    accountVerification: false,
    currentDoctorRole: '',
    currentDoctorPoints: 0,
    homeDataModel: const HomeModelResponse(),
    width: 300,
  ),
);

void main() {
  testWidgets('a case whose doctor has no name and no picture is drawn', (
    tester,
  ) async {
    await pumpDesktop(tester, _card());
    expect(tester.takeException(), isNull);
    expect(find.byType(CircleAvatar), findsOneWidget);
    // Nobody to open.
    await tester.tap(find.byType(CircleAvatar));
    await tester.pump();
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('a name without a picture still shows its first letter', (
    tester,
  ) async {
    await pumpDesktop(tester, _card(firstName: 'mona'));
    expect(find.text('M'), findsOneWidget);
  }, variant: desktopWidths);
}
