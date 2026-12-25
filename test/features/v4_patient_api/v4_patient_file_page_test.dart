import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_completeness/domain/completeness.dart';
import 'package:egy_akin/features/v4_form/domain/patient_calculations.dart';
import 'package:egy_akin/features/v4_labs/data/lab_trends_api.dart';
import 'package:egy_akin/features/v4_labs/domain/lab_trends.dart';
import 'package:egy_akin/features/v4_medications/data/medications_api.dart';
import 'package:egy_akin/features/v4_medications/data/templates_api.dart';
import 'package:egy_akin/features/v4_ai_entry/data/ai_draft_api.dart';
import 'package:egy_akin/features/v4_ai_entry/data/ai_inputs.dart';
import 'package:egy_akin/features/v4_insights/data/insights_api.dart';
import 'package:egy_akin/features/v4_completeness/presentation/pages/review_screen.dart';
import 'package:egy_akin/features/v4_ai_entry/data/pending_ai_draft.dart';
import 'package:egy_akin/features/v4_ai_entry/presentation/ai_entry_flow.dart';
import 'package:egy_akin/features/v4_report/data/report_api.dart';
import 'package:egy_akin/features/v4_report/domain/patient_report.dart';
import 'package:egy_akin/features/v4_report/domain/report_document.dart';
import 'package:egy_akin/features/v4_medications/domain/medication_models.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart'
    show ConsentRecord;
import 'package:egy_akin/features/v4_patient_api/patient_api_v4.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_patient_file/data/patient_file_repository.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_overview.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_summary.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/patient_file_cubit.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/patient_file_screen.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/v4_patient_file_page.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

class _Repo implements PatientFileRepository {
  _Repo({
    this.medications = false,
    this.features = const {},
    this.age,
    this.canEdit = true,
  });

  final bool medications;
  final int? age;
  final bool canEdit;
  final Map<String, Object> features;
  int loads = 0;

  @override
  Future<PatientOverview> overview(String patientId) async {
    loads++;
    final body = _c('patient-overview-owner.json') as Map;
    {
      final data = body['data'] as Map;
      data['features'] = {
        ...?(data['features'] as Map?),
        'medications': medications,
      };
    }
    if (features.isNotEmpty) {
      final data = body['data'] as Map;
      data['features'] = {...?(data['features'] as Map?), ...features};
    }
    final data = body['data'] as Map;
    if (age != null) data['age'] = age;
    if (!canEdit) data['permissions'] = {'edit': false};
    return PatientOverview.fromResponse(body);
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

class _Report implements ReportApi {
  int reads = 0;

  @override
  Future<PatientReport> report(
    String patientId, {
    String? episodeId,
    ReportScope? scope,
    ReportLang? lang,
    ReportAudience? audience,
    bool consultations = false,
  }) async {
    reads++;
    return PatientReport.fromResponse({
      'data': {'can_share': true, 'diagnosis': 'Lupus nephritis'},
    });
  }

  @override
  Future<(String?, DateTime?)> saveNote(
    String patientId,
    String note, {
    String? episodeId,
  }) async => (note, null);

  @override
  Future<ReportShare> share(
    String patientId, {
    ReportLinkChannel channel = ReportLinkChannel.link,
    String? episodeId,
    ReportScope? scope,
    ReportLang? lang,
    ReportAudience? audience,
    String? sentTo,
    bool hideName = false,
    bool consultations = false,
  }) => throw UnimplementedError();

  @override
  Future<DateTime?> email(
    String patientId,
    String to, {
    String? episodeId,
    ReportScope? scope,
    ReportLang? lang,
    ReportAudience? audience,
    String? sentTo,
    bool hideName = false,
    bool consultations = false,
  }) => throw UnimplementedError();

  @override
  Future<Uint8List> pdf(
    String patientId, {
    String? episodeId,
    ReportScope? scope,
    ReportLang? lang,
    ReportAudience? audience,
    bool consultations = false,
  }) => throw UnimplementedError();
}

class _Trends implements LabTrendsApi {
  @override
  Future<List<LabIndexItem>> labs(String patientId) async =>
      LabIndexItem.listFromResponse({
        'data': [
          {'code': 'creatinine', 'label': 'Creatinine', 'count': 2},
        ],
      });

  @override
  Future<LabSeries> series(
    String patientId,
    String code,
    LabRange range,
  ) async => LabSeries.fromResponse({
    'data': {
      'code': code,
      'label': 'Creatinine',
      'points': [
        {'value': 1.1, 'date': '2026-11-01'},
        {'value': 1.3, 'date': '2026-12-01'},
      ],
    },
  }, code: code);

  @override
  Future<List<OutOfRangeLab>> outOfRange(String patientId) async => const [];

  @override
  Future<List<PatientCalculation>> calculations(String patientId) async =>
      const [];
}

class _Meds implements MedicationsApi {
  @override
  Future<MedicationList> medications(String patientId) async => MedicationList([
    Medication.fromJson({
      'id': 1,
      'setting': 'current',
      'name_text': 'Amlodipine',
      'ongoing': true,
    })!,
  ]);

  @override
  Future<MedicationOptions> options() async => MedicationOptions.empty;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _Templates implements TemplatesApi {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _Ai implements AiDraftApi {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _Insights implements InsightsApi {
  final dismissed = <String>[];

  @override
  Future<InsightList> insights(
    String patientId, {
    String? episodeId,
    String? sectionId,
  }) async => const InsightList();

  @override
  Future<void> dismiss(
    String patientId,
    String rule,
    InsightDismissReason reason, {
    String? note,
    String? episodeId,
  }) async => dismissed.add('$rule|${reason.value}|$episodeId');

  @override
  Future<void> restore(
    String patientId,
    String rule, {
    String? episodeId,
  }) async => dismissed.clear();
}

/// Review with one insight, open until [insights] took its dismissal.
class _InsightApi extends _Api {
  _InsightApi(this.insights);

  final _Insights insights;

  @override
  Future<CompletenessReport> review(
    String patientId, {
    String? episodeId,
  }) async {
    const acr = ReviewWarning(
      message: 'No urine ACR in the last 12 months.',
      ruleKey: 'ckd_urine_acr',
      severity: 'info',
    );
    final hidden = insights.dismissed.isNotEmpty;
    return CompletenessReport(
      percent: 60,
      insights: [if (!hidden) acr],
      dismissed: [
        if (hidden)
          acr.dismissedWith(const AlertDismissal(reason: 'not_relevant')),
      ],
    );
  }
}

class _Api implements PatientApiV4 {
  final submitted = <String>[];

  final consents = <Map<String, dynamic>>[];
  bool failConsent = false;

  @override
  Future<ConsentRecord?> uploadConsent(
    String patientId, {
    required Map<String, dynamic> fields,
    required String filePath,
  }) async {
    if (failConsent) {
      throw const PatientApiException(PatientApiFailure.offline);
    }
    consents.add({...fields, 'to': patientId, 'path': filePath});
    return null;
  }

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

/// The form with a Medical Reports section that holds one file.
class _ReportsApi extends _Api {
  final added = <String>[];

  @override
  Future<PatientForm> form(String patientId, {String? episodeId}) async {
    final body = _c('patient-form.json') as Map;
    final sections = (body['data'] as Map)['sections'] as List;
    sections.insert(0, {
      'id': 9,
      'name': 'Medical Reports',
      'scope': 'episode',
      'questions': [
        {
          'id': 146,
          'question': 'Ultrasound',
          'type': 'files',
          'scope': 'episode',
          'answer': {
            'value': ['medical_reports/9f2c4e1ab07d3358_Ultrasound report.pdf'],
          },
        },
      ],
    });
    return PatientForm.fromResponse(body);
  }

  @override
  Future<PatientFileItem?> addFile(
    String patientId,
    File file, {
    required String questionId,
    String? episodeId,
    void Function(int sent, int total)? onProgress,
  }) async {
    added.add('$patientId/$episodeId/$questionId ${file.path}');
    return PatientFileItem.fromJson(
      (_c('patient-file-added.json') as Map)['data'],
    );
  }
}

class _ReportPicker implements AiFilePicker {
  @override
  Future<List<File>> photos({bool camera = false}) => files();

  @override
  Future<List<File>> files() async => [File('CBC 12 Dec.pdf')];
}

/// The form's Labs section stands in for the AKI follow-up.
class _FollowUpApi extends _Api {
  @override
  Future<PatientForm> form(String patientId, {String? episodeId}) async {
    final body = _c('patient-form.json') as Map;
    final sections = ((body['data'] as Map)['sections'] as List).cast<Map>();
    sections[1]['name'] = 'AKI follow-up';
    return PatientForm.fromResponse(body);
  }
}

void main() {
  testWidgets('the follow-up of the journey opens its own section', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      V4PatientFilePage(
        patientId: '45',
        repository: _Repo(),
        api: _FollowUpApi(),
        openSections: () {},
      ),
    );
    await tester.pumpAndSettle();

    final followUp = find.byKey(const ValueKey('journey-4'));
    await tester.ensureVisible(followUp);
    await tester.pumpAndSettle();
    await tester.tap(followUp);
    await tester.pumpAndSettle();
    // The section's page, not the list of what is missing.
    expect(find.text('AKI follow-up'), findsOneWidget);
    expect(find.byKey(const ValueKey('section-save')), findsOneWidget);
  }, variant: desktopWidths);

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
    expect(api.submitted, isEmpty);
    await tester.tap(find.byKey(const ValueKey('submit-confirm')));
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
    expect(
      find.byKey(const ValueKey('overview-kidney-function')),
      findsOneWidget,
    );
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

  testWidgets('the overview card shows the alert and dismisses it on the '
      'server', (tester) async {
    final insights = _Insights();
    await pumpDesktop(
      tester,
      V4PatientFilePage(
        patientId: '45',
        repository: _Repo(features: const {'insights': true}),
        api: _InsightApi(insights),
        insightsApi: insights,
        openSections: () {},
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('No urine ACR in the last 12 months.'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('insight-dismiss-ckd_urine_acr')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('insight-reason-not_relevant')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('insight-dismiss-send')));
    await tester.pumpAndSettle();
    expect(insights.dismissed, ['ckd_urine_acr|not_relevant|7']);
    expect(find.text('No urine ACR in the last 12 months.'), findsNothing);

    // A dismissed one is a line away, and Undo brings it back.
    final hidden = find.byKey(const ValueKey('dismissed-alerts-toggle'));
    await tester.ensureVisible(hidden);
    await tester.tap(hidden);
    await tester.pumpAndSettle();
    final undo = find.byKey(const ValueKey('dismissed-undo-ckd_urine_acr'));
    await tester.ensureVisible(undo);
    await tester.tap(undo);
    await tester.pumpAndSettle();
    expect(insights.dismissed, isEmpty);
    expect(find.byKey(const ValueKey('dismissed-alerts')), findsNothing);
    expect(find.text('No urine ACR in the last 12 months.'), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('Medications tab only with features.medications', (tester) async {
    Future<void> pump(bool on) async {
      await pumpDesktop(
        tester,
        V4PatientFilePage(
          key: ValueKey(on),
          patientId: '45',
          repository: _Repo(medications: on),
          api: _Api(),
          medicationsApi: _Meds(),
          openSections: () {},
        ),
      );
      await tester.pumpAndSettle();
    }

    await pump(false);
    expect(find.text('Medications'), findsNothing);

    await pump(true);
    await tester.tap(find.text('Medications').first);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('meds-setting-current')), findsOneWidget);
    expect(find.byKey(const ValueKey('med-row-1')), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('adds the signed consent photo, and can try again', (
    tester,
  ) async {
    final api = _Api()..failConsent = true;
    final repo = _Repo(age: 12);
    await pumpDesktop(
      tester,
      V4PatientFilePage(
        patientId: '45',
        repository: repo,
        api: api,
        openSections: () {},
        pickConsent: () async => '/tmp/consent.jpg',
      ),
    );
    await tester.pumpAndSettle();
    Finder key(String k) => find.byKey(ValueKey(k));
    Future<void> tap(String k) async {
      await tester.ensureVisible(key(k));
      await tester.pump();
      await tester.tap(key(k));
      await tester.pumpAndSettle();
    }

    await tap('overview-add-consent');
    await tap('consent-photo-pick');
    bool canSave() =>
        tester.widget<NLPrimaryButton>(key('consent-photo-save')).onPressed !=
        null;
    expect(canSave(), isFalse, reason: 'under 18: the guardian is needed');
    Future<void> type(String k, String text) => tester.enterText(
      find.descendant(of: key(k), matching: find.byType(EditableText)),
      text,
    );
    await type('guardian-name', 'Hassan Ibrahim');
    await type('guardian-relation', 'father');
    await tester.pumpAndSettle();
    await tap('consent-photo-save');
    expect(key('consent-photo-error'), findsOneWidget);

    api.failConsent = false;
    final loads = repo.loads;
    await tap('consent-photo-save');
    expect(key('consent-photo-sheet'), findsNothing);
    expect(api.consents.single, {
      'kind': 'registry',
      'method': 'written',
      'given_by': 'guardian',
      'guardian_name': 'Hassan Ibrahim',
      'guardian_relation': 'father',
      'to': '45',
      'path': '/tmp/consent.jpg',
    });
    expect(repo.loads, greaterThan(loads));
  }, variant: desktopWidths);

  testWidgets('no consent photo action without edit permission', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      V4PatientFilePage(
        patientId: '45',
        repository: _Repo(canEdit: false),
        api: _Api(),
        openSections: () {},
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('overview-care-team')), findsOneWidget);
    expect(find.byKey(const ValueKey('overview-add-consent')), findsNothing);
  }, variant: desktopWidths);

  testWidgets('the report is read again after the file changed', (
    tester,
  ) async {
    final report = _Report();
    await pumpDesktop(
      tester,
      V4PatientFilePage(
        patientId: '45',
        repository: _Repo(features: {'medical_report': true, 'report': true}),
        api: _Api(),
        reportApi: report,
        openSections: () {},
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tab(String name) async {
      await tester.tap(find.text(name).first);
      await tester.pumpAndSettle();
    }

    await tab('Report');
    expect(report.reads, 1);
    await tab('Overview');
    await tab('Report');
    expect(report.reads, 1, reason: 'nothing changed');

    await tab('Overview');
    final file = BlocProvider.of<PatientFileCubit>(
      tester.element(find.byType(PatientFileScreen)),
    );
    await file.refresh();
    await tester.pumpAndSettle();
    expect(report.reads, 1, reason: 'not on screen');
    await tab('Report');
    expect(report.reads, 2);
    // On screen: at once.
    await file.refresh();
    await tester.pumpAndSettle();
    expect(report.reads, 3);
  }, variant: desktopWidths);

  testWidgets('Labs & trends is there with and without a chart yet', (
    tester,
  ) async {
    Future<void> pump(bool on) async {
      await pumpDesktop(
        tester,
        V4PatientFilePage(
          key: ValueKey(on),
          patientId: '45',
          repository: _Repo(features: {'lab_trends': on}),
          api: _Api(),
          labTrendsApi: _Trends(),
          openSections: () {},
        ),
      );
      await tester.pumpAndSettle();
    }

    // Without readings it is where the first one is added.
    await pump(false);
    expect(find.text('Labs & trends'), findsWidgets);

    await pump(true);
    await tester.tap(find.text('Labs & trends').first);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('lab-chart-creatinine')), findsOneWidget);
    expect(find.byKey(const ValueKey('lab-table-view')), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('Kidney function "Calculators" opens the calculators', (
    tester,
  ) async {
    var opened = 0;
    await pumpDesktop(
      tester,
      V4PatientFilePage(
        patientId: '45',
        repository: _Repo(),
        api: _Api(),
        openSections: () {},
        openCalculators: (_) => opened++,
      ),
    );
    await tester.pumpAndSettle();
    final link = find.descendant(
      of: find.byKey(const ValueKey('overview-kidney-function')),
      matching: find.text('Calculators'),
    );
    await tester.ensureVisible(link);
    await tester.pumpAndSettle();
    await tester.tap(link);
    expect(opened, 1);
  }, variant: desktopWidths);

  testWidgets('Report tab only with features.report', (tester) async {
    Future<void> pump(bool on) async {
      await pumpDesktop(
        tester,
        V4PatientFilePage(
          key: ValueKey(on),
          patientId: '45',
          repository: _Repo(features: {'report': on}),
          api: _Api(),
          reportApi: _Report(),
          openSections: () {},
        ),
      );
      await tester.pumpAndSettle();
    }

    await pump(false);
    expect(find.byKey(const ValueKey('report-preview')), findsNothing);
    expect(find.text('Report'), findsNothing);

    await pump(true);
    await tester.tap(find.text('Report').first);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('report-preview')), findsOneWidget);
    expect(find.text('Lupus nephritis'), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('Discharge templates only with features.treatment_templates', (
    tester,
  ) async {
    Future<void> pump(bool on) async {
      await pumpDesktop(
        tester,
        V4PatientFilePage(
          key: ValueKey(on),
          patientId: '45',
          repository: _Repo(
            medications: true,
            features: {'treatment_templates': on},
          ),
          api: _Api(),
          medicationsApi: _Meds(),
          templatesApi: _Templates(),
          openSections: () {},
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Medications').first);
      await tester.pumpAndSettle();
    }

    final menu = find.byKey(const ValueKey('meds-templates-discharge'));
    await pump(false);
    expect(
      find.byKey(const ValueKey('meds-setting-discharge')),
      findsOneWidget,
    );
    expect(menu, findsNothing);
    await pump(true);
    expect(menu, findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('Medical Reports takes a file with AI off', (tester) async {
    final api = _ReportsApi();
    final opened = <String>[];
    await pumpDesktop(
      tester,
      V4PatientFilePage(
        patientId: '45',
        repository: _Repo(),
        api: api,
        reportFilePicker: _ReportPicker(),
        openFileUrl: (f) => opened.add(f.name),
        openSections: () {},
        initialTab: 'data',
      ),
    );
    await tester.pumpAndSettle();
    final section = find.text('Medical Reports').first;
    await tester.ensureVisible(section);
    await tester.tap(section);
    await tester.pumpAndSettle();

    final add = find.byKey(const ValueKey('report-files-add-146'));
    await tester.ensureVisible(add);
    // No AI anywhere on it.
    expect(find.byKey(const ValueKey('section-ai-9')), findsNothing);
    await tester.tap(add);
    await tester.pumpAndSettle();
    expect(api.added.single, startsWith('45/'));
    expect(api.added.single, endsWith('/146 CBC 12 Dec.pdf'));
    final field = find.byKey(const ValueKey('report-files-146'));
    expect(
      find.descendant(of: field, matching: find.text('CBC 12 Dec.pdf')),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(of: field, matching: find.text('Ultrasound report.pdf')),
    );
    expect(opened, ['Ultrasound report.pdf']);
  }, variant: desktopWidths);

  testWidgets('a section has its own Add with AI, a files one does not', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      V4PatientFilePage(
        patientId: '45',
        repository: _Repo(features: {'ai_entry': true}),
        api: _ReportsApi(),
        aiEntry: (o) => AiEntry(
          api: _Ai(),
          patientId: '45',
          store: MemoryPendingAiDraftStore(),
        ),
        openSections: () {},
        initialTab: 'data',
      ),
    );
    await tester.pumpAndSettle();
    Future<void> open(String name) async {
      final section = find.text(name).first;
      await tester.ensureVisible(section);
      await tester.tap(section);
      await tester.pumpAndSettle();
    }

    await open('Laboratory results');
    final ai = find.byKey(const ValueKey('section-ai-6'));
    expect(ai, findsOneWidget);
    await tester.tap(
      find.descendant(of: ai, matching: find.text('Add with AI')),
    );
    await tester.pumpAndSettle();
    expect(find.text('AI fills this section only.'), findsOneWidget);
    Navigator.of(tester.element(find.text('AI fills this section only.'))).pop();
    await tester.pumpAndSettle();
    if (find.byKey(const ValueKey('section-ai-9')).evaluate().isEmpty &&
        find.text('Medical Reports').evaluate().isEmpty) {
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
    await open('Medical Reports');
    expect(find.byKey(const ValueKey('report-files-146')), findsOneWidget);
    expect(find.byKey(const ValueKey('section-ai-9')), findsNothing);
  }, variant: desktopWidths);

  testWidgets('Add data only with features.ai_entry', (tester) async {
    final store = MemoryPendingAiDraftStore();
    Future<void> pump(bool on) async {
      await pumpDesktop(
        tester,
        V4PatientFilePage(
          key: ValueKey(on),
          patientId: '45',
          repository: _Repo(features: {'ai_entry': on}),
          api: _Api(),
          aiEntry: (o) => AiEntry(api: _Ai(), patientId: '45', store: store),
          openSections: () {},
        ),
      );
      await tester.pumpAndSettle();
    }

    await pump(false);
    expect(find.byKey(const ValueKey('patient-file-add-data')), findsNothing);

    store.ids['45'] = 'd9';
    await pump(true);
    expect(find.byKey(const ValueKey('patient-file-add-data')), findsOneWidget);
    expect(find.byKey(const ValueKey('ai-pending-banner')), findsOneWidget);
    // One place to add from.
    expect(find.text('Add with AI'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('patient-file-add-data')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('add-data-sheet')), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('Review insights dismiss only with features.insights', (
    tester,
  ) async {
    final insights = _Insights();
    Future<void> pump(bool on) async {
      await pumpDesktop(
        tester,
        V4PatientFilePage(
          key: ValueKey(on),
          patientId: '45',
          repository: _Repo(features: {'insights': on}),
          api: _InsightApi(insights),
          insightsApi: insights,
          openSections: () {},
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('patient-file-review')));
      await tester.pumpAndSettle();
    }

    final dismiss = find.byKey(const ValueKey('insight-dismiss-ckd_urine_acr'));
    await pump(false);
    expect(find.text('No urine ACR in the last 12 months.'), findsOneWidget);
    expect(dismiss, findsNothing);
    Navigator.of(tester.element(find.byType(ReviewScreen))).pop();
    await tester.pumpAndSettle();

    await pump(true);
    final toggle = find.byKey(const ValueKey('insight-toggle-ckd_urine_acr'));
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    await tester.ensureVisible(dismiss);
    await tester.tap(dismiss);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('insight-reason-not_relevant')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('insight-dismiss-send')));
    await tester.pumpAndSettle();
    expect(insights.dismissed, ['ckd_urine_acr|not_relevant|7']);
    expect(find.text('No urine ACR in the last 12 months.'), findsNothing);
  }, variant: desktopWidths);
}
