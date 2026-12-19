import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_research/data/my_research_api.dart';
import 'package:egy_akin/features/v4_research/data/research_api.dart';
import 'package:egy_akin/features/v4_research/presentation/answer_history_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

/// Laravel P5-L2 contract fixtures (copied from EGYAKINAPP).
dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

void main() {
  test('answer history: oldest first, state, hidden rows', () {
    final h = AnswerRevision.listFromResponse(
      _c('patient-answer-history.json'),
    );
    expect(h.map((r) => r.source), [
      'manual',
      'ai_draft',
      'query_fix',
      'carried',
    ]);
    expect(h[1].hidden, isTrue);
    expect(h[1].value, isNull);
    expect(h[1].state, isNull);
    expect(h[2].value, 'Furosemide, Spironolactone');
    expect(h[3].value, isNull);
    expect(h[3].state, 'unknown');
    expect(h[0].who, 'Mona Fathy');
  });

  test('research export and its sections', () {
    final r = SpssExportResult.fromResponse(_c('research-export.json'));
    expect([r.cases, r.variables], [47, 186]);
    expect(r.datasetId, '12');
    expect(r.version, 3);
    expect(r.label, 'D12 v3');
    expect(r.sha256, hasLength(64));
    expect(r.fileUrl, startsWith('https://'));

    final d = _c('research-export-sections.json') as Map;
    final sections = (d['data']['sections'] as List)
        .map(ExportSection.fromJson)
        .whereType<ExportSection>()
        .toList();
    expect(sections.map((s) => s.id), ['1', '2', '4']);
    expect(sections.last.nameAr, isNull);
  });

  testWidgets('history sheet: newest on top, state shown', (tester) async {
    tester.view.physicalSize = const Size(390, 1400);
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
              child: Scaffold(
                body: AnswerHistorySheet(
                  question: 'Diuretics',
                  load: () async => AnswerRevision.listFromResponse(
                    _c('patient-answer-history.json'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final unknown = tester.getTopLeft(find.text('Unknown')).dy;
    final first = tester.getTopLeft(find.text('Yes')).dy;
    expect(unknown, lessThan(first));
    expect(find.text('Value hidden'), findsOneWidget);
  });
}
