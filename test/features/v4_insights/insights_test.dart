import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_completeness/domain/completeness.dart';
import 'package:egy_akin/features/v4_completeness/presentation/pages/review_screen.dart';
import 'package:egy_akin/features/v4_insights/data/insights_api.dart';
import 'package:egy_akin/features/v4_insights/presentation/insights_cubit.dart';
import 'package:egy_akin/features/v4_insights/presentation/insights_widgets.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

Map<String, dynamic> _fixture() =>
    jsonDecode(File('test/fixtures/api/v4/insights.json').readAsStringSync())
        as Map<String, dynamic>;

class _Api implements InsightsApi {
  int loads = 0;
  bool fail = false;
  bool dismissFails = false;
  final dismissed = <String>[];

  @override
  Future<InsightList> insights(
    String patientId, {
    String? episodeId,
    String? sectionId,
  }) async {
    loads++;
    if (fail) throw const PatientApiException(PatientApiFailure.offline);
    return InsightList.fromResponse(_fixture());
  }

  final restored = <String>[];

  @override
  Future<void> dismiss(
    String patientId,
    String rule,
    InsightDismissReason reason, {
    String? note,
    String? episodeId,
  }) async {
    if (dismissFails) {
      throw const PatientApiException(PatientApiFailure.offline);
    }
    dismissed.add('$rule|${reason.value}|${note ?? ''}|$episodeId');
  }

  @override
  Future<void> restore(
    String patientId,
    String rule, {
    String? episodeId,
  }) async => restored.add('$rule|$episodeId');
}

/// Opens a folded alert.
Future<void> unfold(WidgetTester tester, String rule) async {
  final toggle = find.byKey(ValueKey('insight-toggle-$rule'));
  await tester.ensureVisible(toggle);
  await tester.tap(toggle);
  await tester.pumpAndSettle();
}

void main() {
  test('insights parse the rule, version, reference and footer', () {
    final list = InsightList.fromResponse(_fixture());
    expect(list.footer, 'EgyAkin suggests; the doctor decides.');
    expect(list.items, hasLength(3));
    final first = list.items.first;
    expect(first.rule, 'aki_nephrotoxic_review');
    expect(first.ruleId, '12');
    expect(first.version, '3');
    expect(first.sectionId, '31');
    expect(first.questionIds, ['q-nsaid']);
    expect(first.hasReference, isTrue);
    expect(first.isInfo, isFalse);
    expect(list.items[1].isInfo, isTrue);
    expect(list.items[1].hasReference, isFalse);
    // A rule known only by its id still dismisses.
    expect(ReviewWarning.fromJson({'message': 'x', 'rule_id': 9})?.rule, '9');
  });

  test(
    'cubit: loads once, quiet on failure, dismiss hides and tracks',
    () async {
      final api = _Api()..fail = true;
      final events = <(String, Map<String, Object>)>[];
      final cubit = InsightsCubit(
        api,
        '45',
        track: (e, p) => events.add((e, p)),
      );
      await cubit.load('7');
      expect(cubit.state.byEpisode, isEmpty);
      api.fail = false;
      await cubit.load('7');
      await cubit.load('7');
      expect(api.loads, 2);
      expect(cubit.state.forSection('7', '31'), hasLength(2));

      final first = cubit.state.forSection('7', '31').first;
      cubit.shown('7', first);
      cubit.shown('7', first);
      expect(events.where((e) => e.$1 == 'insight_shown'), hasLength(1));

      api.dismissFails = true;
      expect(
        await cubit.dismiss('7', first, InsightDismissReason.alreadyDone),
        isFalse,
      );
      expect(cubit.state.forSection('7', '31'), hasLength(2));
      api.dismissFails = false;
      expect(
        await cubit.dismiss(
          '7',
          first,
          InsightDismissReason.ruleLooksWrong,
          note: 'Old rule',
        ),
        isTrue,
      );
      expect(api.dismissed, [
        'aki_nephrotoxic_review|rule_looks_wrong|Old rule|7',
      ]);
      expect(cubit.state.forSection('7', '31'), hasLength(1));
      expect(events.last.$1, 'insight_dismissed');
    expect(events.last.$2, {
      'rule': 'aki_nephrotoxic_review',
      'reason': 'rule_looks_wrong',
    });

      expect(await cubit.restore('7', first), isTrue);
      expect(api.restored, ['aki_nephrotoxic_review|7']);
      expect(cubit.state.forSection('7', '31'), hasLength(2));
      await cubit.close();
    },
  );

  testWidgets('strip: severity, go to field, reference, dismiss', (
    tester,
  ) async {
    final api = _Api();
    final events = <String>[];
    final cubit = InsightsCubit(api, '45', track: (e, _) => events.add(e));
    final focused = <String>[];
    await pumpDesktop(
      tester,
      NewLookTheme(
        isDark: false,
        child: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: SingleChildScrollView(
              child: InsightsStrip(
                episodeId: '7',
                sectionId: '31',
                onGoToField: focused.add,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('insights-strip-31')), findsOneWidget);
    expect(find.text('Insights · 2'), findsOneWidget);
    expect(find.text('Dialysis started: record the access.'), findsNothing);
    expect(find.text('EgyAkin suggests; the doctor decides.'), findsOneWidget);
    final c = tester.element(find.byType(InsightsStrip)).nl;
    Color? fill(String rule) => tester
        .widget<Material>(find.byKey(ValueKey('insight-$rule')))
        .color;
    expect(fill('aki_nephrotoxic_review'), c.warningFill);
    expect(fill('ckd_urine_acr'), c.infoFill);
    expect(events.where((e) => e == 'insight_shown'), hasLength(2));

    // Only a critical one is open from the start.
    expect(
      find.byKey(const ValueKey('insight-go-aki_nephrotoxic_review')),
      findsNothing,
    );
    await unfold(tester, 'aki_nephrotoxic_review');
    await tester.tap(
      find.byKey(const ValueKey('insight-go-aki_nephrotoxic_review')),
    );
    expect(focused, ['q-nsaid']);
    expect(events, contains('insight_go_to_field'));
    expect(
      find.byKey(const ValueKey('insight-go-ckd_urine_acr')),
      findsNothing,
    );

    await tester.tap(
      find.byKey(const ValueKey('insight-reference-aki_nephrotoxic_review')),
    );
    await tester.pumpAndSettle();
    expect(find.text('KDIGO AKI guideline 2012, 3.1'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('insight-dismiss-aki_nephrotoxic_review')),
    );
    await tester.pumpAndSettle();
    final send = find.byKey(const ValueKey('insight-dismiss-send'));
    expect(tester.widget<NLPrimaryButton>(send).onPressed, isNull);
    await tester.tap(find.byKey(const ValueKey('insight-reason-other')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('insight-note')),
        matching: find.byType(TextField),
      ),
      'Patient stopped it',
    );
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(api.dismissed, [
      'aki_nephrotoxic_review|other|Patient stopped it|7',
    ]);
    expect(find.text('Insights · 1'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await cubit.close();
  }, variant: desktopWidths);

  testWidgets('strip hides when the list fails or the section has none', (
    tester,
  ) async {
    final cubit = InsightsCubit(_Api()..fail = true, '45');
    await pumpDesktop(
      tester,
      NewLookTheme(
        isDark: false,
        child: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: const Column(
              children: [
                InsightsStrip(episodeId: '7', sectionId: '31'),
                InsightsStrip(episodeId: '8', sectionId: '99'),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(NLNotice), findsNothing);
    await cubit.close();
  }, variant: desktopWidths);

  testWidgets('Review lists insights with Dismiss and the footer', (
    tester,
  ) async {
    final items = InsightList.fromResponse(_fixture()).items;
    String? went;
    final shown = <String?>[];
    final dismissed = <String>[];
    final restored = <String?>[];
    await pumpDesktop(
      tester,
      ReviewScreen(
        onRestoreInsight: (i) async {
          restored.add(i.rule);
          return true;
        },
        load: () async => CompletenessReport(percent: 80, insights: items),
        onGoToField: (s, q) => went = '$s/$q',
        onSubmit: ({required withMissing}) async {},
        onInsightShown: (i) => shown.add(i.rule),
        onDismissInsight: (i, reason, note) async {
          dismissed.add('${i.rule}|${reason.value}');
          return true;
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(shown, hasLength(3));
    expect(
      find.byKey(const ValueKey('review-insights-footer')),
      findsOneWidget,
    );
    await unfold(tester, 'dialysis_access');
    await tester.ensureVisible(
      find.byKey(const ValueKey('insight-go-dialysis_access')),
    );
    await tester.tap(find.byKey(const ValueKey('insight-go-dialysis_access')));
    expect(went, '40/q-access');

    final dismiss = find.byKey(const ValueKey('insight-dismiss-ckd_urine_acr'));
    await unfold(tester, 'ckd_urine_acr');
    await tester.ensureVisible(dismiss);
    await tester.tap(dismiss);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('insight-reason-already_done')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('insight-dismiss-send')));
    await tester.pumpAndSettle();
    expect(dismissed, ['ckd_urine_acr|already_done']);
    expect(find.text('No urine ACR in the last 12 months.'), findsNothing);
    expect(find.byKey(const ValueKey('review-insight-1')), findsOneWidget);
    // What was dismissed stays in reach, with its reason and Undo.
    final hidden = find.byKey(const ValueKey('dismissed-alerts-toggle'));
    await tester.ensureVisible(hidden);
    await tester.tap(hidden);
    await tester.pumpAndSettle();
    expect(find.text('No urine ACR in the last 12 months.'), findsOneWidget);
    final undo = find.byKey(const ValueKey('dismissed-undo-ckd_urine_acr'));
    await tester.ensureVisible(undo);
    await tester.tap(undo);
    await tester.pumpAndSettle();
    expect(restored, ['ckd_urine_acr']);
    expect(find.byKey(const ValueKey('dismissed-alerts')), findsNothing);
    expect(find.text('No urine ACR in the last 12 months.'), findsOneWidget);
  }, variant: desktopWidths);
}
