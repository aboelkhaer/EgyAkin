import 'package:egy_akin/app/shared/widgets/keyboard_dismisser.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_cases/data/case_models.dart';
import 'package:egy_akin/features/v4_cases/presentation/pages/share_case_page.dart';
import 'package:egy_akin/features/v4_cases/presentation/widgets/case_card_view.dart';
import 'package:flutter_test/flutter_test.dart';

import 'cases_harness.dart';

const _question = 'Creatinine is rising. What would you do next?';

void main() {
  late FakeCasesApi api;
  int? posted;

  setUp(() {
    api = FakeCasesApi();
    posted = null;
  });

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    List<({String id, String name})> episodes = const [(id: '3', name: 'AKI')],
    bool rtl = false,
  }) async {
    await pumpCases(
      tester,
      Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () async => posted = await Navigator.of(context).push(
              MaterialPageRoute<int>(
                builder: (_) => NewLookTheme(
                  child: ShareCasePage(
                    api: api,
                    doctor: doctor,
                    home: home,
                    patientId: '9',
                    episodes: episodes,
                    episodeId: '3',
                  ),
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
      size: size,
      rtl: rtl,
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Future<void> write(WidgetTester tester, String text) async {
    await tester.enterText(byKey('share-text'), text);
    await tester.pumpAndSettle();
  }

  bool enabled(WidgetTester tester, String key) =>
      tester.widget<NLPrimaryButton>(byKey(key)).onPressed != null;

  bool confirmed(WidgetTester tester) =>
      tester.widget<NLCheckbox>(byKey('share-confirm')).value;

  Future<void> confirm(WidgetTester tester) async {
    await tester.ensureVisible(byKey('share-confirm'));
    await tester.pumpAndSettle();
    await tester.tapAt(
      tester.getCenter(
        find
            .descendant(
              of: byKey('share-confirm'),
              matching: find.byType(InkWell),
            )
            .first,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('phone: write, read the whole post, confirm, post', (
    tester,
  ) async {
    await open(tester);
    expect(byKey('share-post'), findsNothing);
    expect(enabled(tester, 'share-case-next'), isFalse);
    await write(tester, 'too short');
    expect(enabled(tester, 'share-case-next'), isFalse);

    await write(tester, '  $_question ');
    await tapKey(tester, 'share-case-next');
    expect(
      find.descendant(
        of: byKey('share-preview'),
        matching: find.textContaining(_question, findRichText: true),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<CaseCardView>(
            find.descendant(
              of: byKey('share-preview'),
              matching: find.byType(CaseCardView),
            ),
          )
          .onLeaveOut,
      isNull,
    );
    // Never ticked in advance.
    expect(confirmed(tester), isFalse);
    expect(enabled(tester, 'share-post'), isFalse);

    await confirm(tester);
    expect(enabled(tester, 'share-post'), isTrue);
    await tapKey(tester, 'share-post');
    expect(posted, 512);
    expect(
      api.calls.last,
      'post 9 {"episode_id":3,"include_outcome":false,"exclude":[]} $_question',
    );
  });

  testWidgets(
    'phone: too short a question says so, and the button goes to it',
    (tester) async {
      await open(tester);
      expect(find.text('Step 1 of 2: Write your question'), findsOneWidget);
      await write(tester, 'test');
      expect(byKey('share-too-short'), findsOneWidget);

      // Down to the button: the drag closes the keyboard, the box is above.
      await tester.dragFrom(const Offset(200, 600), const Offset(0, -300));
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isFalse);
      await tester.ensureVisible(byKey('share-case-next'));
      await tester.pumpAndSettle();
      await tester.tap(byKey('share-case-next'));
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isTrue);
      expect(byKey('share-text').hitTestable(), findsOneWidget);
      expect(byKey('share-preview'), findsNothing);

      await write(tester, _question);
      expect(byKey('share-too-short'), findsNothing);
      await tapKey(tester, 'share-case-next');
      expect(find.text('Step 2 of 2: Read it, then post'), findsOneWidget);
    },
  );

  testWidgets(
    'phone: a tap on the text of the page closes the keyboard',
    (tester) async {
      await pumpCases(
        tester,
        KeyboardDismisser(
          child: NewLookTheme(
            child: ShareCasePage(
              api: api,
              doctor: doctor,
              home: home,
              patientId: '9',
            ),
          ),
        ),
      );
      for (final text in [
        find.textContaining('Do not write names'),
        find.text('Case without patient identity'),
        find.descendant(
          of: find.byType(CaseCardView),
          matching: find.textContaining('Main complaint', findRichText: true),
        ),
        find.text('Show the outcome too'),
      ]) {
        await tester.ensureVisible(byKey('share-text'));
        await tester.tap(byKey('share-text'));
        await tester.pumpAndSettle();
        expect(tester.testTextInput.isVisible, isTrue);
        await tester.ensureVisible(text.first);
        await tester.pumpAndSettle();
        await tester.tap(text.first);
        await tester.pumpAndSettle();
        expect(tester.testTextInput.isVisible, isFalse, reason: '$text');
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  testWidgets('a doctor picked in the question is sent as a mention', (
    tester,
  ) async {
    await open(tester, size: const Size(1200, 900));
    await write(tester, 'Creatinine is rising, what next @Mo');
    final text =
        tester
                .widget<TextField>(
                  find.descendant(
                    of: byKey('share-text'),
                    matching: find.byType(TextField),
                    matchRoot: true,
                  ),
                )
                .controller!
            as HashtagTextEditingController;
    text.insertMention(userId: 71, name: 'Mona Fathy', start: 32);
    await tester.pumpAndSettle();
    await confirm(tester);
    await tapKey(tester, 'share-post');
    expect(api.calls.last, endsWith('Creatinine is rising, what next @[71]'));
  });

  testWidgets('what was changed after confirming must be confirmed again', (
    tester,
  ) async {
    await open(tester, size: const Size(1200, 900));
    await write(tester, _question);
    await confirm(tester);
    expect(confirmed(tester), isTrue);
    await write(tester, '$_question And the dose?');
    expect(confirmed(tester), isFalse);

    await confirm(tester);
    await tapKey(tester, 'share-outcome');
    expect(confirmed(tester), isFalse);
    expect(api.calls.last, contains('"include_outcome":true'));
  });

  testWidgets('leaves a line out and adds it back', (tester) async {
    await open(tester);
    await tapKey(tester, 'leave-out-medication_310');
    expect(api.calls.last, contains('"exclude":["medication_310"]'));
    expect(byKey('add-back-medication_310'), findsOneWidget);
    await tapKey(tester, 'add-back-medication_310');
    expect(api.calls.last, contains('"exclude":[]'));
    expect(byKey('add-back-medication_310'), findsNothing);
    // A rare answer can't be added back.
    expect(byKey('share-rare'), findsOneWidget);
    expect(byKey('add-back-q24'), findsNothing);
  });

  testWidgets('a card that changed meanwhile is shown, not posted', (
    tester,
  ) async {
    final changed = contract('case-card-preview.json');
    (changed['data']['case_card'] as Map)['age_band'] = '50-59';
    final first = api.previews.single;
    api.previews = [first, CaseCardPreview.fromResponse(changed)!];
    await open(tester);
    await write(tester, _question);
    await tapKey(tester, 'share-case-next');
    await confirm(tester);
    await tapKey(tester, 'share-post');
    expect(posted, isNull);
    expect(api.calls.where((c) => c.startsWith('post')), isEmpty);
    expect(byKey('share-card-changed'), findsOneWidget);
    expect(find.textContaining('50-59'), findsOneWidget);
    expect(confirmed(tester), isFalse);

    await confirm(tester);
    await tapKey(tester, 'share-post');
    expect(posted, 512);
  });

  testWidgets('a refused text comes back with the reasons', (tester) async {
    api.postError = httpError(422, contract('case-card-text-refused.json'));
    await open(tester);
    await write(tester, _question);
    await tapKey(tester, 'share-case-next');
    await confirm(tester);
    await tapKey(tester, 'share-post');
    expect(posted, isNull);
    expect(
      tester.widget<TextField>(byKey('share-text')).controller!.text,
      _question,
    );
    expect(find.textContaining('one of their numbers'), findsOneWidget);
    expect(find.textContaining('exact date.'), findsOneWidget);
    await write(tester, '$_question Day 3.');
    expect(find.textContaining('one of their numbers'), findsNothing);
  });

  testWidgets('offline while posting keeps everything', (tester) async {
    api.postError = offline;
    await open(tester);
    await write(tester, _question);
    await tapKey(tester, 'share-case-next');
    await confirm(tester);
    await tapKey(tester, 'share-post');
    expect(find.text('No internet connection'), findsOneWidget);
    expect(enabled(tester, 'share-post'), isTrue);
    api.postError = null;
    await tapKey(tester, 'share-post');
    expect(posted, 512);
  });

  testWidgets('the card that could not be read can be read again', (
    tester,
  ) async {
    api.previewError = httpError(403, contract('case-card-owner-only.json'));
    await open(tester);
    expect(find.textContaining('Only the doctor who owns'), findsOneWidget);
    expect(byKey('share-text'), findsNothing);
    api.previewError = null;
    await tapKey(tester, 'case-retry');
    expect(byKey('share-text'), findsOneWidget);
  });

  testWidgets('back: from reading to writing, then asks before losing text', (
    tester,
  ) async {
    await open(tester);
    await write(tester, _question);
    await tapKey(tester, 'share-case-next');
    await tapKey(tester, 'nl-page-back');
    expect(byKey('share-text'), findsOneWidget);
    await tapKey(tester, 'nl-page-back');
    await tapKey(tester, 'nl-question-no');
    expect(byKey('share-text'), findsOneWidget);
    await tapKey(tester, 'nl-page-back');
    await tapKey(tester, 'nl-question-yes');
    expect(byKey('share-text'), findsNothing);
    expect(posted, isNull);
  });

  testWidgets('another episode starts its own card', (tester) async {
    await open(
      tester,
      episodes: const [(id: '3', name: 'AKI'), (id: '4', name: 'CKD')],
    );
    await tapKey(tester, 'share-episode-4');
    expect(api.calls.last, contains('"episode_id":4'));
  });

  testWidgets('a registry is chosen at once, and the card waits', (
    tester,
  ) async {
    await open(
      tester,
      episodes: const [(id: '3', name: 'AKI'), (id: '4', name: 'CKD')],
    );
    api.previewHold = Completer<void>();
    await tester.tap(byKey('share-episode-4'));
    await tester.pump();
    expect(
      tester
          .widget<Material>(
            find
                .descendant(
                  of: byKey('share-episode-4'),
                  matching: find.byType(Material),
                )
                .first,
          )
          .color,
      NewLookColors.light.primary,
    );
    expect(byKey('share-card-loading'), findsOneWidget);
    expect(find.byType(CaseCardView), findsNothing);
    api.previewHold!.complete();
    await tester.pumpAndSettle();
    expect(byKey('share-card-loading'), findsNothing);
    expect(find.byType(CaseCardView), findsOneWidget);
    expect(api.calls.last, contains('"episode_id":4'));
  });

  for (final size in const [Size(360, 740), Size(1000, 800), Size(1440, 900)]) {
    for (final rtl in const [false, true]) {
      testWidgets('fits ${size.width.toInt()} rtl $rtl', (tester) async {
        await open(
          tester,
          size: size,
          rtl: rtl,
          episodes: const [(id: '3', name: 'AKI'), (id: '4', name: 'CKD')],
        );
        await write(tester, _question);
        if (size.width < 600) await tapKey(tester, 'share-case-next');
        expect(byKey('share-post'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
