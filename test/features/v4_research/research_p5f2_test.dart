import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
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
  final fixes = <String>[];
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
  Future<void> fixQuery(String id, String value) async {
    if (failFix) {
      throw const PatientApiException(
        PatientApiFailure.invalid,
        message: 'The value is out of range.',
      );
    }
    fixes.add('$id=$value');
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

    testWidgets('fix a query through the query path', (tester) async {
      final api = _Api();
      final events = <String, Map<String, Object>>{};
      await _pump(
        tester,
        MyResearchPage(
          api: api,
          onOpenPlace: (_) {},
          track: (e, p) => events[e] = p,
        ),
      );
      expect(find.byKey(const ValueKey('query-31')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('query-fix-31')));
      await tester.pumpAndSettle();
      expect(find.text('Creatinine: “21”'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('query-answer-text')),
        '2.1',
      );
      await tester.tap(find.byKey(const ValueKey('query-answer-send')));
      await tester.pumpAndSettle();
      expect(api.fixes, ['31=2.1']);
      expect(events['query_answered'], {'kind': 'fix'});
      expect(find.byKey(const ValueKey('query-31')), findsNothing);
    });

    testWidgets('a refused fix shows the server message', (tester) async {
      final api = _Api()..failFix = true;
      await _pump(tester, MyResearchPage(api: api, onOpenPlace: (_) {}));
      await tester.tap(find.byKey(const ValueKey('query-fix-31')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('query-answer-text')),
        '210',
      );
      await tester.tap(find.byKey(const ValueKey('query-answer-send')));
      await tester.pumpAndSettle();
      expect(find.text('The value is out of range.'), findsOneWidget);
      expect(find.byKey(const ValueKey('query-answer-sheet')), findsOneWidget);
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
      final target = find.byKey(const ValueKey('answer-history-320'));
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
      expect(find.byKey(const ValueKey('answer-history-320')), findsNothing);
      await cubit.close();
    });
  });
}
