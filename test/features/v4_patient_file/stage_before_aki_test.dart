import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_overview.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/registry_names.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

void main() {
  const ckd = PatientEpisode(
    id: '1',
    name: 'CKD',
    classificationKey: 'ckd',
    stageLabel: 'G3a',
  );
  const aki = PatientEpisode(
    id: '2',
    name: 'AKI',
    classificationKey: 'aki',
    stageLabel: 'Stage 2',
  );
  const oldAki = PatientEpisode(
    id: '3',
    name: 'AKI',
    classificationKey: 'aki',
    status: EpisodeStatus.submitted,
  );

  test('only the CKD stage, and only while an AKI is open', () {
    expect(ckd.stageBeforeAki([ckd, aki]), 'G3a');
    expect(ckd.stageBeforeAki([ckd, oldAki]), isNull);
    expect(ckd.stageBeforeAki([ckd]), isNull);
    expect(aki.stageBeforeAki([ckd, aki]), isNull);
  });

  testWidgets('the stage says that it is from before the AKI', (tester) async {
    late BuildContext context;
    await pumpDesktop(
      tester,
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox.shrink();
        },
      ),
    );
    expect(
      registryWithStage(context, [ckd, aki], ckd),
      'CKD stage before this AKI: G3a',
    );
    expect(registryWithStage(context, [ckd, aki], aki), 'AKI · Stage 2');
    expect(registryWithStage(context, [ckd], ckd), 'CKD · G3a');
  }, variant: desktopWidths);
}
