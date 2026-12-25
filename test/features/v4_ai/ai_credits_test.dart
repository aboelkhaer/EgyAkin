import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_ai/data/ai_api.dart';
import 'package:egy_akin/features/v4_ai/presentation/ai_credits_widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

dynamic _f(String name) =>
    jsonDecode(File('test/fixtures/api/v4/$name').readAsStringSync());

class _Api implements AiApi {
  @override
  Future<AiCredits> credits() async =>
      AiCredits.fromResponse(_f('ai-credits.json'));

  @override
  Future<AiConsultation> consult(String patientId, {String? question}) async =>
      AiConsultation.fromResponse(_f('contract/ai-consultation.json'));
}

Future<void> _pump(WidgetTester tester, Widget child) async {
  await pumpDesktop(tester, NewLookTheme(child: Scaffold(body: child)));
  await tester.pumpAndSettle();
}

void main() {
  test('credits, refusals and the consultation parse (AI-B1, AI-C2)', () {
    final credits = AiCredits.fromResponse(_f('ai-credits.json'));
    expect(credits.balance, 11);
    expect(credits.allowance, 10);
    expect(credits.monthlyCredits, 9);
    expect(credits.perCompleteCase, 1);
    expect(credits.paused, isFalse);
    expect(credits.feature('case_consultation')!.costNow, 1);
    // Free uses left today cost nothing.
    expect(credits.feature('case_entry')!.costNow, 0);
    expect(credits.ledger.first.reason, 'admin_grant');

    final noCredits = AiRefusal.fromBody(_f('ai-refusal-no-credits.json'))!;
    expect(noCredits.code, AiRefusal.noCredits);
    final cap = AiRefusal.fromBody(_f('ai-refusal-daily-cap.json'))!;
    expect(cap.code, AiRefusal.dailyCap);
    expect(cap.limit, 2);
    expect(cap.feature, 'section_entry');
    expect(
      AiRefusal.fromBody(_f('ai-refusal-paused.json'))!.code,
      AiRefusal.paused,
    );
    expect(AiRefusal.fromBody({'value': false, 'message': 'x'}), isNull);

    final answer = AiConsultation.fromResponse(
      _f('contract/ai-consultation.json'),
    );
    expect(answer.cached, isFalse);
    expect(answer.asked, 'Is a biopsy worth it now?');
    expect(answer.sections.map((s) => s.key), [
      AiSection.answer,
      ...AiSection.keys,
    ]);

    // History keeps only the text: the same sections come back.
    final parsed = AiSection.parseText(
      '${_f('contract/ai-consultation.json')['response']}',
    )!;
    expect(parsed.map((s) => s.body), answer.sections.map((s) => s.body));
    // A v3 answer stays plain text.
    expect(
      AiSection.parseText('## Opinion\nLooks like pre-renal AKI.'),
      isNull,
    );
  });

  testWidgets('each refusal is a warning or info line, never danger', (
    tester,
  ) async {
    for (final (file, kind) in [
      ('ai-refusal-no-credits.json', NLNoticeKind.info),
      ('ai-refusal-daily-cap.json', NLNoticeKind.warning),
      ('ai-refusal-paused.json', NLNoticeKind.warning),
    ]) {
      final body = _f(file) as Map;
      final refusal = AiRefusal.fromBody(body)!;
      await _pump(tester, AiRefusalNotice(refusal: refusal));
      final notice = tester.widget<NLNotice>(find.byType(NLNotice));
      expect(notice.kind, kind);
      expect(find.text('${body['message']}'), findsOneWidget);
    }
    // No server message: our own line, still saying manual entry works.
    await _pump(
      tester,
      const AiRefusalNotice(
        refusal: AiRefusal(code: AiRefusal.paused, message: ''),
      ),
    );
    expect(find.textContaining('enter the data by hand'), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('profile row opens the sheet with allowance and history', (
    tester,
  ) async {
    final events = <String, Map<String, Object>>{};
    await _pump(
      tester,
      AiCreditsRow(api: _Api(), track: (e, p) => events[e] = p),
    );
    expect(find.text('AI credits: 11'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ai-credits-row')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ai-credits-sheet')), findsOneWidget);
    expect(find.text('9 / 10'), findsOneWidget);
    expect(find.byKey(const ValueKey('ai-ledger-3')), findsOneWidget);
    expect(events['ai_credits_viewed'], {'balance': 11});
    // Apple 3.1.1: no price or buy button.
    expect(find.textContaining(r'$'), findsNothing);
    expect(find.textContaining('Buy'), findsNothing);
  }, variant: desktopWidths);

  testWidgets('balance card shows the cost; sections show the cached pill', (
    tester,
  ) async {
    final credits = AiCredits.fromResponse(_f('ai-credits.json'));
    final answer = AiConsultation.fromResponse(
      _f('contract/ai-consultation.json'),
    );
    final events = <String, Map<String, Object>>{};
    await _pump(
      tester,
      Column(
        children: [
          AiBalanceCard(credits: credits),
          AiConsultationSections(
            sections: answer.sections,
            cached: true,
            track: (e, p) => events[e] = p,
          ),
        ],
      ),
    );
    expect(find.text('1 credit'), findsOneWidget);
    for (final k in AiSection.keys) {
      expect(find.byKey(ValueKey('ai-section-$k')), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('ai-cached-pill')), findsOneWidget);
    expect(find.byKey(const ValueKey('ai-footer')), findsOneWidget);
    expect(events['ai_consultation_viewed'], {'cached': true});
  }, variant: desktopWidths);
}
