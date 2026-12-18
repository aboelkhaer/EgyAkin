import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_v4.dart';
import 'package:egy_akin/features/v4_patient_file/data/patient_file_repository.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_overview.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_summary.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/v4_patient_file_page.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

class _Repo implements PatientFileRepository {
  @override
  Future<PatientOverview> overview(String patientId) async =>
      PatientOverview.fromResponse(_c('patient-overview-owner.json'));

  @override
  Future<List<JourneyItem>> journey(String patientId) async =>
      JourneyItem.listFromResponse(_c('patient-journey.json'));

  @override
  Future<PatientSummary> summary(String patientId) async =>
      throw Exception('no summary yet');

  @override
  Future<List<PatientFileItem>> files(String patientId) async => const [];
}

class _Api implements PatientApiV4 {
  final formsAsked = <String?>[];

  @override
  Future<PatientForm> form(String patientId, {String? episodeId}) async {
    formsAsked.add(episodeId);
    return PatientForm.fromResponse(_c('patient-form.json'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  testWidgets('the file has a Data tab with each registry episode\'s form', (
    tester,
  ) async {
    final api = _Api();
    await pumpDesktop(
      tester,
      V4PatientFilePage(
        patientId: '45',
        repository: _Repo(),
        api: api,
        openSections: () {},
      ),
    );
    await tester.pumpAndSettle();
    expect(api.formsAsked, isEmpty, reason: 'loaded when the tab opens');

    await tester.tap(find.text('Data'));
    await tester.pumpAndSettle();
    // CKD (open) and AKI (submitted); the pregnancy population is inside
    // its episode's form, not a card of its own.
    expect(api.formsAsked.toSet(), {'7', '9'});
    expect(find.byKey(const ValueKey('data-episode-7')), findsOneWidget);
    expect(find.byKey(const ValueKey('data-episode-10')), findsNothing);

    // Edits survive a tab change.
    await tester.tap(find.text('Overview'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Data'));
    await tester.pumpAndSettle();
    expect(api.formsAsked.length, 2);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);
}
