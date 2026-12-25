import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_completeness/domain/completeness.dart';
import 'package:egy_akin/features/v4_completeness/presentation/pages/review_screen.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab_cubit.dart';
import 'package:egy_akin/features/v4_form/presentation/section_form.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_v4.dart';
import 'package:egy_akin/features/v4_patient_file/data/patient_file_repository.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_overview.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_summary.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/v4_patient_file_page.dart';
import 'package:egy_akin/features/v4_research/data/my_research_api.dart'
    show AnswerPlace;
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

class _Repo implements PatientFileRepository {
  _Repo({this.canEdit = true});

  final bool canEdit;

  @override
  Future<PatientOverview> overview(String patientId) async {
    final body = _c('patient-overview-owner.json') as Map;
    if (!canEdit) (body['data'] as Map)['permissions'] = {'edit': false};
    return PatientOverview.fromResponse(body);
  }

  @override
  Future<List<JourneyItem>> journey(String patientId) async => const [];

  @override
  Future<PatientSummary> summary(String patientId) async =>
      throw Exception('no summary');

  @override
  Future<List<PatientFileItem>> files(String patientId) async => const [];
}

/// Episode 7 (CKD) is open; 9 (AKI) was submitted. Only AKI has the outcome
/// section, which the submit does not lock.
class _Api implements PatientApiV4 {
  final calls = <String>[];
  final submitted = <String>{'9'};
  Object? submitFails;
  Object? saveFails;

  @override
  Future<PatientForm> form(String patientId, {String? episodeId}) async {
    final raw = _c('patient-form.json');
    final sections = raw['data']['sections'] as List;
    for (final s in sections) {
      s['locked'] =
          s['scope_default'] != 'patient' && submitted.contains(episodeId);
    }
    if (episodeId == '9') {
      sections.add({
        'id': 8,
        'key': 'outcome',
        'name': 'Outcome',
        'scope_default': 'episode',
        'locked': false,
        'questions': [
          {
            'id': 801,
            'question': 'Outcome of the patient',
            'type': 'select',
            'values': ['Recovered', 'Died'],
            'mandatory': true,
            'conditions': <Object>[],
            'answer': null,
          },
        ],
      });
    }
    return PatientForm.fromResponse(raw);
  }

  @override
  Future<AnswersSaveResult> saveAnswers(
    String patientId,
    List<Map<String, dynamic>> answers, {
    Map<String, dynamic> extra = const {},
  }) async {
    calls.add('save ${answers.map((a) => a['question_id']).join(',')}');
    if (saveFails != null) throw saveFails!;
    return const AnswersSaveResult();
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
    calls.add('submit $episodeId');
    if (submitFails != null) throw submitFails!;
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

Future<void> _open(
  WidgetTester tester,
  _Api api, {
  AnswerPlace? openAt,
  bool canEdit = true,
}) async {
  await pumpDesktop(
    tester,
    V4PatientFilePage(
      patientId: '45',
      repository: _Repo(canEdit: canEdit),
      api: api,
      openAt: openAt,
      openSections: () {},
    ),
  );
  await tester.pumpAndSettle();
}

/// The review's section list needs more room than 652 in the wide test font.
Future<void> _openReview(WidgetTester tester) async {
  await tester.tap(_key('patient-file-review'));
  await tester.pumpAndSettle();
  if (desktopWidths.currentValue == 652) tester.takeException();
}

Finder _key(String key) => find.byKey(ValueKey(key));

/// Types a creatinine in the Data tab, unsaved, then opens the review.
Future<DataTabCubit> _editAndReview(WidgetTester tester, _Api api) async {
  await _open(tester, api);
  await tester.tap(find.text('Data'));
  await tester.pumpAndSettle();
  final cubit = tester
      .element(_key('data-episode-7'))
      .read<DataTabCubit>();
  cubit.setAnswer('7', '71', const FormAnswer(value: '2'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Overview').first);
  await tester.pumpAndSettle();
  await _openReview(tester);
  await _submit(tester);
  return cubit;
}

Future<void> _submit(WidgetTester tester) async {
  await tester.ensureVisible(_key('review-submit-anyway'));
  await tester.tap(_key('review-submit-anyway'));
  await tester.pumpAndSettle();
  await tester.tap(_key('submit-confirm'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the submit saves unsaved answers first, once agreed', (
    tester,
  ) async {
    final api = _Api();
    final cubit = await _editAndReview(tester, api);
    expect(_key('submit-unsaved-dialog'), findsOneWidget);
    expect(api.calls, isEmpty);

    await tester.tap(_key('submit-cancel'));
    await tester.pumpAndSettle();
    expect(api.calls, isEmpty);
    expect(find.byType(ReviewScreen), findsOneWidget);
    expect(_key('review-submit-error'), findsNothing);

    await _submit(tester);
    await tester.tap(_key('submit-save'));
    await tester.pumpAndSettle();
    expect(api.calls, ['save 71', 'submit 7']);
    expect(find.text('Final submit done.'), findsOneWidget);
    // The form is read again, so its lock shows at once.
    expect(cubit.canEditSection('7', '6'), isFalse);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('a failed save stops the submit and says so', (tester) async {
    final api = _Api()
      ..saveFails = const PatientApiException(PatientApiFailure.offline);
    final cubit = await _editAndReview(tester, api);
    await tester.tap(_key('submit-save'));
    await tester.pumpAndSettle();
    expect(api.calls, ['save 71']);
    expect(_key('review-submit-error'), findsOneWidget);
    expect(cubit.state.drafts['7']?['71']?.value, '2');
  }, variant: desktopWidths);

  testWidgets("a refused submit shows the server's reason and can be tried "
      'again', (tester) async {
    final api = _Api()
      ..submitFails = const PatientApiException(
        PatientApiFailure.invalid,
        message: 'Add the start date first.',
      );
    await _open(tester, api);
    await _openReview(tester);
    await _submit(tester);
    expect(find.text('Add the start date first.'), findsOneWidget);
    expect(find.text('Final submit done.'), findsNothing);
    expect(tester.takeException(), isNull);

    api.submitFails = null;
    await _submit(tester);
    expect(find.text('Final submit done.'), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('Add outcome opens the submitted episode, editable', (
    tester,
  ) async {
    await _open(
      tester,
      _Api(),
      openAt: const AnswerPlace(patientId: '45', sectionId: '8', questionId: '801'),
    );
    final page = tester.widget<SectionFormPage>(find.byType(SectionFormPage));
    expect(page.episodeId, '9');
    expect(page.canEdit, isTrue);
    expect(_key('section-save'), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('a doctor who may not edit the file reads the outcome only', (
    tester,
  ) async {
    await _open(
      tester,
      _Api(),
      canEdit: false,
      openAt: const AnswerPlace(patientId: '45', sectionId: '8', questionId: '801'),
    );
    final page = tester.widget<SectionFormPage>(find.byType(SectionFormPage));
    expect(page.canEdit, isFalse);
  }, variant: desktopWidths);

  testWidgets('a draft resumes at its next section, no question named', (
    tester,
  ) async {
    await _open(
      tester,
      _Api(),
      openAt: const AnswerPlace(patientId: '45', sectionId: '8'),
    );
    final page = tester.widget<SectionFormPage>(find.byType(SectionFormPage));
    expect(page.sectionId, '8');
    expect(page.focusQuestionId, isNull);
  }, variant: desktopWidths);

  testWidgets('a place no form has says so', (tester) async {
    await _open(
      tester,
      _Api(),
      openAt: const AnswerPlace(patientId: '45', sectionId: '99', questionId: '990'),
    );
    expect(find.byType(SectionFormPage), findsNothing);
    expect(
      find.text('This question is not in this form.'),
      findsOneWidget,
    );
  }, variant: desktopWidths);
}
