import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/domain/reading_moment.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab_cubit.dart';
import 'package:egy_akin/features/v4_form/presentation/section_form.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_research/data/my_research_api.dart';
import 'package:egy_akin/features/v4_research/presentation/answer_history_sheet.dart';
import 'package:egy_akin/features/v4_research/presentation/my_research_page.dart';
import 'package:flutter_test/flutter_test.dart';

final Map<String, dynamic> _fx =
    jsonDecode(
          File('test/fixtures/api/v4/research-p5f2.json').readAsStringSync(),
        )
        as Map<String, dynamic>;

dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

const _offline = PatientApiException(PatientApiFailure.offline);

class _Api implements MyResearchApi {
  String meKey = 'research_me';
  bool failMe = false;
  bool failFix = false;
  bool failForm = false;

  /// Laid over question 71 of the contract form.
  Map<String, dynamic> question = {};
  Object? answer;
  final fixes = <(String, Object)>[];
  final replies = <String>[];
  final history = <String>[];

  @override
  Future<MyResearch> me() async {
    if (failMe) throw _offline;
    return MyResearch.fromResponse(_fx[meKey]);
  }

  @override
  Future<List<QualityIssue>> quality() async =>
      QualityIssue.listFromResponse(_fx['research_me_quality']);

  @override
  Future<List<DataQuery>> openQueries() async =>
      (_fx['queries']['data'] as List)
          .map(DataQuery.fromJson)
          .whereType<DataQuery>()
          .toList();

  @override
  Future<void> replyQuery(String id, String reply) async =>
      replies.add('$id=$reply');

  @override
  Future<void> fixQuery(String id, Object value) async {
    if (failFix) {
      throw const PatientApiException(
        PatientApiFailure.invalid,
        message: 'The given data was invalid.',
        errors: {
          'value': ['The value is out of range.'],
        },
      );
    }
    fixes.add((id, value));
  }

  @override
  Future<PatientForm> form(String patientId, String? episodeId) async {
    if (failForm) throw _offline;
    final raw = _c('patient-form.json');
    for (final s in raw['data']['sections'] as List) {
      for (final q in s['questions'] as List) {
        if (q['id'] != 71) continue;
        (q as Map).addAll(question);
        if (answer != null) (q['answer'] as Map)['value'] = answer;
      }
    }
    return PatientForm.fromResponse(raw);
  }

  @override
  Future<List<AnswerRevision>> answerHistory(
    String patientId,
    String questionId,
  ) async {
    history.add('$patientId/$questionId');
    return AnswerRevision.listFromResponse(_fx['answer_history']);
  }
}

Future<void> _pump(
  WidgetTester tester,
  Widget page, {
  double width = 390,
}) async {
  tester.view.physicalSize = Size(width, 1800);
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
        builder: (_, __) => MaterialApp(home: NewLookTheme(child: page)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('my research, quality, queries and history parse', () {
    final me = MyResearch.fromResponse(_fx['research_me']);
    expect(
      [me.cases, me.completeCases, me.completenessPct, me.points],
      [38, 29, 86, 1240],
    );
    expect(me.studies.first.target, 60);
    expect(me.studies.last.target, isNull);
    expect(me.papers.single.year, 2026);
    expect(MyResearch.fromResponse(_fx['research_me_new']).isNew, isTrue);

    final quality = QualityIssue.listFromResponse(_fx['research_me_quality']);
    expect(quality, hasLength(1), reason: 'zero counts are left out');
    expect(quality.single.labelFor('ar'), 'قيمة خارج المدى');
    expect(quality.single.first!.isExact, isTrue);

    final q = DataQuery.fromJson(_fx['queries']['data'][0])!;
    expect(q.askedBy, 'Dr. Emad Samaan');
    expect(q.place.questionId, '71');

    final h = AnswerRevision.listFromResponse(_fx['answer_history']);
    expect(h[1].hidden, isTrue);
    expect(h[1].value, isNull);
    expect(h[2].source, 'query_fix');
  });

  group('My research', () {
    testWidgets('numbers, quality fix, studies, papers, certificate', (
      tester,
    ) async {
      final opened = <AnswerPlace>[];
      final events = <String, Map<String, Object>>{};
      await _pump(
        tester,
        MyResearchPage(
          api: _Api(),
          onOpenPlace: opened.add,
          certificate: const Text('certificate', key: ValueKey('cert')),
          track: (e, p) => events[e] = p,
        ),
      );
      expect(events.keys, contains('my_research_opened'));
      expect(find.text('86%'), findsOneWidget);
      expect(find.text('1240'), findsOneWidget);
      expect(find.text('Value out of range'), findsOneWidget);
      expect(find.text('Outcome missing'), findsNothing);
      expect(find.text('38 of 60'), findsOneWidget);
      await tester.scrollUntilVisible(find.byKey(const ValueKey('cert')), 200);
      expect(find.text('Contrast AKI after PCI in Egypt'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('quality-fix-out_of_range')),
        -200,
      );
      await tester.tap(find.byKey(const ValueKey('quality-fix-out_of_range')));
      expect(opened.single.sectionId, '6');
      expect(opened.single.questionId, '71');
      expect(events['quality_fix_opened'], {'issue': 'out_of_range'});
    });

    Future<void> openFix(WidgetTester tester, _Api api) async {
      await _pump(tester, MyResearchPage(api: api, onOpenPlace: (_) {}));
      await tester.tap(find.byKey(const ValueKey('query-fix-31')));
      await tester.pumpAndSettle();
    }

    Future<void> type(WidgetTester tester, String key, String text) async {
      await tester.enterText(
        find.descendant(
          of: find.byKey(ValueKey(key)),
          matching: find.byType(TextFormField),
        ),
        text,
      );
      await tester.pumpAndSettle();
    }

    final save = find.byKey(const ValueKey('query-fix-save'));

    testWidgets('fix one lab reading: the others are sent as they are', (
      tester,
    ) async {
      final api = _Api()
        ..answer = [
          {'timestamp': '2026-11-27T08:00:00.000', 'value': '1.8'},
          {'timestamp': '2026-11-28T08:00:00.000', 'value': '21'},
          {'timestamp': '2026-11-29T08:00:00.000', 'value': '2.4'},
        ];
      await openFix(tester, api);
      // Nothing to send until the doctor says which reading.
      expect(tester.widget<NLPrimaryButton>(save).onPressed, isNull);
      await tester.tap(find.byKey(const ValueKey('fix-reading-1')));
      await tester.pumpAndSettle();
      await type(tester, 'smart-number-fix-71', '2.1');
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(api.fixes.single.$1, '31');
      expect(api.fixes.single.$2, [
        {'timestamp': '2026-11-27T08:00:00.000', 'value': '1.8'},
        {'timestamp': '2026-11-28T08:00:00.000', 'value': '2.1'},
        {'timestamp': '2026-11-29T08:00:00.000', 'value': '2.4'},
      ]);
      expect(find.byKey(const ValueKey('query-31')), findsNothing);
    });

    testWidgets('a new reading is added to the list', (tester) async {
      final api = _Api();
      await openFix(tester, api);
      await tester.tap(find.byKey(const ValueKey('fix-reading-new')));
      await tester.pumpAndSettle();
      await type(tester, 'smart-number-fix-71', '3');
      await tester.tap(save);
      await tester.pumpAndSettle();
      final sent = api.fixes.single.$2 as List;
      expect(sent, hasLength(2));
      expect(sent.first, {
        'timestamp': '2026-11-28T08:00:00.000',
        'value': '2.1',
      });
      expect((sent.last as Map)['value'], '3');
      // The day shown is the day chosen, not the moment of saving.
      final at = (sent.last as Map)['timestamp'];
      expect(at, endsWith('T00:00:00.000'));
      expect(ReadingMoment.isChosen(at), isTrue);
    });

    testWidgets('a reading whose day nobody wrote says so', (tester) async {
      final api = _Api()
        ..question = {
          'answer': {
            'value': [
              {'timestamp': '2026-07-15T00:00:00.000', 'value': '9.5'},
            ],
            'reading_units': [
              {'unit': 'mg/dL', 'unit_status': 'known', 'undated': true},
            ],
            'state': 'answered',
          },
        };
      await openFix(tester, api);
      expect(find.text('Date unknown'), findsOneWidget);
      expect(find.textContaining('15 Jul 2026'), findsNothing);
    });

    testWidgets('a choice is picked from its options', (tester) async {
      final api = _Api()
        ..question = {
          'type': 'select',
          'values': ['Yes', 'No', 'Others'],
        }
        ..answer = 'Yes';
      await openFix(tester, api);
      expect(find.byType(TextField), findsNothing);
      // The Other text cannot travel with a fix.
      await tester.tap(find.byKey(const ValueKey('option-71-Others')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('query-fix-other')), findsOneWidget);
      expect(tester.widget<NLPrimaryButton>(save).onPressed, isNull);
      await tester.tap(find.byKey(const ValueKey('option-71-No')));
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(api.fixes, [('31', 'No')]);
    });

    testWidgets('an answer the sheet cannot fix opens the case', (
      tester,
    ) async {
      final opened = <AnswerPlace>[];
      final api = _Api()..question = {'type': 'computed'};
      await _pump(tester, MyResearchPage(api: api, onOpenPlace: opened.add));
      await tester.tap(find.byKey(const ValueKey('query-fix-31')));
      await tester.pumpAndSettle();
      expect(save, findsNothing);
      await tester.tap(find.byKey(const ValueKey('query-fix-open-case')));
      await tester.pumpAndSettle();
      expect(opened.single.questionId, '71');
      expect(api.fixes, isEmpty);
    });

    // The fix carries no unit: the server would take the number as mg/dL.
    for (final (name, status, unit) in [
      ('unknown', 'unknown', null),
      ('other', 'known', '%'),
    ]) {
      testWidgets('readings in an $name unit are fixed from the case', (
        tester,
      ) async {
        final api = _Api()
          ..question = {
            'answer': {
              'value': [
                {'timestamp': '2026-11-28T08:00:00.000', 'value': '70'},
              ],
              'reading_units': [
                {'unit': unit, 'unit_status': status},
              ],
              'state': 'answered',
            },
          };
        await openFix(tester, api);
        expect(save, findsNothing);
        expect(
          find.byKey(const ValueKey('query-fix-open-case')),
          findsOneWidget,
        );
      });
    }

    testWidgets('a form that fails to load can be tried again', (tester) async {
      final api = _Api()..failForm = true;
      await openFix(tester, api);
      expect(save, findsNothing);
      api.failForm = false;
      await tester.tap(find.byKey(const ValueKey('query-fix-retry')));
      await tester.pumpAndSettle();
      expect(save, findsOneWidget);
    });

    testWidgets('a refused fix shows the server message', (tester) async {
      final api = _Api()..failFix = true;
      await openFix(tester, api);
      await tester.tap(find.byKey(const ValueKey('fix-reading-0')));
      await tester.pumpAndSettle();
      await type(tester, 'smart-number-fix-71', '210');
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.text('The value is out of range.'), findsOneWidget);
      expect(find.byKey(const ValueKey('query-fix-sheet')), findsOneWidget);
    });

    testWidgets('reply to a query', (tester) async {
      final api = _Api();
      await _pump(tester, MyResearchPage(api: api, onOpenPlace: (_) {}));
      await tester.tap(find.byKey(const ValueKey('query-reply-31')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('query-answer-text')),
        'It is 2.1, fixed.',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('query-answer-send')));
      await tester.pumpAndSettle();
      expect(api.replies, ['31=It is 2.1, fixed.']);
    });

    testWidgets('new doctor sees the empty state', (tester) async {
      await _pump(
        tester,
        MyResearchPage(
          api: _Api()..meKey = 'research_me_new',
          onOpenPlace: (_) {},
        ),
      );
      expect(find.byKey(const ValueKey('my-research-empty')), findsOneWidget);
    });

    testWidgets('error then retry', (tester) async {
      final api = _Api()..failMe = true;
      await _pump(tester, MyResearchPage(api: api, onOpenPlace: (_) {}));
      expect(find.text("Couldn't load. Try again."), findsOneWidget);
      api.failMe = false;
      await tester.tap(find.byKey(const ValueKey('my-research-retry')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('my-research-numbers')), findsOneWidget);
    });

    testWidgets('desktop: two columns', (tester) async {
      await _pump(
        tester,
        MyResearchPage(api: _Api(), onOpenPlace: (_) {}),
        width: 1440,
      );
      final numbers = tester.getTopLeft(
        find.byKey(const ValueKey('my-research-numbers')),
      );
      final studies = tester.getTopLeft(
        find.byKey(const ValueKey('my-research-studies')),
      );
      expect(studies.dx, greaterThan(numbers.dx));
      expect(studies.dy, numbers.dy);
    });
  });

  group('answer history', () {
    testWidgets('sheet shows value, who, source; hidden values muted', (
      tester,
    ) async {
      await _pump(
        tester,
        AnswerHistorySheet(
          question: 'Does the patient have DM?',
          load: () async =>
              AnswerRevision.listFromResponse(_fx['answer_history']),
        ),
      );
      expect(find.text('No'), findsOneWidget);
      expect(find.text('Value hidden'), findsOneWidget);
      expect(find.textContaining('Query fix'), findsOneWidget);
      expect(find.textContaining('AI draft'), findsOneWidget);
    });

    testWidgets('readings show value and date, under their episode', (
      tester,
    ) async {
      await _pump(
        tester,
        AnswerHistorySheet(
          question: 'Creatinine',
          episodes: const {'7': 'AKI', '9': 'CKD'},
          // As the server sends it: each reading is its own JSON text.
          load: () async => AnswerRevision.listFromResponse({
            'data': [
              {
                'value': [
                  '{"timestamp":"2026-11-28T08:00:00.000","value":"2.1"}',
                  '{"timestamp":"2026-11-29T08:00:00.000","value":"1.9"}',
                ],
                'episode_id': 7,
              },
              {
                'value': ['Fever', 'Cough'],
                'episode_id': 9,
              },
            ],
          }),
        ),
      );
      expect(find.text('2.1 · 2026-11-28\n1.9 · 2026-11-29'), findsOneWidget);
      expect(find.text('Fever, Cough'), findsOneWidget);
      expect(find.textContaining('AKI · '), findsOneWidget);
      expect(find.textContaining('CKD · '), findsOneWidget);
    });

    testWidgets('long-press an answer in the form opens its history', (
      tester,
    ) async {
      final api = _Api();
      final cubit = DataTabCubit(
        loadForm: (_) async =>
            PatientForm.fromResponse(_c('patient-form.json')),
        episodes: const [DataEpisode(id: '7', name: 'AKI')],
        answerHistory: (q) => api.answerHistory('1045', q),
      );
      await cubit.load();
      await _pump(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            child: BlocProvider.value(
              value: cubit,
              child: const SectionFormView(episodeId: '7', sectionId: '1'),
            ),
          ),
        ),
      );
      final target = find.byKey(const ValueKey('v4-question-320'));
      expect(target, findsOneWidget);
      await tester.ensureVisible(target);
      await tester.longPress(target);
      await tester.pumpAndSettle();
      expect(api.history, ['1045/320']);
      expect(
        find.byKey(const ValueKey('answer-history-sheet')),
        findsOneWidget,
      );
      await cubit.close();
    });

    testWidgets('no history without the API', (tester) async {
      final cubit = DataTabCubit(
        loadForm: (_) async =>
            PatientForm.fromResponse(_c('patient-form.json')),
        episodes: const [DataEpisode(id: '7', name: 'AKI')],
      );
      await cubit.load();
      await _pump(
        tester,
        Scaffold(
          body: SingleChildScrollView(
            child: BlocProvider.value(
              value: cubit,
              child: const SectionFormView(episodeId: '7', sectionId: '1'),
            ),
          ),
        ),
      );
      final target = find.byKey(const ValueKey('v4-question-320'));
      await tester.ensureVisible(target);
      await tester.longPress(target);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('answer-history-sheet')), findsNothing);
      await cubit.close();
    });
  });
}
