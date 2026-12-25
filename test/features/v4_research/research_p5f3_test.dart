import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab_cubit.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_research/data/my_research_api.dart';
import 'package:egy_akin/features/v4_research/data/studies_api.dart';
import 'package:egy_akin/features/v4_research/presentation/study_form_page.dart';
import 'package:egy_akin/features/v4_research/presentation/studies_tile.dart';
import 'package:egy_akin/features/v4_research/presentation/study_questions_list.dart';
import 'package:flutter_test/flutter_test.dart';

final Map<String, dynamic> _fx =
    jsonDecode(
          File('test/fixtures/api/v4/research-p5f3.json').readAsStringSync(),
        )
        as Map<String, dynamic>;

class _LockedApi extends _Api {
  @override
  Future<Eligibility> eligibility(String studyId, String patientId) async =>
      Eligibility.fromResponse({
        'data': {
          'result': 'eligible',
          'already_enrolled': true,
          'enrolment_status': 'completed',
        },
      });
}

class _Api implements StudiesApi {
  String eligibilityKey = 'eligibility_unknown';
  bool enrolled = false;
  bool failEnrol = false;
  final calls = <String>[];

  @override
  Future<List<MemberStudy>> memberStudies() async =>
      (_fx['member_studies']['data'] as List)
          .map(MemberStudy.fromJson)
          .whereType<MemberStudy>()
          .toList();

  @override
  Future<StudyDetails> study(String studyId) async =>
      StudyDetails.fromResponse(_contract('study-page'))!;

  @override
  Future<void> leave(String studyId) async => calls.add('leave $studyId');

  @override
  Future<List<StudyEnrolment>> enrolments(String patientId) async =>
      StudyEnrolment.listFromResponse(_fx['enrolments']);

  @override
  Future<Eligibility> eligibility(String studyId, String patientId) async =>
      Eligibility.fromResponse(_fx[eligibilityKey], patientId);

  @override
  Future<void> enrol(
    String studyId,
    String patientId, {
    String? groupId,
    required bool consent,
    bool anyway = false,
  }) async {
    if (failEnrol) throw const PatientApiException(PatientApiFailure.offline);
    calls.add('enrol $studyId $patientId g=$groupId c=$consent a=$anyway');
  }

  @override
  Future<void> complete(String studyId, String patientId) async =>
      calls.add('complete $studyId');

  @override
  Future<void> withdraw(
    String studyId,
    String patientId, {
    required String reason,
    required bool keepData,
  }) async => calls.add('withdraw $studyId $reason keep=$keepData');

  @override
  Future<void> markVisit(String studyId, String visitId, bool done) async =>
      calls.add('visit $studyId $visitId $done');

  @override
  Future<PatientForm> studyForm(
    String patientId,
    String studyId, {
    String? visitId,
    String? episodeId,
  }) => throw UnimplementedError();
}

Future<void> _pump(WidgetTester tester, Widget child) async {
  tester.view.physicalSize = const Size(390, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(390, 844),
        builder: (_, __) => MaterialApp(
          home: NewLookTheme(
            child: Scaffold(body: SingleChildScrollView(child: child)),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

dynamic _contract(String name) => jsonDecode(
  File('test/fixtures/api/v4/contract/$name.json').readAsStringSync(),
);

class _OneApi extends _Api {
  _OneApi(this.enrolment);

  final StudyEnrolment enrolment;

  @override
  Future<List<StudyEnrolment>> enrolments(String patientId) async => [
    enrolment,
  ];
}

/// The contract form for any visit.
class _FormApi extends _Api {
  final reads = <String?>[];

  @override
  Future<PatientForm> studyForm(
    String patientId,
    String studyId, {
    String? visitId,
    String? episodeId,
  }) async {
    reads.add(visitId);
    return PatientForm.fromResponse(_contract('patient-form'));
  }
}

void main() {
  test('P5-L6 contract: visits by server state, rules by holds', () {
    final e = StudyEnrolment.listFromResponse(
      _contract('patient-studies'),
    ).single;
    expect([e.studyId, e.group, e.status], ['7', 'Cases', 'enrolled']);
    expect(
      [for (final v in e.visits) e.stateOf(v)],
      [VisitState.overdue, VisitState.later, VisitState.later],
    );
    final el = Eligibility.fromResponse(_contract('study-eligibility'), '45');
    expect(el.result, 'pending');
    expect(el.eligible, isFalse);
    expect(el.rules.first.label, '"Gender" is Male');
    expect(el.rules.first.result, RuleResult.meets);
    expect(el.rules.last.label, '"eGFR" is less than 15');
    expect(el.rules.first.answer, 'Male');
    expect(el.rules.last.answer, isNull);
    expect(el.rules.last.exclusion, isTrue);
    expect(el.rules.last.result, RuleResult.missing);
    expect(el.rules.last.place?.questionId, '602');
    expect(el.alreadyEnrolled, isFalse);
    expect(el.enrolmentStatus, isNull);
    final again = Eligibility.fromResponse({
      'data': {
        'result': 'eligible',
        'already_enrolled': true,
        'enrolment_status': 'completed',
      },
    });
    expect(again.alreadyEnrolled, isTrue);
    expect(again.enrolmentStatus, 'completed');
    final enrolled = StudyEnrolment.fromJson(
      _contract('study-enrolled')['enrolment'],
    )!;
    expect(enrolled.consent, isFalse);
    final s = MemberStudy.fromJson(_contract('studies')['data'][0])!;
    expect(s.consentRequired, isFalse);
  });

  test('studies, enrolments and eligibility parse', () {
    final e = StudyEnrolment.listFromResponse(_fx['enrolments']).single;
    expect(
      [e.studyId, e.name, e.enrolled, e.target],
      ['9', 'AKI snapshot', 12, 40],
    );
    expect(e.consent, isTrue);
    expect(e.isActive, isTrue);
    expect(
      [for (final v in e.visits) e.stateOf(v)],
      [VisitState.done, VisitState.next, VisitState.later],
    );

    final m = MemberStudy.fromJson(_fx['member_studies']['data'][0])!;
    expect(m.groups.map((g) => g.name), ['Control', 'Intervention']);

    final u = Eligibility.fromResponse(_fx['eligibility_unknown'], '5');
    expect(u.result, 'unknown');
    expect(u.eligible, isFalse);
    expect(u.rules.last.result, RuleResult.missing);
    expect(u.rules.last.place!.isExact, isTrue);
    expect(u.rules.last.place!.questionId, '88');
    final i = Eligibility.fromResponse(_fx['eligibility_ineligible']);
    expect(i.rules.single.exclusion, isTrue);
    expect(i.rules.single.result, RuleResult.fails);
  });

  group('Studies tile', () {
    testWidgets('shows group, counter and visits; opens the study form', (
      tester,
    ) async {
      final opened = <String>[];
      await _pump(
        tester,
        StudiesTile(
          api: _Api(),
          patientId: '5',
          canEdit: true,
          onOpenForm: (e, v) => opened.add('${e.studyId}/${v?.id}'),
          track: (_, _) {},
        ),
      );
      expect(find.byKey(const ValueKey('studies-tile')), findsOneWidget);
      expect(find.textContaining('12 of 40'), findsOneWidget);
      expect(find.text('Baseline'), findsOneWidget);
      expect(find.textContaining('Next'), findsOneWidget);
      expect(find.byKey(const ValueKey('study-enrol')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('study-form-9')));
      await tester.tap(find.byKey(const ValueKey('study-visit-33')));
      expect(opened, ['9/32', '9/33']);
    });

    testWidgets('hidden when read-only and nothing enrolled', (tester) async {
      final api = _EmptyApi();
      await _pump(
        tester,
        StudiesTile(
          api: api,
          patientId: '5',
          canEdit: false,
          onOpenForm: (_, _) {},
        ),
      );
      expect(find.byKey(const ValueKey('studies-tile')), findsNothing);
    });

    testWidgets('no per-patient endpoint yet: the overview names show', (
      tester,
    ) async {
      await _pump(
        tester,
        StudiesTile(
          api: _MissingApi(),
          patientId: '5',
          canEdit: false,
          onOpenForm: (_, _) {},
          fallback: const [('4', 'AKI outcomes thesis 2026')],
        ),
      );
      expect(find.byKey(const ValueKey('studies-tile')), findsOneWidget);
      expect(find.text('AKI outcomes thesis 2026'), findsOneWidget);
    });

    testWidgets('enrol sheet locks a study the patient is already in', (
      tester,
    ) async {
      final api = _LockedApi();
      await _pump(
        tester,
        StudiesTile(
          api: api,
          patientId: '5',
          canEdit: true,
          onOpenForm: (_, _) {},
          onGoToAnswer: (_) {},
          track: (_, _) {},
        ),
      );
      await tester.tap(find.byKey(const ValueKey('study-enrol')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('enrol-study-7')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('enrol-already')), findsOneWidget);
      expect(find.byKey(const ValueKey('enrol-eligibility')), findsNothing);
      expect(find.byKey(const ValueKey('enrol-consent')), findsNothing);
      expect(
        tester
            .widget<NLPrimaryButton>(
              find.byKey(const ValueKey('enrol-confirm')),
            )
            .onPressed,
        isNull,
      );
    });

    testWidgets('enrol: eligibility, go to missing answer, consent, group', (
      tester,
    ) async {
      final api = _Api();
      final events = <String, Map<String, Object>>{};
      final went = <AnswerPlace>[];
      await _pump(
        tester,
        StudiesTile(
          api: api,
          patientId: '5',
          canEdit: true,
          onOpenForm: (_, _) {},
          onGoToAnswer: went.add,
          track: (e, p) => events[e] = p,
        ),
      );
      await tester.tap(find.byKey(const ValueKey('study-enrol')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('enrol-sheet')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('enrol-study-9')),
        findsNothing,
        reason: 'already enrolled there',
      );

      await tester.tap(find.byKey(const ValueKey('enrol-study-7')));
      await tester.pumpAndSettle();
      expect(find.text('Missing data to check'), findsOneWidget);
      // What the patient must have stands apart from what keeps them out.
      for (final (key, exclusion) in [
        ('enrol-must-have', false),
        ('enrol-must-not-have', true),
      ]) {
        expect(
          find.byKey(ValueKey(key)),
          Eligibility.fromResponse(
                _fx['eligibility_unknown'],
              ).rules.any((r) => r.exclusion == exclusion)
              ? findsOneWidget
              : findsNothing,
        );
      }

      // Consent required.
      NLPrimaryButton button() => tester.widget<NLPrimaryButton>(
        find.byKey(const ValueKey('enrol-confirm')),
      );
      expect(button().enabled, isFalse);

      await tester.tap(find.text('Intervention'));
      await tester.tap(find.byKey(const ValueKey('enrol-consent')));
      await tester.pumpAndSettle();
      expect(button().enabled, isTrue);

      // Unknown result: first press asks "Enrol anyway?".
      await tester.tap(find.byKey(const ValueKey('enrol-confirm')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('enrol-anyway')), findsOneWidget);
      expect(api.calls, isEmpty);

      await tester.tap(find.byKey(const ValueKey('enrol-confirm')));
      await tester.pumpAndSettle();
      expect(api.calls, ['enrol 7 5 g=2 c=true a=true']);
      expect(events['study_enrolled'], {'eligibility': 'unknown'});
      expect(find.byKey(const ValueKey('enrol-sheet')), findsNothing);
      expect(went, isEmpty);
    });

    testWidgets('consent and group belong to the study they were set for', (
      tester,
    ) async {
      final api = _Api();
      const groups = [
        StudyGroup(id: '1', name: 'Control'),
        StudyGroup(id: '2', name: 'Intervention'),
      ];
      await _pump(
        tester,
        EnrolSheet(
          api: api,
          patientId: '5',
          studies: const [
            MemberStudy(id: '7', name: 'First', groups: groups),
            MemberStudy(id: '8', name: 'Second', groups: groups),
          ],
        ),
      );
      bool ticked() => tester
          .widget<NLOptionRow>(find.byKey(const ValueKey('enrol-consent')))
          .selected;
      Future<void> tap(Finder f) async {
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      await tap(find.byKey(const ValueKey('enrol-study-7')));
      await tap(find.text('Intervention'));
      await tap(find.byKey(const ValueKey('enrol-consent')));
      expect(ticked(), isTrue);

      // The same study again keeps what was set.
      await tap(find.byKey(const ValueKey('enrol-study-7')));
      expect(ticked(), isTrue);

      await tap(find.byKey(const ValueKey('enrol-study-8')));
      expect(ticked(), isFalse);
      expect(
        tester
            .widget<NLSegmented>(find.byKey(const ValueKey('enrol-group')))
            .selected,
        -1,
        reason: 'no group is chosen for the doctor',
      );
    });

    testWidgets('go to the missing answer closes the sheet', (tester) async {
      final went = <AnswerPlace>[];
      await _pump(
        tester,
        StudiesTile(
          api: _Api(),
          patientId: '5',
          canEdit: true,
          onOpenForm: (_, _) {},
          onGoToAnswer: went.add,
          track: (_, _) {},
        ),
      );
      await tester.tap(find.byKey(const ValueKey('study-enrol')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('enrol-study-7')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('enrol-go-88')));
      await tester.pumpAndSettle();
      expect(went.single.questionId, '88');
      expect(find.byKey(const ValueKey('enrol-sheet')), findsNothing);
    });

    testWidgets('every visit done: the form opens at the last visit', (
      tester,
    ) async {
      final opened = <String?>[];
      await _pump(
        tester,
        StudiesTile(
          api: _OneApi(
            StudyEnrolment(
              studyId: '9',
              name: 'S',
              visits: [
                StudyVisit(id: '31', name: 'A', doneAt: DateTime(2026)),
                StudyVisit(id: '32', name: 'B', doneAt: DateTime(2026, 2)),
              ],
            ),
          ),
          patientId: '5',
          canEdit: true,
          onOpenForm: (_, v) => opened.add(v?.id),
          track: (_, _) {},
        ),
      );
      await tester.tap(find.byKey(const ValueKey('study-form-9')));
      expect(opened, ['32']);
    });

    testWidgets('completed: form to read, consent can still be withdrawn', (
      tester,
    ) async {
      Future<void> pump(StudyEnrolment e) async {
        await _pump(tester, const SizedBox());
        await _pump(
          tester,
          StudiesTile(
            api: _OneApi(e),
            patientId: '5',
            canEdit: true,
            onOpenForm: (_, _) {},
            track: (_, _) {},
          ),
        );
      }

      final form = find.byKey(const ValueKey('study-form-9'));
      final withdraw = find.byKey(const ValueKey('study-withdraw-9'));
      await pump(
        const StudyEnrolment(studyId: '9', name: 'S', status: 'completed'),
      );
      expect(find.text('View study form'), findsOneWidget);
      expect(withdraw, findsOneWidget);
      expect(find.byKey(const ValueKey('study-complete-9')), findsNothing);

      await pump(
        const StudyEnrolment(studyId: '9', name: 'S', status: 'withdrawn'),
      );
      expect(form, findsOneWidget);
      expect(withdraw, findsNothing);

      await pump(
        const StudyEnrolment(
          studyId: '9',
          name: 'S',
          status: 'withdrawn',
          keepsData: false,
        ),
      );
      expect(form, findsNothing);
    });

    testWidgets('withdraw needs a reason and sends keep-data', (tester) async {
      final api = _Api();
      final events = <String>[];
      await _pump(
        tester,
        StudiesTile(
          api: api,
          patientId: '5',
          canEdit: true,
          onOpenForm: (_, _) {},
          track: (e, _) => events.add(e),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('study-withdraw-9')));
      await tester.pumpAndSettle();
      NLPrimaryButton button() => tester.widget<NLPrimaryButton>(
        find.byKey(const ValueKey('withdraw-confirm')),
      );
      expect(button().enabled, isFalse);
      await tester.enterText(
        find.byKey(const ValueKey('withdraw-reason')),
        'Moved away',
      );
      await tester.tap(find.byKey(const ValueKey('withdraw-keep-data')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('withdraw-confirm')));
      await tester.pumpAndSettle();
      expect(api.calls, ['withdraw 9 Moved away keep=false']);
      expect(events, ['study_withdrawn']);
    });
  });

  group('Study form', () {
    const visits = [
      StudyVisit(id: '31', name: 'Baseline'),
      StudyVisit(id: '32', name: 'Month 3'),
    ];

    /// The form over a first page, as the patient file pushes it.
    Future<_FormApi> open(
      WidgetTester tester, {
      String status = 'enrolled',
      List<List<Map<String, dynamic>>>? saved,
      PatientApiException? refuse,
    }) async {
      final api = _FormApi();
      await _pump(
        tester,
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => NewLookTheme(
                  child: StudyFormPage(
                    api: api,
                    patientId: '5',
                    enrolment: StudyEnrolment(
                      studyId: '9',
                      name: 'S',
                      status: status,
                      visits: visits,
                    ),
                    visit: visits.first,
                    episodes: const [DataEpisode(id: '7', name: 'AKI')],
                    saveAnswers: (items) async {
                      saved?.add(items);
                      if (refuse != null) throw refuse;
                      return const AnswersSaveResult();
                    },
                    track: (_, _) {},
                  ),
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return api;
    }

    DataTabCubit cubit(WidgetTester tester) =>
        BlocProvider.of<DataTabCubit>(tester.element(find.byType(StudyQuestionsList)));

    Future<void> pick(WidgetTester tester, String id) async {
      await tester.tap(find.byKey(ValueKey('study-visit-pick-$id')));
      await tester.pumpAndSettle();
    }

    testWidgets('edits stay when the visit changes, and leaving asks', (
      tester,
    ) async {
      final saved = <List<Map<String, dynamic>>>[];
      final api = await open(tester, saved: saved);
      cubit(tester).setAnswer('7', '16', const FormAnswer(value: 'No'));
      await tester.pumpAndSettle();

      await pick(tester, '32');
      expect(cubit(tester).hasUnsaved, isFalse);
      // The other visit's edit still counts.
      final navigator = tester.state<NavigatorState>(
        find.byType(Navigator).first,
      );
      await navigator.maybePop();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('nl-question')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('nl-question-no')));
      await tester.pumpAndSettle();

      await pick(tester, '31');
      expect(cubit(tester).state.drafts['7']?['16']?.value, 'No');
      expect(api.reads, ['31', '32']);

      await cubit(tester).saveSection('7', '1');
      await tester.pumpAndSettle();
      expect(saved.single.every((i) => i['study_visit_id'] == '31'), isTrue);
      // The other visit is read again: it shares what was saved.
      api.reads.clear();
      await pick(tester, '32');
      expect(api.reads, ['32']);
    });

    testWidgets('a save refused as not enrolled makes the form read-only', (
      tester,
    ) async {
      // 409 as the server sends it.
      final refuse = PatientApiException.fromDio(
        DioException(
          requestOptions: RequestOptions(path: '/'),
          response: Response(
            requestOptions: RequestOptions(path: '/'),
            statusCode: 409,
            data: {
              'value': false,
              'message': 'The patient is not in this study.',
              'code': 'not_enrolled',
            },
          ),
        ),
      );
      await open(tester, refuse: refuse);
      cubit(tester).setAnswer('7', '16', const FormAnswer(value: 'No'));
      await cubit(tester).saveSection('7', '1');
      await tester.pumpAndSettle();
      expect(find.text('The patient is not in this study.'), findsOneWidget);
      expect(tester.widget<StudyQuestionsList>(find.byType(StudyQuestionsList)).canEdit, isFalse);
      await tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .maybePop();
      await tester.pumpAndSettle();
      expect(find.byType(StudyFormPage), findsNothing);
    });

    testWidgets('leaving asks nothing when nothing changed', (tester) async {
      await open(tester);
      await tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .maybePop();
      await tester.pumpAndSettle();
      expect(find.byType(StudyFormPage), findsNothing);
    });

    testWidgets('read-only once the patient completed the study', (
      tester,
    ) async {
      await open(tester, status: 'completed');
      expect(find.byKey(const ValueKey('study-form-closed')), findsOneWidget);
      expect(tester.widget<StudyQuestionsList>(find.byType(StudyQuestionsList)).canEdit, isFalse);
    });
  });
}

class _MissingApi extends _Api {
  @override
  Future<List<StudyEnrolment>> enrolments(String patientId) =>
      Future.error(const PatientApiException(PatientApiFailure.notFound));
}

class _EmptyApi extends _Api {
  @override
  Future<List<StudyEnrolment>> enrolments(String patientId) async => const [];
}
