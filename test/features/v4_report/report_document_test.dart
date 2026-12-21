import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_report/data/report_api.dart';
import 'package:egy_akin/features/v4_report/domain/patient_report.dart';
import 'package:egy_akin/features/v4_report/domain/report_document.dart';
import 'package:egy_akin/features/v4_report/presentation/report_cubit.dart';
import 'package:egy_akin/features/v4_report/presentation/report_document_view.dart';
import 'package:egy_akin/features/v4_report/presentation/report_tab.dart';
import 'package:flutter_test/flutter_test.dart';

/// Laravel RP-1 fixture (copied from EGYAKINAPP).
dynamic _fixture() => jsonDecode(
      File('test/fixtures/api/v4/contract/report-document.json')
          .readAsStringSync(),
    );

class _Api implements ReportApi {
  final calls = <String>[];

  /// Language of the document answered (the server echoes what was asked).
  @override
  Future<PatientReport> report(
    String patientId, {
    String? episodeId,
    ReportScope? scope,
    ReportLang? lang,
  }) async {
    calls.add('report ${scope?.wire} ${lang?.wire}');
    final body = _fixture();
    body['data']['document']['locale'] = lang?.wire ?? 'en';
    body['data']['document']['scope'] = scope?.wire ?? 'file';
    return PatientReport.fromResponse(body);
  }

  @override
  Future<(String?, DateTime?)> saveNote(
    String patientId,
    String note, {
    String? episodeId,
  }) async =>
      (note, null);

  @override
  Future<ReportShare> share(
    String patientId, {
    String? episodeId,
    ReportScope? scope,
    ReportLang? lang,
  }) async {
    calls.add('share ${scope?.wire} ${lang?.wire}');
    return const ReportShare(url: 'https://egyakin.test/r/1');
  }

  @override
  Future<DateTime?> email(
    String patientId,
    String to, {
    String? episodeId,
    ReportScope? scope,
    ReportLang? lang,
  }) async {
    calls.add('email $to ${scope?.wire} ${lang?.wire}');
    return null;
  }
}

void main() {
  group('document model', () {
    final doc = PatientReport.fromResponse(_fixture()).document!;

    test('header, episodes, key numbers', () {
      expect(doc.scope, ReportScope.file);
      expect(doc.lang, ReportLang.en);
      expect(doc.patientName, 'Zeyad Tarek Mahmoud');
      expect(doc.episodes.map((e) => e.name), ['AKI', 'CKD', 'Hemodialysis']);
      expect(doc.episodes.where((e) => e.focus).single.id, 2);
      expect(doc.keyNumbers.first.flag, 'high');
      expect(doc.glance, hasLength(4));
      expect(doc.attention.outOfRange, 2);
      expect(doc.attention.aiUnreviewed, 1);
    });

    test('labs by date, medicines, records', () {
      expect(doc.labDates, hasLength(3));
      expect(doc.labs.first.label, 'Potassium');
      expect(doc.labs.first.values['2026-12-20']!.flag, 'high');
      expect(doc.medicines.map((m) => m.name), ['Furosemide', 'Amlodipine']);
      final dialysis = doc.episodeBlocks
          .expand((b) => b.sections)
          .firstWhere((s) => s.records != null);
      expect(dialysis.records!.rows, hasLength(2));
      expect(dialysis.records!.columns.first, 'UF volume (L)');
    });

    test('blocks: shared section, yes/no, readings', () {
      expect(doc.sharedSections.single.sharedWith, hasLength(3));
      final types = doc.episodeBlocks
          .expand((b) => b.sections)
          .expand((s) => s.blocks)
          .map((b) => b.type)
          .toSet();
      expect(types, containsAll(['yes_no', 'readings', 'pairs']));
    });

    test('an old answer without a document still reads', () {
      final r = PatientReport.fromResponse({
        'data': {'diagnosis': 'x'},
      });
      expect(r.document, isNull);
    });
  });

  group('cubit', () {
    test('scope and language reload and ride on share and email', () async {
      final api = _Api();
      final cubit = ReportCubit(api, '45');
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.choose(lang: ReportLang.ar);
      await cubit.choose(scope: ReportScope.episode);
      await cubit.choose(scope: ReportScope.episode); // same: no reload
      await cubit.link('pdf');
      await cubit.email('a@b.co');
      expect(api.calls, [
        'report file en',
        'report file ar',
        'report episode ar',
        'share episode ar',
        'email a@b.co episode ar',
      ]);
      expect(cubit.state.report!.document!.lang, ReportLang.ar);
    });
  });

  group('screens', () {
    final looks = ValueVariant<(double, bool)>({
      (390, false),
      (390, true),
      (1280, false),
    });

    Future<ReportCubit> pump(WidgetTester tester, _Api api) async {
      final (width, dark) = looks.currentValue!;
      final size = Size(width, 3000);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = ReportCubit(api, '45');
      addTearDown(cubit.close);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
            BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
          ],
          child: ScreenUtilInit(
            designSize: responsiveDesignSize(size),
            builder: (_, __) => MaterialApp(
              theme: ThemeData(
                brightness: dark ? Brightness.dark : Brightness.light,
              ),
              home: Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: BlocProvider.value(
                    value: cubit..load(),
                    child: ReportTab(wide: width >= 900),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return cubit;
    }

    testWidgets('preview shows every kind of data', (tester) async {
      await pump(tester, _Api());
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('report-document')), findsOneWidget);
      for (final k in [
        'report-glance',
        'report-key-numbers',
        'report-labs',
        'report-yes-no',
        'report-readings',
        'report-records',
        'report-medicines',
        'report-timeline',
        'report-note-preview',
      ]) {
        expect(
          find.byKey(ValueKey(k), skipOffstage: false),
          findsWidgets,
          reason: k,
        );
      }
      expect(
          find.text('Dialysis sessions', skipOffstage: false), findsOneWidget);
      expect(find.text('Potassium', skipOffstage: false), findsWidgets);
    }, variant: looks);

    testWidgets('Arabic and this-episode choices reload the preview', (
      tester,
    ) async {
      final api = _Api();
      await pump(tester, api);
      await tester.tap(find.byKey(const ValueKey('report-choice-ar')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('report-choice-episode')));
      await tester.pumpAndSettle();
      expect(api.calls, [
        'report file en',
        'report file ar',
        'report episode ar',
      ]);
      expect(find.text('التقرير الطبي للمريض'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }, variant: looks);
  });

  test('a masked report numbers the files instead of naming them', () {
    Map<String, dynamic> doc({required bool masked}) => {
          'masked': masked,
          'locale': 'en',
          'files': [
            {'name': 'zeyad tarek echo.pdf', 'question': 'Echo'},
            {'name': 'zeyad.jpg'},
          ],
          'shared_sections': [
            {
              'name': 'Imaging',
              'items': [
                {
                  'id': 5,
                  'question': 'Echo',
                  'kind': 'files',
                  'text': 'zeyad tarek echo.pdf',
                  'items': ['zeyad tarek echo.pdf'],
                },
                {'id': 6, 'question': 'Side', 'kind': 'list', 'items': ['Left']},
              ],
            },
          ],
        };
    final masked = ReportDocument.fromJson(doc(masked: true))!;
    expect(masked.files.map((f) => f.name), ['File 1', 'File 2']);
    expect(masked.files.first.question, 'Echo');
    final items = masked.sharedSections.single.items;
    expect(items.first.items, ['File 1']);
    expect(items.first.text, isNull);
    expect(items.last.items, ['Left']);
    final own = ReportDocument.fromJson(doc(masked: false))!;
    expect(own.files.first.name, 'zeyad tarek echo.pdf');
    expect(own.sharedSections.single.items.first.items, [
      'zeyad tarek echo.pdf',
    ]);
  });

  testWidgets('labs say when only the last 5 dates show, and open them all', (
    tester,
  ) async {
    final dates = [for (var i = 1; i <= 7; i++) '2026-12-0$i'];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ReportDocumentView(
              document: ReportDocument(
                scope: ReportScope.file,
                lang: ReportLang.en,
                labDates: dates,
                labs: [
                  ReportLabRow(
                    label: 'Potassium',
                    values: {
                      for (final d in dates) d: (value: '4', flag: null),
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Last 5 of 7 dates'), findsOneWidget);
    expect(find.text('1 Dec'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('report-labs-all')));
    await tester.pumpAndSettle();
    expect(find.text('1 Dec'), findsOneWidget);
    expect(find.text('7 Dec'), findsOneWidget);
  });

  testWidgets('vital signs have their own table, and nothing is cut', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(700, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const days = ['2026-12-01', '2026-12-02', '2026-12-03'];
    ReportLabRow row(String label, {bool vital = false}) => ReportLabRow(
          label: label,
          isVital: vital,
          values: {for (final d in days) d: (value: '96', flag: 'high')},
        );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ReportDocumentView(
              document: ReportDocument(
                scope: ReportScope.file,
                lang: ReportLang.en,
                labDates: days,
                labs: [row('Heart rate', vital: true), row('Potassium')],
              ),
            ),
          ),
        ),
      ),
    );

    Finder inPanel(String key, String text) => find.descendant(
          of: find.byKey(ValueKey(key)),
          matching: find.text(text),
        );
    expect(inPanel('report-vitals', 'Heart rate'), findsOneWidget);
    expect(inPanel('report-labs', 'Potassium'), findsOneWidget);
    expect(inPanel('report-labs', 'Heart rate'), findsNothing);
    final panel = tester.getRect(find.byKey(const ValueKey('report-labs')));
    for (final e in find.text('96 high').evaluate()) {
      expect(tester.getRect(find.byWidget(e.widget)).right,
          lessThanOrEqualTo(panel.right));
    }
  });

  test('medicines read the words of the route and frequency', () {
    final m = PatientReport.fromResponse(_fixture()).document!.medicines.first;
    expect(m.route, 'Oral');
    expect(m.frequency, 'Daily');
  });

  test('document view words follow the report language', () {
    final d = PatientReport.fromResponse(_fixture()).document!;
    expect(d.lang, ReportLang.en);
    expect(
        const ReportDocumentView(
                document: ReportDocument(
                    scope: ReportScope.file, lang: ReportLang.ar))
            .document
            .lang,
        ReportLang.ar);
  });
}
