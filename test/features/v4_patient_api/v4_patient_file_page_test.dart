import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_completeness/domain/completeness.dart';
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
  int loads = 0;

  @override
  Future<PatientOverview> overview(String patientId) async {
    loads++;
    return PatientOverview.fromResponse(_c('patient-overview-owner.json'));
  }

  @override
  Future<List<JourneyItem>> journey(String patientId) async =>
      JourneyItem.listFromResponse(_c('patient-journey.json'));

  @override
  Future<PatientSummary> summary(String patientId) async =>
      PatientSummary.fromResponse(_c('patient-summary.json'));

  @override
  Future<List<PatientFileItem>> files(String patientId) async =>
      PatientFileItem.listFromResponse(_c('patient-files.json'));
}

class _Api implements PatientApiV4 {
  final submitted = <String>[];

  @override
  Future<CompletenessReport> review(
    String patientId, {
    String? episodeId,
  }) async => CompletenessReport.fromResponse(_c('patient-completeness.json'));

  @override
  Future<PatientEpisode?> submitEpisode(
    String patientId,
    String episodeId,
  ) async {
    submitted.add(episodeId);
    return null;
  }

  @override
  Future<CompletenessReport> completeness(
    String patientId, {
    String? episodeId,
  }) async => CompletenessReport.fromResponse(_c('patient-completeness.json'));

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  testWidgets('an episode opens the Data tab; review submits the episode', (
    tester,
  ) async {
    final repo = _Repo();
    final api = _Api();
    var sectionsOpened = 0;
    await pumpDesktop(
      tester,
      V4PatientFilePage(
        patientId: '45',
        repository: repo,
        api: api,
        openSections: () => sectionsOpened++,
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('registry-7')));
    await tester.tap(find.byKey(const ValueKey('registry-7')));
    await tester.pumpAndSettle();
    expect(sectionsOpened, 0);
    // This fake has no /form: the Data tab shows its retry state.
    expect(find.byKey(const ValueKey('data-retry')), findsOneWidget);
    await tester.tap(find.text('Overview').first);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('patient-file-review')));
    await tester.pumpAndSettle();
    expect(find.text('Basal creatinine, if available'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('review-submit-anyway')),
    );
    await tester.tap(find.byKey(const ValueKey('review-submit-anyway')));
    await tester.pumpAndSettle();
    expect(api.submitted, ['7']);
    expect(find.text('Final submit done.'), findsOneWidget);

    await tester.tap(find.text('Done').last);
    await tester.pumpAndSettle();
    expect(repo.loads, 2);
  }, variant: desktopWidths);

  testWidgets('Reports & files in the Data tab; review shows Calculated for '
      'you', (tester) async {
    final opened = <String>[];
    await pumpDesktop(
      tester,
      V4PatientFilePage(
        patientId: '45',
        repository: _Repo(),
        api: _Api(),
        openSections: () {},
        openFileUrl: (f) => opened.add(f.id),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('overview-kidney-function')), findsOneWidget);
    expect(find.byKey(const ValueKey('overview-trends')), findsOneWidget);
    expect(find.byKey(const ValueKey('overview-discussion')), findsOneWidget);
    // Offer is off: not just created, and no AI entry.
    expect(find.byKey(const ValueKey('add-data-banner')), findsNothing);

    await tester.tap(find.text('Data').first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('file-report-12')));
    await tester.tap(find.byKey(const ValueKey('file-report-12')));
    expect(opened, ['report-12']);
    await tester.tap(find.text('Overview').first);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('patient-file-review')));
    await tester.pumpAndSettle();
    final card = find.byKey(const ValueKey('review-calculated'));
    await tester.ensureVisible(card);
    expect(
      find.descendant(of: card, matching: find.text('eGFR CKD-EPI, current')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: card,
        matching: find.textContaining('27.4', findRichText: true),
      ),
      findsOneWidget,
    );
    // Not computable values stay off the review card.
    expect(
      find.descendant(of: card, matching: find.text('AKI stage')),
      findsNothing,
    );
  }, variant: desktopWidths);
}
