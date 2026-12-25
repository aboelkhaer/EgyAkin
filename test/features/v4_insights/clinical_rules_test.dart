import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_completeness/domain/completeness.dart';
import 'package:egy_akin/features/v4_completeness/presentation/pages/review_screen.dart';
import 'package:egy_akin/features/v4_insights/data/insights_api.dart';
import 'package:egy_akin/features/v4_insights/presentation/insights_cubit.dart';
import 'package:egy_akin/features/v4_insights/presentation/insights_widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

const _reasonNeeded =
    "Choose a reason. This alert can't be dismissed without one.";

InsightList _list() => InsightList.fromResponse(
  jsonDecode(
    File('test/fixtures/api/v4/insights_clinical_rules.json')
        .readAsStringSync(),
  ),
);

ReviewWarning _rule(String key) =>
    _list().items.firstWhere((i) => i.rule == key);

class _Api implements InsightsApi {
  final dismissed = <String>[];

  @override
  Future<InsightList> insights(
    String patientId, {
    String? episodeId,
    String? sectionId,
  }) async => _list();

  @override
  Future<void> dismiss(
    String patientId,
    String rule,
    InsightDismissReason reason, {
    String? note,
    String? episodeId,
  }) async => dismissed.add('$rule|${reason.value}');

  @override
  Future<void> restore(
    String patientId,
    String rule, {
    String? episodeId,
  }) async => dismissed.remove(rule);
}

Future<void> _pump(WidgetTester tester, Widget child) async {
  await pumpDesktop(
    tester,
    NewLookTheme(
      isDark: false,
      child: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
  await tester.pumpAndSettle();
}

/// The level of the alert that shows [message], by its fill.
Color? _fillOf(WidgetTester tester, String message) => tester
    .widget<Material>(
      find
          .ancestor(of: find.text(message), matching: find.byType(Material))
          .first,
    )
    .color;

NewLookColors _c(WidgetTester tester, String message) =>
    tester.element(find.text(message)).nl;

/// Only a critical alert is open from the start.
Future<void> _unfold(WidgetTester tester, String rule) async {
  if (_rule(rule).isCritical) return;
  await tester.tap(find.byKey(ValueKey('insight-toggle-$rule')));
  await tester.pumpAndSettle();
}

double _top(WidgetTester tester, String rule) =>
    tester.getTopLeft(find.byKey(ValueKey('insight-$rule'))).dy;

void main() {
  test('critical goes first, the rest keep the server order', () {
    expect(ReviewWarning.criticalFirst(_list().items).map((i) => i.rule), [
      'potassium_critical',
      'aki_stage_warning',
      'creatinine_unit',
      'future_rule',
      'acr_missing',
    ]);
    expect(_rule('potassium_critical').isCritical, isTrue);
    expect(_rule('creatinine_unit').isDataQuality, isTrue);
    expect(_rule('future_rule').isCritical, isFalse);
    expect(_rule('future_rule').isDataQuality, isFalse);
  });

  test('both languages have the new strings', () {
    for (final lang in ['en', 'ar']) {
      final strings = jsonDecode(
        File('assets/translations/$lang.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      for (final key in ['Critical', 'Data quality', _reasonNeeded]) {
        expect(strings[key], isNotNull, reason: '$lang: $key');
      }
    }
  });

  testWidgets('strip: critical on top in red, data quality neutral, unknown '
      'values as before', (tester) async {
    final cubit = InsightsCubit(_Api(), '45');
    await _pump(
      tester,
      BlocProvider.value(
        value: cubit,
        child: const InsightsStrip(episodeId: '7', sectionId: '6'),
      ),
    );
    expect(find.text('Insights · 5'), findsOneWidget);
    expect(
      _top(tester, 'potassium_critical'),
      lessThan(_top(tester, 'aki_stage_warning')),
    );
    expect(
      _fillOf(tester, 'Potassium is 6.8 mmol/L. Review now.'),
      _c(tester, 'Potassium is 6.8 mmol/L. Review now.').dangerFill,
    );
    expect(find.text('Critical'), findsOneWidget);
    expect(
      _fillOf(tester, 'Creatinine more than doubled. Review the trend.'),
      _c(tester, 'Creatinine more than doubled. Review the trend.').warningFill,
    );
    expect(
      _fillOf(tester, 'A rule of a later server version.'),
      _c(tester, 'A rule of a later server version.').warningFill,
    );
    expect(
      _fillOf(tester, 'No urine ACR in the last 12 months.'),
      _c(tester, 'No urine ACR in the last 12 months.').infoFill,
    );

    const unit = 'Creatinine looks like it was typed in another unit.';
    expect(_fillOf(tester, unit), _c(tester, unit).segmentTrack);
    expect(find.text('Data quality'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await cubit.close();
  }, variant: desktopWidths);

  testWidgets('a critical data quality rule is still red', (tester) async {
    await _pump(
      tester,
      const InsightTile(
        insight: ReviewWarning(
          message: 'Check this value.',
          ruleKey: 'both',
          severity: 'critical',
          kind: 'data_quality',
        ),
      ),
    );
    expect(_fillOf(tester, 'Check this value.'), _c(tester, 'Check this value.').dangerFill);
    expect(find.text('Data quality'), findsNothing);
  }, variant: desktopWidths);

  for (final (rule, explained) in [
    ('potassium_critical', true),
    ('aki_stage_warning', true),
    ('acr_missing', false),
  ]) {
    testWidgets('dismiss $rule: no reason, no dismissal', (tester) async {
      final sent = <InsightDismissReason>[];
      await _pump(
        tester,
        InsightTile(
          insight: _rule(rule),
          onDismiss: (reason, note) async {
            sent.add(reason);
            return true;
          },
        ),
      );
      await _unfold(tester, rule);
      await tester.tap(find.byKey(ValueKey('insight-dismiss-$rule')));
      await tester.pumpAndSettle();
      expect(
        find.text(_reasonNeeded),
        explained ? findsOneWidget : findsNothing,
      );
      final send = find.byKey(const ValueKey('insight-dismiss-send'));
      expect(tester.widget<NLPrimaryButton>(send).onPressed, isNull);

      await tester.tap(
        find.byKey(const ValueKey('insight-reason-already_done')),
      );
      await tester.pumpAndSettle();
      await tester.tap(send);
      await tester.pumpAndSettle();
      expect(sent, [InsightDismissReason.alreadyDone]);
    }, variant: desktopWidths);
  }

  testWidgets('reference shows its text and opens its link', (tester) async {
    final opened = <String>[];
    await _pump(
      tester,
      InsightTile(insight: _rule('potassium_critical'), openUrl: opened.add),
    );
    await tester.tap(
      find.byKey(const ValueKey('insight-reference-potassium_critical')),
    );
    await tester.pumpAndSettle();
    expect(find.text('KDIGO potassium conference 2020'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('insight-reference-link')));
    expect(opened, ['https://kdigo.org/conferences/potassium/']);
  }, variant: desktopWidths);

  testWidgets('reference without a link shows the text only', (tester) async {
    await _pump(tester, InsightTile(insight: _rule('aki_stage_warning')));
    await _unfold(tester, 'aki_stage_warning');
    await tester.tap(
      find.byKey(const ValueKey('insight-reference-aki_stage_warning')),
    );
    await tester.pumpAndSettle();
    expect(find.text('KDIGO 2012 AKI guideline'), findsOneWidget);
    expect(find.byKey(const ValueKey('insight-reference-link')), findsNothing);
  }, variant: desktopWidths);

  testWidgets('Review: critical insights and warnings come first, in red', (
    tester,
  ) async {
    await pumpDesktop(
      tester,
      ReviewScreen(
        load: () async => CompletenessReport(
          percent: 80,
          warnings: const [
            ReviewWarning(message: 'Two answers differ.', severity: 'review'),
            ReviewWarning(message: 'Answers clash.', severity: 'critical'),
          ],
          insights: _list().items,
        ),
        onGoToField: (_, _) {},
        onSubmit: ({required withMissing}) async {},
      ),
    );
    await tester.pumpAndSettle();
    expect(_fillOf(tester, 'Answers clash.'), _c(tester, 'Answers clash.').dangerFill);
    expect(_fillOf(tester, 'Two answers differ.'), _c(tester, 'Two answers differ.').warningFill);
    expect(
      tester.getTopLeft(find.text('Answers clash.')).dy,
      lessThan(tester.getTopLeft(find.text('Two answers differ.')).dy),
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('review-insight-0')),
        matching: find.byKey(const ValueKey('insight-potassium_critical')),
      ),
      findsOneWidget,
    );
  }, variant: desktopWidths);
}
