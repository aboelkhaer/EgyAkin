import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/domain/computed_details.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/domain/patient_calculations.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/computed_field.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/widgets/calculations_card.dart';
import 'package:flutter_test/flutter_test.dart';

import '../own_order.dart';

/// P4-L4 computed blocks as the server builds them (track A, 19 Dec).
Map<String, dynamic> _block({
  String status = 'ok',
  String? reason,
  String? message,
  Object? value,
  String? unit,
  String? formula,
  Map<String, dynamic>? details,
  List<Map<String, dynamic>> missing = const [],
}) => {
  'status': status,
  'reason': reason,
  'message': message,
  'value': value,
  'unit': unit,
  'formula': formula,
  'version': '1',
  'input_date': status == 'ok' ? '2026-12-03' : null,
  'inputs': const [],
  'details': details,
  'reference': null,
  'missing_inputs': missing,
};

void main() {
  test('leaves out what has no place in the file', () {
    Map<String, dynamic> row(String key, [Map<String, Object?> more = const {}]) =>
        {..._block(status: 'missing', reason: 'missing_inputs'), 'key': key, 'name': key, ...more};
    final list = PatientCalculation.listFromResponse({
      'data': [
        row('ktv', {'applies': false}),
        row('aki_stage', {'applies': true}),
        // An older server does not say.
        row('egfr'),
      ],
    });
    expect([for (final c in list) c.key], ['aki_stage', 'egfr']);
  });

  group('details', () {
    test('KFRE 2- and 5-year risk in percent', () {
      expect(computedDetails({'risk_2y': 3.14, 'risk_5y': 9.8}), const [
        ComputedDetail('2-year risk', '3.1%'),
        ComputedDetail('5-year risk', '9.8%'),
      ]);
    });

    test('AKI baseline, method, peak, ratio and KRT', () {
      final lines = computedDetails({
        'baseline': 1.0,
        'baseline_method': 'lowest_in_episode',
        'peak': 2.35,
        'peak_date': '2026-12-03',
        'ratio': 2.35,
        'krt': true,
      });
      expect(lines, const [
        ComputedDetail('Baseline creatinine', '1'),
        ComputedDetail('Baseline from', 'Lowest in episode', translate: true),
        ComputedDetail('Peak creatinine', '2.35 · 3 Dec 2026'),
        ComputedDetail('Ratio to baseline', '×2.4'),
        ComputedDetail('Dialysis (KRT)', 'Yes', translate: true),
      ]);
      expect(akiBaselineMethodLabel('basal_question'), 'Basal creatinine');
      expect(akiBaselineMethodLabel('other_way'), 'other way');
    });

    test('Cockcroft–Gault weight used and its date', () {
      expect(
        computedDetails({'weight': 70, 'weight_date': '2026-11-30'}),
        const [ComputedDetail('Weight used', '70 kg · 30 Nov 2026')],
      );
    });

    test('the method by its published name, never the server key', () {
      expect(calculationMethod('aki_stage_kdigo_cr'), 'KDIGO');
      expect(calculationMethod('egfr_cr_2021'), 'CKD-EPI 2021');
      expect(calculationMethod('CKD-EPI 2021'), 'CKD-EPI 2021');
      expect(calculationMethod('some_new_key'), isNull);
      expect(calculationMethod(null), isNull);
    });

    test('nothing known, nothing shown', () {
      expect(computedDetails(null), isEmpty);
      expect(computedDetails({'other': 1}), isEmpty);
      expect(formatComputedNumber(20.0), '20');
      expect(formatComputedNumber(2.50), '2.5');
    });
  });

  group('models', () {
    test('message, details and pending review are read', () {
      final pending = ComputedValue.fromJson(
        _block(
          status: 'not_calculable',
          reason: 'pending_review',
          message: 'Waiting for medical review.',
        ),
      )!;
      expect(pending.calculable, false);
      expect(pending.pendingReview, true);
      expect(pending.message, 'Waiting for medical review.');

      final kfre = ComputedValue.fromJson(
        _block(
          value: 12.4,
          unit: '%',
          formula: 'kfre_4v',
          details: {'risk_2y': 3.1, 'risk_5y': 12.4},
        ),
      )!;
      expect(kfre.calculable, true);
      expect(kfre.details.length, 2);
      expect(
        kfre.detailLines.first,
        const ComputedDetail('2-year risk', '3.1%'),
      );
    });

    test('calculations list keeps order, drops pending review', () {
      final list = PatientCalculation.listFromResponse({
        'value': true,
        'data': [
          {
            'key': 'egfr_cr_2021',
            'name': 'eGFR (CKD-EPI 2021)',
            'name_ar': 'معدل الترشيح',
            'question_id': 700,
            'section_id': 9,
            ..._block(value: 42, unit: 'mL/min/1.73m²'),
          },
          {
            'key': 'kfre_4v',
            'name': 'KFRE',
            ..._block(status: 'not_calculable', reason: 'pending_review'),
          },
          {'name': 'no key'},
        ],
      });
      expect(list.map((c) => c.key), ['egfr_cr_2021']);
      final egfr = list.single;
      expect(egfr.questionId, '700');
      expect(egfr.sectionId, '9');
      expect(egfr.nameFor('ar'), 'معدل الترشيح');
      expect(egfr.nameFor('en'), 'eGFR (CKD-EPI 2021)');
      final q = egfr.asQuestion('en');
      expect(q.isComputed, true);
      expect(q.computed!.value, '42');
      expect(PatientCalculation.listFromResponse({'data': null}), isEmpty);
    });
  });

  group('screens', () {
    final looks = ValueVariant<(double, bool, bool)>({
      (390, false, false),
      (390, true, true),
      (1280, false, false),
    });

    Future<void> pump(WidgetTester tester, Widget child) async {
      final (width, dark, rtl) = looks.currentValue!;
      final size = Size(width, 1600);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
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
                  child: child,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    FormQuestion question(int id, String text, Map<String, dynamic> block) =>
        FormQuestion.fromJson({
          'id': id,
          'question': text,
          'type': 'computed',
          'computed': block,
        })!;

    testWidgets('server message for pending review, no episode, adults', (
      tester,
    ) async {
      await pump(
        tester,
        ComputedField(
          question: question(
            601,
            'KFRE',
            _block(
              status: 'not_calculable',
              reason: 'pending_review',
              message: 'Waiting for medical review.',
            ),
          ),
        ),
      );
      expect(
        find.byKey(const ValueKey('computed-message-601')),
        findsOneWidget,
      );
      expect(find.text('Waiting for medical review.'), findsOneWidget);

      // No server message: the app's own line for pending review.
      await pump(
        tester,
        ComputedField(
          question: question(
            602,
            'KFRE',
            _block(status: 'not_calculable', reason: 'pending_review'),
          ),
        ),
      );
      expect(find.text('Waiting for medical review.'), findsOneWidget);

      await pump(
        tester,
        ComputedField(
          question: question(
            603,
            'URR',
            _block(
              status: 'not_calculable',
              reason: 'no_episode',
              message: 'Needs a HD episode.',
            ),
          ),
        ),
      );
      expect(find.text('Needs a HD episode.'), findsOneWidget);
    }, variant: looks);

    testWidgets('missing inputs keep their own lines, not the message', (
      tester,
    ) async {
      await pump(
        tester,
        ComputedField(
          question: question(
            604,
            'CrCl',
            _block(
              status: 'not_calculable',
              reason: 'missing_inputs',
              message: 'Missing: Weight',
              missing: [
                {
                  'question_id': 12,
                  'code': 'weight',
                  'label': 'Weight',
                  'section_id': 3,
                },
              ],
            ),
          ),
          onGoToField: (_) {},
        ),
      );
      expect(find.text('Needs Weight'), findsOneWidget);
      expect(find.text('Missing: Weight'), findsNothing);
    }, variant: looks);

    testWidgets('details under the value and in the info sheet', (
      tester,
    ) async {
      await pump(
        tester,
        ComputedField(
          question: question(
            605,
            'AKI stage',
            _block(
              value: '2',
              formula: 'aki_stage_kdigo_cr',
              details: {
                'baseline': 1.0,
                'baseline_method': 'lowest_in_episode',
                'peak': 2.3,
                'peak_date': '2026-12-03',
                'ratio': 2.3,
                'krt': false,
              },
            ),
          ),
        ),
      );
      expect(
        find.byKey(const ValueKey('computed-details-605')),
        findsOneWidget,
      );
      expect(
        findDated('Peak creatinine: 2.3 · 3 Dec 2026'),
        findsOneWidget,
      );
      expect(find.text('Baseline from: Lowest in episode'), findsOneWidget);
      expect(find.textContaining('Dialysis (KRT)'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('computed-value-605')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('computed-info-605')), findsOneWidget);
      expect(find.text('Ratio to baseline'), findsOneWidget);
    }, variant: looks);

    testWidgets('calculations card: values, go to field, calculators', (
      tester,
    ) async {
      MissingInput? went;
      var calculators = 0;
      final list = PatientCalculation.listFromResponse({
        'data': [
          {
            'key': 'kfre_4v',
            'name': 'KFRE',
            ..._block(
              value: 12.4,
              unit: '%',
              details: {'risk_2y': 3.1, 'risk_5y': 12.4},
            ),
          },
          {
            'key': 'crcl_cg',
            'name': 'CrCl (Cockcroft–Gault)',
            ..._block(
              status: 'not_calculable',
              reason: 'missing_inputs',
              missing: [
                {
                  'question_id': 12,
                  'code': 'weight',
                  'label': 'Weight',
                  'section_id': 3,
                },
              ],
            ),
          },
        ],
      });
      await pump(
        tester,
        CalculationsCard(
          calculations: list,
          onGoToField: (m) => went = m,
          onCalculators: () => calculators++,
        ),
      );
      expect(find.text('KFRE'), findsOneWidget);
      expect(find.text('12.4 %'), findsOneWidget);
      expect(findDated('2-year risk: 3.1%'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('computed-go-crcl_cg-12')));
      expect(went?.code, 'weight');
      await tester.tap(find.text('Calculators'));
      expect(calculators, 1);

      await pump(tester, const CalculationsCard(calculations: []));
      expect(find.byKey(const ValueKey('calculations-card')), findsNothing);
    }, variant: looks);

    testWidgets('what cannot be calculated yet folds under the values', (
      tester,
    ) async {
      final list = PatientCalculation.listFromResponse({
        'data': [
          {
            'key': 'aki_stage_kdigo_cr',
            'name': 'AKI stage',
            ..._block(value: 2, formula: 'aki_stage_kdigo_cr'),
          },
          for (final (key, id) in [('tsat', 12), ('fena', 13)])
            {
              'key': key,
              'name': key,
              ..._block(
                status: 'not_calculable',
                reason: 'missing_inputs',
                missing: [
                  {'question_id': id, 'label': 'Field $id', 'section_id': null},
                ],
              ),
            },
        ],
      });
      MissingInput? went;
      await pump(
        tester,
        CalculationsCard(calculations: list, onGoToField: (m) => went = m),
      );
      expect(find.text('AKI stage'), findsOneWidget);
      expect(find.textContaining('aki_stage'), findsNothing);
      expect(find.byKey(const ValueKey('calculation-tsat')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('calculations-waiting')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('computed-go-fena-13')));
      // The server leaves the section out: the question is enough.
      expect(went?.questionId, '13');
      expect(went?.sectionId, isNull);
    }, variant: looks);
  });
}
