import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/agreements/agreements.dart';
import 'package:egy_akin/features/v4_ai_entry/data/ai_draft_api.dart';
import 'package:egy_akin/features/v4_ai_entry/presentation/add_data_sheet.dart';
import 'package:egy_akin/features/v4_ai_entry/presentation/ai_entry_flow.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../community_moderation/moderation_harness.dart';

final _agree = find.byKey(const ValueKey('agreement-agree'));
final _notNow = find.byKey(const ValueKey('agreement-not-now'));

class _NoCalls implements AiDraftApi {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late SharedPreferences prefs;

  Future<void> signIn(int id) =>
      prefs.setString(AppLocalStrings.doctorData, jsonEncode({'id': id}));

  setUp(() async {
    Agreements.assumeAgreed = false;
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    sl.registerSingleton<AppPreferences>(AppPreferences(prefs));
    await signIn(7);
  });
  tearDown(() async {
    Agreements.assumeAgreed = true;
    await sl.reset();
  });

  final answers = <bool>[];
  Future<void> pump(WidgetTester tester, Agreement agreement) async {
    answers.clear();
    await pumpPhone(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async =>
                answers.add(await Agreements.ensure(context, agreement)),
            child: const Text('open'),
          ),
        ),
      ),
    );
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('AI: names OpenAI, asks once per doctor, "Not now" is a no', (
    tester,
  ) async {
    await pump(tester, Agreement.ai);
    await open(tester);
    expect(find.textContaining('OpenAI'), findsOneWidget);
    expect(find.text(AppStrings.aiConsentAsTheyAre), findsOneWidget);
    await tester.ensureVisible(_notNow);
    await tester.tap(_notNow);
    await tester.pumpAndSettle();
    expect(answers, [false]);

    // Closing the sheet is a no too.
    await open(tester);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(answers, [false, false]);

    await open(tester);
    await tester.ensureVisible(_agree);
    await tester.tap(_agree);
    await tester.pumpAndSettle();
    await open(tester);
    expect(_agree, findsNothing);
    expect(answers, [false, false, true, true]);

    // The next account on this device is asked for itself.
    await signIn(8);
    await open(tester);
    expect(_agree, findsOneWidget);
  });

  testWidgets('a yes to AI is not a yes to the community rules', (
    tester,
  ) async {
    await Agreements.save(Agreement.ai);
    expect(await Agreements.has(Agreement.ai), isTrue);
    await pump(tester, Agreement.communityRules);
    await open(tester);
    expect(find.text(AppStrings.communityRules), findsOneWidget);
    expect(find.text(AppStrings.communityRuleAbuse), findsOneWidget);
  });

  testWidgets('Add data opens only after the yes', (tester) async {
    final entry = AiEntry(api: _NoCalls(), patientId: '45');
    await pumpPhone(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => entry.addData(context),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await open(tester);
    expect(find.byType(AddDataSheet), findsNothing);
    await tester.ensureVisible(_notNow);
    await tester.tap(_notNow);
    await tester.pumpAndSettle();
    expect(find.byType(AddDataSheet), findsNothing);
    await open(tester);
    await tester.ensureVisible(_agree);
    await tester.tap(_agree);
    await tester.pumpAndSettle();
    expect(find.byType(AddDataSheet), findsOneWidget);
    expect(find.text(AppStrings.aiMenuNotice), findsOneWidget);
  });

  test('every text of the sheets has an Arabic translation', () {
    final ar =
        jsonDecode(File('assets/translations/ar.json').readAsStringSync())
            as Map<String, dynamic>;
    for (final key in const [
      AppStrings.aiConsentTitle,
      AppStrings.aiConsentIntro,
      AppStrings.aiConsentSent,
      AppStrings.aiConsentAsTheyAre,
      AppStrings.aiConsentAskAi,
      AppStrings.aiConsentAllowed,
      AppStrings.aiMenuNotice,
      AppStrings.aiCardHint,
      AppStrings.communityRules,
      AppStrings.communityRulesIntro,
      AppStrings.communityRulePatients,
      AppStrings.communityRuleAbuse,
      AppStrings.communityRuleFalse,
      AppStrings.communityRuleReports,
      AppStrings.agreeAndContinue,
      AppStrings.agreementNotNow,
      AppStrings.deleteAccountWarning,
      AppStrings.deleteAccountUnderstood,
      AppStrings.reportMessage,
      AppStrings.reportDoctor,
      AppStrings.reportMessageHint,
    ]) {
      expect(ar[key], isNotNull, reason: key);
      expect(ar[key], isNot(key));
    }
  });
}
