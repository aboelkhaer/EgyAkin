import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/features/v4_medications/domain/medication_models.dart';
import 'package:egy_akin/features/v4_medications/domain/treatment_template.dart';
import 'package:flutter_test/flutter_test.dart';

dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

/// The server's own examples (EGYAKINAPP tests/Fixtures/api/v4/contract).
void main() {
  test('medicines: every setting, a stopped one is not active', () {
    final list = Medication.listFromResponse(_c('patient-medications.json'));
    expect(list.map((m) => m.id), ['301', '302', '303', '304']);
    expect(list.first.indicationCode, 'I10');
    expect(list[1].drugId, '812');
    expect(list[1].episodeId, '7');
    expect(list.last.isActive, isFalse);
    expect(list.last.stopReason, 'course_completed');
    expect(
      Medication.fromResponse(_c('patient-medication-saved.json')),
      isNotNull,
    );
  });

  test('the trace of a removed one, a copy and the already listed answer', () {
    final list = MedicationList.fromResponse(_c('patient-medications.json'));
    expect(list.items, hasLength(4));
    expect(list.canRemove, isTrue);
    expect(list.removed, isNotEmpty);
    expect(list.removed.first.by, isNotNull);
    expect(list.removed.first.at, isNotNull);
    expect(list.removed.first.setting, isNotNull);

    final copied = CopiedMedicines.fromResponse(
      _c('patient-medications-copied.json'),
    );
    expect(copied.added.single.setting, MedicationSetting.discharge);
    expect(copied.skipped, isNotEmpty);

    final listed = _c('patient-medication-already-listed.json') as Map;
    expect(listed['code'], medicineAlreadyListed);
  });

  test('options and templates', () {
    final o = MedicationOptions.fromResponse(_c('medication-options.json'));
    for (final list in [
      o.routes,
      o.frequencies,
      o.forms,
      o.doseUnits,
      o.adherence,
      o.stopReasons,
    ]) {
      expect(list, isNotEmpty);
    }
    expect(
      TreatmentTemplate.listFromResponse(_c('treatment-templates.json')),
      isNotEmpty,
    );
    expect(
      Medication.listFromResponse(_c('treatment-template-applied.json')),
      isNotEmpty,
    );
  });
}
