import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_research/data/my_research_api.dart';
import 'package:egy_akin/features/v4_research/data/studies_api.dart';
import 'package:egy_akin/features/v4_research/presentation/quality_cases_page.dart';
import 'package:egy_akin/features/v4_research/presentation/research_tools_card.dart';
import 'package:egy_akin/features/v4_research/presentation/study_page.dart';
import 'package:egy_akin/features/web_tools/app_link.dart';
import 'package:egy_akin/features/web_tools/data/web_tool_models.dart';
import 'package:egy_akin/features/web_tools/data/web_tools_repository.dart';
import 'package:egy_akin/features/web_tools/presentation/calculators_page.dart';
import 'package:flutter_test/flutter_test.dart';

dynamic _fixture(String name) =>
    jsonDecode(File('test/fixtures/api/v4/$name.json').readAsStringSync());

class _Studies extends Fake implements StudiesApi {
  _Studies(this.details, {this.fail = false});

  final StudyDetails details;
  bool fail;
  final calls = <String>[];

  @override
  Future<StudyDetails> study(String studyId) async {
    calls.add('study $studyId');
    if (fail) throw const PatientApiException(PatientApiFailure.offline);
    return details;
  }

  @override
  Future<void> leave(String studyId) async => calls.add('leave $studyId');
}

class _Tools extends Fake implements WebToolsRepository {
  _Tools(this.tools);

  final List<SiteTool>? tools;

  @override
  Future<List<SiteTool>> siteTools() async =>
      tools ?? (throw const SocketException('offline'));
}

final _siteTools = SiteTool.listFromResponse(
  _fixture('site-tools-calculators'),
);

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  double width = 390,
}) async {
  tester.view.physicalSize = Size(width, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiBlocProvider(
      providers: [
        BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
        BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
      ],
      child: ScreenUtilInit(
        designSize: Size(width, 844),
        builder: (_, _) => MaterialApp(
          home: NewLookTheme(child: Scaffold(body: child)),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(_key(key));
  await tester.pumpAndSettle();
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

void main() {
  final details = StudyDetails.fromResponse(_fixture('contract/study-page'))!;

  test('the study page of the server parses', () {
    expect(details.lead, 'Mona Fathy');
    expect([for (final g in details.groups) g.name], ['Cases', 'Controls']);
    expect(details.patients, hasLength(2));
    expect(details.patients.first.missing, 2);
    expect(details.patients.first.missingPlace?.questionId, '72');
    expect(details.patients.last.missingPlace, isNull);
    expect(StudyDetails.fromResponse({'data': null}), isNull);
  });

  testWidgets(
    'study page: my patients, the missing answer, leaving asks first',
    (tester) async {
      final api = _Studies(details);
      final opened = <String>[];
      final places = <AnswerPlace>[];
      var managed = 0;
      await _pump(
        tester,
        StudyPage(
          api: api,
          studyId: '7',
          onOpenPatient: opened.add,
          onOpenPlace: places.add,
          pickPatient: (_) async => null,
          onManage: (_) => managed++,
        ),
      );
      expect(find.text('Contrast AKI after PCI'), findsWidgets);
      expect(find.textContaining('Ahmed Mostafa Ali'), findsOneWidget);
      expect(
        find.descendant(
          of: _key('study-patient-visit-1205'),
          matching: find.textContaining('Overdue'),
        ),
        findsNothing,
      );
      expect(
        tester.widget<Text>(_key('study-patient-visit-1205')).data,
        allOf(contains('Day 7'), contains('Overdue')),
      );
      expect(_key('study-patient-missing-1211'), findsNothing);
      expect(_key('study-page-manage'), findsNothing, reason: 'not the lead');

      await _tap(tester, 'study-patient-open-1211');
      expect(opened, ['1211']);
      await _tap(tester, 'study-patient-missing-1205');
      expect(places.single.questionId, '72');
      expect(places.single.patientId, '1205');
      // Read again on the way back.
      expect(api.calls.where((c) => c == 'study 7').length, 3);

      await _tap(tester, 'study-page-leave');
      expect(find.text('Leave this study?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(api.calls, isNot(contains('leave 7')));
      expect(managed, 0);
    },
  );

  testWidgets('study page: a failed read offers Retry', (tester) async {
    final api = _Studies(details, fail: true);
    await _pump(
      tester,
      StudyPage(
        api: api,
        studyId: '7',
        name: 'Contrast AKI after PCI',
        onOpenPatient: (_) {},
        onOpenPlace: (_) {},
        pickPatient: (_) async => null,
      ),
    );
    expect(find.text('Contrast AKI after PCI'), findsWidgets);
    api.fail = false;
    await _tap(tester, 'study-page-retry');
    expect(_key('study-page-patients'), findsOneWidget);
  });

  testWidgets('a study says where it stands, in the words of the server', (
    tester,
  ) async {
    late BuildContext context;
    await _pump(
      tester,
      Builder(
        builder: (c) {
          context = c;
          return const SizedBox();
        },
      ),
    );
    expect(
      [
        for (final status in [
          'draft',
          'pending_approval',
          'active',
          'closed',
          'archived',
        ])
          studyStatusText(context, status),
      ],
      ['Draft', 'With the committee', null, 'Closed', 'Closed'],
    );
  });

  testWidgets('cases of a data problem: one after the other', (tester) async {
    final issues = QualityIssue.listFromResponse(
      _fixture('contract/research-me-quality'),
    );
    expect(issues.first.cases, hasLength(3));
    final opened = <String>[];
    await _pump(
      tester,
      QualityCasesPage(
        issue: issues.first,
        onOpenPlace: (place) => opened.add(place.patientId),
      ),
    );
    expect(find.text('Open the first case'), findsOneWidget);
    await _tap(tester, 'quality-next-case');
    await _tap(tester, 'quality-next-case');
    await _tap(tester, 'quality-case-1211');
    expect(opened, ['1205', '1207', '1211']);
    expect(find.text('All cases opened'), findsOneWidget);
    await _tap(tester, 'quality-next-case');
    expect(opened, hasLength(3), reason: 'nothing is left to open');
  });

  testWidgets('cases of a data problem: says when there are more', (
    tester,
  ) async {
    final issue = QualityIssue.listFromResponse(
      _fixture('contract/research-me-quality'),
    ).last;
    await _pump(tester, QualityCasesPage(issue: issue, onOpenPlace: (_) {}));
    expect(
      find.text('And 7 more. They show here as these are done.'),
      findsOneWidget,
    );
  });

  testWidgets('research tools: hidden without the research page', (
    tester,
  ) async {
    final opened = <String>[];
    await _pump(
      tester,
      ResearchToolsCard(
        onOpen: (path, _) => opened.add(path),
        repository: _Tools(const []),
      ),
    );
    expect(_key('research-tools'), findsNothing);
    expect(opened, isEmpty);
  });

  group('calculators list', () {
    test('the names come from the server, in both languages', () {
      final tool = _siteTools.firstWhere((t) => t.key == 'calculators');
      expect(tool.items, isNotEmpty);
      for (final item in tool.items) {
        expect(item.titleFor('en'), isNotEmpty, reason: item.key);
        expect(item.titleFor('ar'), isNotEmpty, reason: item.key);
        expect(item.groupFor('ar'), isNotEmpty, reason: item.key);
        expect(item.path, contains(item.key), reason: item.key);
      }
    });

    testWidgets('GFR first and once, the others open by their path', (
      tester,
    ) async {
      var gfr = 0;
      final opened = <String>[];
      await _pump(
        tester,
        CalculatorsPage(
          onOpenGfr: () => gfr++,
          onOpen: (path, _) => opened.add(path),
          repository: _Tools(_siteTools),
        ),
      );
      final items = _siteTools
          .firstWhere((t) => t.key == 'calculators')
          .items
          .where((item) => item.key != CalculatorsPage.gfrKey)
          .toList();
      expect(_key('calculator-${CalculatorsPage.gfrKey}'), findsNothing);
      for (final item in items) {
        expect(_key('calculator-${item.key}'), findsOneWidget);
      }
      await _tap(tester, 'calculator-gfr');
      expect(gfr, 1);
      await _tap(tester, 'calculator-${items.last.key}');
      expect(opened, [items.last.path]);
    });

    testWidgets('without a connection GFR still opens and Retry is there', (
      tester,
    ) async {
      var gfr = 0;
      await _pump(
        tester,
        CalculatorsPage(
          onOpenGfr: () => gfr++,
          onOpen: (_, _) {},
          repository: _Tools(null),
        ),
      );
      expect(_key('calculators-retry'), findsOneWidget);
      await _tap(tester, 'calculator-gfr');
      expect(gfr, 1);
    });
  });

  test('a patient link of the site can name the answer', () {
    final link =
        AppLink.parse(
              Uri.parse('egyakin://patient/45?section_id=8&question_id=79'),
            )!
            as PatientAppLink;
    expect(
      [link.patientId, link.sectionId, link.questionId],
      ['45', '8', '79'],
    );
    final bad =
        AppLink.parse(Uri.parse('egyakin://patient/45?section_id=x'))!
            as PatientAppLink;
    expect(bad.sectionId, isNull);
  });
}
