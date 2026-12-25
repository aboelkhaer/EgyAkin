import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/domain/patient_calculations.dart';
import 'package:egy_akin/features/v4_labs/data/lab_trends_api.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_labs/domain/lab_table.dart';
import 'package:egy_akin/features/v4_labs/domain/lab_trends.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart'
    show Observation;
import 'package:egy_akin/features/v4_labs/presentation/lab_trend_chart.dart';
import 'package:egy_akin/features/v4_labs/presentation/lab_trends_cubit.dart';
import 'package:egy_akin/features/v4_labs/presentation/lab_trends_view.dart';
import 'package:flutter_test/flutter_test.dart';

import '../own_order.dart';

Map<String, dynamic> _creatinine({bool empty = false, bool noDates = false}) =>
    {
      'value': true,
      'data': {
        'question_id': 71,
        'code': 'creatinine',
        'label': 'Creatinine',
        'unit': 'mg/dL',
        'unit_choices': ['mg/dL', 'µmol/L'],
        'ref_min': 0.6,
        'ref_max': 1.2,
        'undated': [
          if (noDates) ...[
            {'value': 3.4, 'out_of_range': 'high', 'moment': null},
            {'value': 1.9, 'out_of_range': 'high', 'moment': 'discharge'},
          ],
        ],
        'points': [
          if (!noDates) ...[
            {
              'value': 2.3,
              'date': '2026-12-03',
              'observed_at': '2026-12-03T08:00:00Z',
              'out_of_range': 'high',
            },
            {
              'value': 0.9,
              'date': '2026-11-01',
              'observed_at': null,
              'out_of_range': null,
            },
            {'value': 1.4, 'date': '2026-11-20', 'out_of_range': 'high'},
          ],
        ],
        'empty': empty,
        'chart_url': 'https://example.test/c.svg',
        'shaded': [
          {'from': '2026-11-19', 'to': '2026-12-05', 'label': 'AKI stage 2'},
        ],
      },
    };

Map<String, dynamic> _egfr() => {
  'data': {
    'code': 'egfr',
    'label': 'eGFR',
    'unit': 'mL/min/1.73m²',
    'ref_min': 90,
    'points': [
      {'value': 38, 'date': '2026-06-01', 'out_of_range': 'low'},
      {'value': 35, 'date': '2026-12-01', 'out_of_range': 'low'},
    ],
    'empty': false,
    'bands': [
      {'label': 'G1', 'min': 90, 'max': null},
      {'label': 'G2', 'min': 60, 'max': 90},
      {'label': 'G3a', 'min': 45, 'max': 60},
      {'label': 'G3b', 'min': 30, 'max': 45},
      {'label': 'G4', 'min': 15, 'max': 30},
      {'label': 'G5', 'min': null, 'max': 15},
    ],
    'slope': {'value': -6.04, 'unit': 'mL/min/1.73m²/yr'},
  },
};

class _Api implements LabTrendsApi {
  final calls = <String>[];
  bool failOut = false;
  bool failSeries = false;
  bool failLabs = false;
  bool noDates = false;
  List<Map<String, dynamic>> index = [
    {'code': 'sodium', 'label': 'Sodium', 'unit': 'mmol/L', 'count': 0},
    {
      'code': 'creatinine',
      'label': 'Creatinine',
      'unit': 'mg/dL',
      'count': 3,
      'latest': {'value': 2.3, 'date': '2026-12-03', 'out_of_range': 'high'},
    },
    {'code': 'egfr', 'label': 'eGFR', 'count': 2},
    for (var i = 0; i < 6; i++)
      {'code': 'lab$i', 'label': 'Lab $i', 'count': 2},
  ];

  @override
  Future<List<LabIndexItem>> labs(String patientId) async {
    calls.add('labs');
    if (failLabs) throw Exception('offline');
    return LabIndexItem.listFromResponse({'data': index});
  }

  @override
  Future<List<OutOfRangeLab>> outOfRange(String patientId) async {
    calls.add('out');
    if (failOut) throw Exception('not built yet');
    return OutOfRangeLab.listFromResponse({
      'data': [
        {
          'code': 'egfr',
          'label': 'eGFR',
          'value': 35,
          'unit': 'mL/min/1.73m²',
          'date': '2026-12-01',
          'out_of_range': 'low',
          'ref_min': 90,
          'ref_max': null,
        },
        {'code': 'bad', 'value': 1},
      ],
    });
  }

  @override
  Future<LabSeries> series(
    String patientId,
    String code,
    LabRange range,
  ) async {
    calls.add('series $code ${range.query}');
    if (failSeries) throw Exception('offline');
    final body = code == 'egfr'
        ? _egfr()
        : _creatinine(
            empty: range == LabRange.year && code == 'lab0',
            noDates: noDates,
          );
    return LabSeries.fromResponse(body, code: code);
  }

  @override
  Future<List<PatientCalculation>> calculations(String patientId) async {
    calls.add('calcs');
    return PatientCalculation.listFromResponse({
      'data': [
        {
          'key': 'kfre_4v',
          'name': 'KFRE',
          'status': 'ok',
          'value': 12.4,
          'unit': '%',
          'details': {'risk_2y': 3.1, 'risk_5y': 12.4},
        },
      ],
    });
  }
}

void main() {
  group('models', () {
    test('series: sorted points, flags, shading, chart url ignored', () {
      final s = LabSeries.fromResponse(_creatinine(), code: 'x');
      expect(s.code, 'creatinine');
      expect(s.questionId, '71');
      expect(s.unitChoices, ['mg/dL', 'µmol/L']);
      expect(s.points.map((p) => p.value), [0.9, 1.4, 2.3]);
      expect(s.points.last.outOfRange, OutOfRange.high);
      expect(s.points.last.observedAt, isNotNull);
      expect(s.shaded.single.label, 'AKI stage 2');
      expect(s.hasRange, true);
      expect(
        LabSeries.fromResponse(_creatinine(empty: true), code: 'x').isEmpty,
        true,
      );
      expect(
        () => LabSeries.fromResponse({'data': null}, code: 'x'),
        throwsFormatException,
      );
    });

    test('out of range: the server flag, else the range', () {
      const s = LabSeries(code: 'k', label: 'K', refMin: 3.5, refMax: 5.1);
      LabPoint p(num v, [OutOfRange? f]) =>
          LabPoint(value: v, date: DateTime(2026), outOfRange: f);
      expect(s.outOf(p(3.5)), isNull);
      expect(s.outOf(p(5.1)), isNull);
      expect(s.outOf(p(3.4)), OutOfRange.low);
      expect(s.outOf(p(5.2)), OutOfRange.high);
      expect(s.outOf(p(4, OutOfRange.high)), OutOfRange.high);
    });

    test('eGFR bands and slope', () {
      final s = LabSeries.fromResponse(_egfr(), code: 'egfr');
      expect(s.bands.length, 6);
      expect(s.bands.first.max, isNull);
      expect(s.slope!.value, -6.04);
    });

    test('index: labs with readings first, server order kept', () {
      final labs = LabIndexItem.listFromResponse({
        'data': [
          {'code': 'a', 'count': 0},
          {
            'code': 'b',
            'count': 4,
            'latest': {'value': 1, 'out_of_range': 'low'},
          },
          {'code': 'c', 'count': 2},
          {'label': 'no code'},
        ],
      });
      expect(labs.map((l) => l.code), ['b', 'c', 'a']);
      expect(labs.first.latestOutOfRange, OutOfRange.low);
      expect(labs.first.label, 'b');
    });

    test('index: creatinine and eGFR first, vital signs after the labs', () {
      final items = LabIndexItem.listFromResponse({
        'data': [
          {'code': 'hr', 'label': 'Heart rate', 'group': 'vital', 'count': 9},
          {'code': '98', 'label': 'Albumin', 'group': 'lab', 'count': 2},
          {'code': 'egfr', 'label': 'eGFR', 'group': 'lab', 'count': 2},
          {'code': '71', 'label': 'Creatinine', 'group': 'lab', 'count': 2},
        ],
      });
      expect(items.map((i) => i.code), ['71', 'egfr', '98', 'hr']);
      expect(items.last.isVital, isTrue);
    });

    test('creatinine comes first by its export code too', () {
      // Real servers give every question a code (questions:assign-codes).
      Map<String, dynamic> lab(String code) => {
        'code': code,
        'label': code,
        'group': 'lab',
        'count': 3,
      };
      final items = LabIndexItem.listFromResponse({
        'data': [lab('other_findings'), lab('egfr'), lab('creatinine_readings')],
      });
      expect(items.map((i) => i.code), [
        'creatinine_readings',
        'egfr',
        'other_findings',
      ]);
    });

    test('table: one reading saved twice is one value in its cell', () {
      Observation reading(String id, num value, String at) => Observation(
        id: id,
        questionId: '71',
        value: value,
        observedAt: DateTime.parse(at),
      );
      final table = LabTable.build(const [
        FormQuestion(
          id: '71',
          question: 'Creatinine',
          type: FormQuestionType.repeatable,
        ),
      ], [
        reading('1', 2.9, '2026-12-01T08:00:00'),
        reading('2', 2.9, '2026-12-01T08:00:00'),
        reading('3', 2.9, '2026-12-01T18:00:00'),
      ]);
      expect(table.cells.values.single, hasLength(2));
    });

    test('range text', () {
      expect(rangeText(0.6, 1.2), '0.6–1.2');
      expect(rangeText(90, null), '≥ 90');
      expect(rangeText(null, 5), '≤ 5');
      expect(rangeText(null, null), isNull);
    });

    test('scale never collapses', () {
      LabSeries one(List<(num, String)> pts) => LabSeries(
        code: 'x',
        label: 'X',
        points: [
          for (final (v, d) in pts) LabPoint(value: v, date: DateTime.parse(d)),
        ],
      );
      final single = LabChartScale.of(one([(5, '2026-01-01')]));
      expect(single.oneDate, true);
      expect(single.xOf(DateTime(2026)), 0.5);
      expect(single.yMax > single.yMin, true);
      expect(single.yOf(5), closeTo(0.5, 0.01));

      final flat = LabChartScale.of(
        one([(0, '2026-01-01'), (0, '2026-02-01')]),
      );
      expect(flat.yMax > flat.yMin, true);
      expect(flat.yMin, 0);
      expect(flat.xOf(DateTime(2026, 2)), 1);

      final sameDay = LabChartScale.of(
        one([(1, '2026-01-01'), (3, '2026-01-01')]),
      );
      expect(sameDay.xOf(DateTime(2026)), 0.5);
      expect(sameDay.yOf(1).isNaN, false);
    });
  });

  group('cubit', () {
    test(
      'loads labs, strip, calculations, then the first lab with readings',
      () async {
        final api = _Api();
        final events = <String>[];
        final cubit = LabTrendsCubit(
          api,
          '45',
          track: (e, p) => events.add('$e ${p['code']}'),
        );
        addTearDown(cubit.close);
        await cubit.load();
        final s = cubit.state;
        expect(s.loading, false);
        expect(s.labs.first.code, 'creatinine');
        expect(s.selected, 'creatinine');
        expect(s.outOfRange.single.code, 'egfr');
        expect(s.calculations.single.key, 'kfre_4v');
        expect(s.series?.code, 'creatinine');
        expect(api.calls.last, 'series creatinine 1y');
        expect(events, isEmpty);

        await cubit.select('egfr');
        expect(events, ['lab_trend_opened egfr']);
        expect(cubit.state.series?.code, 'egfr');

        await cubit.setRange(LabRange.all);
        expect(api.calls.last, 'series egfr all');
        expect(cubit.state.range, LabRange.all);

        // Reload keeps the chosen lab and range.
        await cubit.load();
        expect(cubit.state.selected, 'egfr');
        expect(api.calls.last, 'series egfr all');
      },
    );

    test(
      'strip and calculations are optional; series failure is local',
      () async {
        final api = _Api()
          ..failOut = true
          ..failSeries = true;
        final cubit = LabTrendsCubit(api, '45');
        addTearDown(cubit.close);
        await cubit.load();
        expect(cubit.state.failed, false);
        expect(cubit.state.outOfRange, isEmpty);
        expect(cubit.state.seriesFailed, true);
        api.failSeries = false;
        await cubit.retrySeries();
        expect(cubit.state.seriesFailed, false);
        expect(cubit.state.series, isNotNull);
      },
    );

    test('labs failure fails the tab', () async {
      final cubit = LabTrendsCubit(_Api()..failLabs = true, '45');
      addTearDown(cubit.close);
      await cubit.load();
      expect(cubit.state.failed, true);
    });

    test('a slow answer for an older choice is dropped', () async {
      final slow = Completer<LabSeries>();
      final api = _SlowApi(slow);
      final cubit = LabTrendsCubit(api, '45');
      addTearDown(cubit.close);
      final loading = cubit.load(); // creatinine waits on [slow]
      await pumpEventQueue();
      final egfr = cubit.select('egfr');
      slow.complete(LabSeries.fromResponse(_creatinine(), code: 'creatinine'));
      await (egfr, loading).wait;
      expect(cubit.state.series?.code, 'egfr');
    });
  });

  group('screens', () {
    final looks = ValueVariant<(double, bool, bool)>({
      (390, false, false),
      (390, true, true),
      (1280, false, false),
      (1280, true, true),
    });

    Future<LabTrendsCubit> pump(
      WidgetTester tester,
      _Api api, {
      VoidCallback? onAdd,
      VoidCallback? onTable,
    }) async {
      final (width, dark, rtl) = looks.currentValue!;
      final size = Size(width, 2200);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = LabTrendsCubit(api, '45');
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
              builder: (context, c) => Directionality(
                textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                child: c!,
              ),
              home: Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: BlocProvider.value(
                    value: cubit..load(),
                    child: LabTrendsView(
                      wide: width >= 900,
                      onAddReading: onAdd,
                      onTableView: onTable,
                      onCalculators: () {},
                    ),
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

    testWidgets('strip, chips, chart with shading, values, calculations', (
      tester,
    ) async {
      var added = 0, tables = 0;
      await pump(tester, _Api(), onAdd: () => added++, onTable: () => tables++);
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('lab-out-of-range')), findsOneWidget);
      expect(find.byKey(const ValueKey('lab-out-bad')), findsNothing);
      expect(find.byKey(const ValueKey('lab-chip-creatinine')), findsOneWidget);
      // Sodium has no readings: no chip.
      expect(find.byKey(const ValueKey('lab-chip-sodium')), findsNothing);
      expect(find.byKey(const ValueKey('lab-chip-more')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('lab-chart-creatinine')),
        findsOneWidget,
      );
      expect(findDated('Normal 0.6–1.2'), findsOneWidget);
      expect(find.text('AKI stage 2'), findsOneWidget);
      // Newest first, out of range with an arrow and the range.
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('lab-value-0')),
          matching: find.text('2.3 mg/dL'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('lab-values')),
          matching: find.byIcon(Icons.arrow_upward_rounded),
        ),
        findsNWidgets(2),
      );
      expect(find.byKey(const ValueKey('calculations-card')), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('lab-add-reading')));
      await tester.tap(find.byKey(const ValueKey('lab-add-reading')));
      await tester.tap(find.byKey(const ValueKey('lab-table-view')));
      expect((added, tables), (1, 1));
    }, variant: looks);

    testWidgets('strip opens a lab; eGFR bands and slope; range switch', (
      tester,
    ) async {
      final api = _Api();
      await pump(tester, api);
      await tester.tap(find.byKey(const ValueKey('lab-out-egfr')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('lab-chart-egfr')), findsOneWidget);
      expect(find.byKey(const ValueKey('lab-slope')), findsOneWidget);
      expect(find.textContaining('-6 mL/min'), findsOneWidget);
      expect(findDated('Normal ≥ 90'), findsOneWidget);
      await tester.tap(find.text('All'));
      await tester.pumpAndSettle();
      expect(api.calls.last, 'series egfr all');
    }, variant: looks);

    testWidgets('More… lists labs with 2+ readings; empty period message', (
      tester,
    ) async {
      final api = _Api();
      await pump(tester, api);
      await tester.tap(find.byKey(const ValueKey('lab-chip-more')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('lab-more-sheet')), findsOneWidget);
      expect(find.byKey(const ValueKey('lab-more-sodium')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('lab-more-lab0')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('lab-chart-empty')), findsOneWidget);
      expect(find.byKey(const ValueKey('lab-values')), findsNothing);
      // The chosen lab gets a chip even past the first six.
      expect(find.byKey(const ValueKey('lab-chip-lab0')), findsOneWidget);
    }, variant: looks);

    testWidgets('days nobody wrote: said so, and no chart', (tester) async {
      await pump(
        tester,
        _Api()
          ..noDates = true
          ..index = [
            {
              'code': 'creatinine',
              'label': 'Creatinine',
              'unit': 'mg/dL',
              'count': 2,
              'latest': {'value': 1.9, 'date': null, 'out_of_range': 'high'},
            },
          ],
      );
      expect(tester.takeException(), isNull);
      expect(find.byKey(const ValueKey('lab-chart-creatinine')), findsNothing);
      expect(
        find.text(
          'The dates of these readings are unknown, so there is no chart.',
        ),
        findsOneWidget,
      );
      // The one on discharge came last.
      expect(find.text('Date unknown · On discharge'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('lab-value-1')),
          matching: find.text('3.4 mg/dL'),
        ),
        findsOneWidget,
      );
    }, variant: looks);

    testWidgets('no labs: empty card; read-only: no add', (tester) async {
      await pump(tester, _Api()..index = []);
      expect(find.byKey(const ValueKey('lab-trends-empty')), findsOneWidget);
      expect(find.byKey(const ValueKey('lab-add-reading')), findsNothing);
      expect(find.byKey(const ValueKey('calculations-card')), findsOneWidget);
    }, variant: looks);

    testWidgets('failure and retry', (tester) async {
      final api = _Api()..failLabs = true;
      await pump(tester, api);
      expect(find.byKey(const ValueKey('lab-trends-problem')), findsOneWidget);
      api.failLabs = false;
      await tester.tap(find.byKey(const ValueKey('lab-trends-retry')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('lab-chart-creatinine')),
        findsOneWidget,
      );
    }, variant: looks);
  });
}

/// The first series call waits on [first]; the rest answer at once.
class _SlowApi extends _Api {
  _SlowApi(this.first);

  final Completer<LabSeries> first;
  var _n = 0;

  @override
  Future<LabSeries> series(String patientId, String code, LabRange range) {
    if (_n++ == 0) return first.future;
    return super.series(patientId, code, range);
  }
}
