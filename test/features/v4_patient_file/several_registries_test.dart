import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_completeness/domain/completeness.dart';
import 'package:egy_akin/features/v4_completeness/presentation/pages/review_screen.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/presentation/section_form.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_v4.dart';
import 'package:egy_akin/features/v4_patient_file/data/patient_file_repository.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_overview.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_summary.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/registry_names.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/v4_patient_file_page.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/widgets/journey_timeline.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

/// The contract's patient with CKD (7) and AKI (9), both open.
class _Repo implements PatientFileRepository {
  bool akiSubmitted = false;
  bool readOnly = false;
  bool asked = false;

  @override
  Future<PatientOverview> overview(String patientId) async {
    final body = _c('patient-overview-owner.json') as Map;
    final data = body['data'] as Map;
    final episodes = (data['episodes'] as List).cast<Map>()
      ..removeWhere((e) => e['is_population'] == true);
    final aki = episodes.firstWhere((e) => e['id'] == 9);
    aki.addAll(<String, dynamic>{
      'status': akiSubmitted ? 'submitted' : 'open',
      'submitted_at': akiSubmitted ? '2026-10-20T09:00:00Z' : null,
      'ended_at': null,
      'completeness': {
        'percent': 40,
        'missing_count': 5,
        'minimum_complete': false,
      },
      'reopen': {
        'can_request': akiSubmitted && !asked,
        'requested_at': asked ? '2026-10-21T09:00:00Z' : null,
      },
    });
    if (readOnly) (body['data'] as Map)['permissions'] = {'edit': false};
    return PatientOverview.fromResponse(body);
  }

  @override
  Future<List<JourneyItem>> journey(String patientId) async => [
    JourneyItem(
      label: '3-month follow-up',
      date: DateTime.now().add(const Duration(days: 90)),
      episodeId: '9',
      state: JourneyState.due,
    ),
  ];

  @override
  Future<PatientSummary> summary(String patientId) async =>
      throw Exception('no summary');

  @override
  Future<List<PatientFileItem>> files(String patientId) async => const [];
}

class _Api implements PatientApiV4 {
  _Api(this.repo);

  final _Repo repo;
  final reviewed = <String?>[];
  final submitted = <String>[];
  final reasons = <String>[];
  Object? reopenFails;

  @override
  Future<PatientForm> form(String patientId, {String? episodeId}) async {
    final raw = _c('patient-form.json');
    final sections = raw['data']['sections'] as List;
    for (final s in sections) {
      s['locked'] = repo.akiSubmitted &&
          episodeId == '9' &&
          s['scope_default'] != 'patient';
    }
    sections.add({
      'id': 17,
      'name': 'Follow-up',
      'scope_default': 'patient',
      'questions': [
        {
          'id': 1701,
          'question': 'Creatinine at follow-up',
          'type': 'string',
          'mandatory': false,
          'conditions': <Object>[],
          'answer': null,
        },
      ],
    });
    return PatientForm.fromResponse(raw);
  }

  @override
  Future<CompletenessReport> review(
    String patientId, {
    String? episodeId,
  }) async {
    reviewed.add(episodeId);
    return CompletenessReport.fromResponse(_c('patient-completeness.json'));
  }

  @override
  Future<CompletenessReport> completeness(
    String patientId, {
    String? episodeId,
  }) async => CompletenessReport.fromResponse(_c('patient-completeness.json'));

  @override
  Future<PatientEpisode?> submitEpisode(
    String patientId,
    String episodeId,
  ) async {
    submitted.add(episodeId);
    repo.akiSubmitted = true;
    return null;
  }

  @override
  Future<PatientEpisode?> requestReopen(
    String patientId,
    String episodeId,
    String reason,
  ) async {
    if (reopenFails != null) throw reopenFails!;
    reasons.add('$episodeId: $reason');
    repo.asked = true;
    return null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

Finder _key(String key) => find.byKey(ValueKey(key));

Future<_Api> _open(WidgetTester tester, {_Repo? repo}) async {
  final r = repo ?? _Repo();
  final api = _Api(r);
  await pumpDesktop(
    tester,
    V4PatientFilePage(
      patientId: '45',
      repository: r,
      api: api,
      openSections: () {},
    ),
  );
  await tester.pumpAndSettle();
  // The review's rows need more room than 652 in the wide test font.
  tester.takeException();
  return api;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('with CKD and AKI open, Review asks which one; AKI can be '
      'submitted', (tester) async {
    final api = await _open(tester);
    expect(find.text('Review CKD'), findsNothing);
    await tester.tap(_key('patient-file-review'));
    await tester.pumpAndSettle();
    expect(_key('review-pick-7'), findsOneWidget);
    expect(
      find.descendant(
        of: _key('review-pick-9'),
        matching: find.text('5 missing'),
      ),
      findsOneWidget,
    );

    api.reviewed.clear();
    await tester.tap(_key('review-pick-9'));
    await tester.pumpAndSettle();
    tester.takeException();
    expect(api.reviewed, ['9']);
    expect(find.byType(ReviewScreen), findsOneWidget);

    await _tap(tester, _key('review-submit-anyway'));
    expect(find.text('Submit AKI · Oct 2026?'), findsOneWidget);
    await _tap(tester, _key('submit-confirm'));
    expect(api.submitted, ['9']);
    // Only answers in sections that are still open are offered.
    final summary = tester.widget<SubmitSummaryScreen>(
      find.byType(SubmitSummaryScreen),
    );
    expect(summary.lockedMissing, greaterThan(0));
    for (final s in summary.report.sections) {
      expect(s.sectionId, isNot('6'));
    }
  }, variant: desktopWidths);

  testWidgets('each open registry has its own Review and missing answers', (
    tester,
  ) async {
    final api = await _open(tester);
    api.reviewed.clear();
    expect(_key('summary-completeness'), findsNothing);
    for (final text in ['G3b', '62%', 'AKI · Oct 2026', '40%']) {
      expect(
        find.descendant(
          of: _key('summary-registries'),
          matching: find.textContaining(text),
        ),
        findsOneWidget,
      );
    }
    expect(_key('attention-missing'), findsOneWidget);
    expect(_key('attention-missing-9'), findsOneWidget);
    await _tap(tester, _key('registry-review-9'));
    tester.takeException();
    expect(api.reviewed, ['9']);
  }, variant: desktopWidths);

  testWidgets('on a phone Review is on the Data tab too', (tester) async {
    await _open(tester);
    await tester.tap(find.text('Data'));
    await tester.pumpAndSettle();
    expect(_key('patient-file-review'), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('a registry row opens its own card; the follow-up its section', (
    tester,
  ) async {
    await _open(tester);
    await _tap(tester, _key('registry-9'));
    expect(_key('data-episode-9'), findsOneWidget);
    expect(find.text('AKI · Oct 2026'), findsWidgets);
    await tester.tap(find.text('Overview').first);
    await tester.pumpAndSettle();

    expect(find.textContaining('In 3 months'), findsOneWidget);
    await _tap(tester, _key('journey-0'));
    final page = tester.widget<SectionFormPage>(find.byType(SectionFormPage));
    expect(page.sectionId, '17');
  }, variant: desktopWidths);

  testWidgets('a submitted registry: ask to reopen, with a reason', (
    tester,
  ) async {
    final repo = _Repo()..akiSubmitted = true;
    final api = await _open(tester, repo: repo);
    // One registry left: Review goes straight to it.
    expect(_key('registry-review-9'), findsNothing);
    await _tap(tester, _key('reopen-ask-9'));
    expect(_key('reopen-request-sheet'), findsOneWidget);
    await tester.tap(_key('reopen-send'));
    await tester.pumpAndSettle();
    expect(api.reasons, isEmpty);

    api.reopenFails = const PatientApiException(PatientApiFailure.offline);
    await tester.enterText(_key('reopen-reason'), '  wrong creatinine ');
    await tester.pumpAndSettle();
    await tester.tap(_key('reopen-send'));
    await tester.pumpAndSettle();
    expect(_key('reopen-error'), findsOneWidget);

    api.reopenFails = null;
    await tester.tap(_key('reopen-send'));
    await tester.pumpAndSettle();
    expect(api.reasons, ['9: wrong creatinine']);
    expect(_key('reopen-request-sheet'), findsNothing);
    expect(
      find.text('Your request was sent to the administrator.'),
      findsOneWidget,
    );
    expect(_key('reopen-ask-9'), findsNothing);
    expect(_key('reopen-waiting-9'), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('who may only read the file is not offered to ask', (
    tester,
  ) async {
    await _open(
      tester,
      repo: _Repo()
        ..akiSubmitted = true
        ..readOnly = true,
    );
    expect(_key('registry-9'), findsOneWidget);
    expect(_key('reopen-ask-9'), findsNothing);
  }, variant: desktopWidths);

  testWidgets('names: the month for an admission, the day when two share it', (
    tester,
  ) async {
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
    PatientEpisode aki(String id, int month, int day) => PatientEpisode(
      id: id,
      name: 'AKI',
      endsOn: 'submit',
      startedAt: DateTime(2026, month, day),
    );
    final ckd = PatientEpisode(
      id: '1',
      name: 'CKD',
      stageLabel: 'G3b',
      endsOn: 'manual',
      startedAt: DateTime(2025, 3, 2),
    );
    final first = aki('2', 10, 1);
    final later = aki('3', 12, 5);
    final same = aki('4', 12, 20);
    expect(registryName(context, [ckd, first], ckd), 'CKD · G3b');
    expect(registryName(context, [ckd, first], first), 'AKI · Oct 2026');
    expect(registryName(context, [later, same], later), 'AKI · 5 Dec 2026');
    expect(registryName(context, [later, same], same), 'AKI · 20 Dec 2026');
  }, variant: desktopWidths);

  testWidgets('the patient line keeps its order in Arabic', (tester) async {
    Future<String> line(TextDirection direction) async {
      late BuildContext context;
      await pumpDesktop(
        tester,
        Directionality(
          textDirection: direction,
          child: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      );
      return patientLine(context, name: 'Hoda Gamal', age: 66, registry: 'AKI');
    }

    expect(await line(TextDirection.ltr), 'Hoda Gamal · 66 y · AKI');
    expect(
      await line(TextDirection.rtl),
      '\u2068Hoda Gamal\u2069 · \u206866 y\u2069 · \u2068AKI\u2069',
    );
  });

  testWidgets('a follow-up is "due" only when it is near', (tester) async {
    Future<void> show(DateTime now) => pumpDesktop(
      tester,
      Scaffold(
        body: JourneyTimeline(
          now: now,
          onOpenEpisode: (_) {},
          items: [
            JourneyItem(
              label: '3-month follow-up',
              date: DateTime(2027, 3, 24),
              state: JourneyState.due,
            ),
          ],
        ),
      ),
    );
    await show(DateTime(2026, 12, 24));
    expect(find.text('24 Mar 2027 · In 3 months'), findsOneWidget);
    await show(DateTime(2027, 3, 1));
    expect(find.text('24 Mar 2027 · In 23 days'), findsOneWidget);
    await show(DateTime(2027, 3, 17));
    expect(find.text('24 Mar 2027 · Due'), findsOneWidget);
    await show(DateTime(2027, 4, 17));
    expect(find.text('24 Mar 2027 · Due'), findsOneWidget);
  }, variant: desktopWidths);
}
