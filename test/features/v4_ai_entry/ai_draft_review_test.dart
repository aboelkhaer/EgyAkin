import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/services/kept_drafts.dart';
import 'package:egy_akin/app/services/kept_form.dart';
import 'package:egy_akin/app/services/session_vault.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_ai_entry/data/ai_draft_api.dart';
import 'package:egy_akin/features/v4_ai_entry/data/pending_ai_draft.dart';
import 'package:egy_akin/features/v4_ai_entry/domain/ai_draft.dart';
import 'package:egy_akin/features/v4_ai_entry/presentation/ai_draft_review_cubit.dart';
import 'package:egy_akin/features/v4_ai_entry/presentation/ai_draft_review_page.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import '../own_order.dart';

Map<String, dynamic> _fixture() =>
    jsonDecode(File('test/fixtures/api/v4/ai-draft.json').readAsStringSync())
        as Map<String, dynamic>;

PatientApiException _http(int status) => PatientApiException.fromDio(
  DioException(
    requestOptions: RequestOptions(path: '/x'),
    type: DioExceptionType.badResponse,
    response: Response(
      requestOptions: RequestOptions(path: '/x'),
      statusCode: status,
      data: {'value': false, 'message': 'x'},
    ),
  ),
);

class _Api implements AiDraftApi {
  _Api({Map<String, dynamic>? body}) : body = body ?? _fixture();

  Map<String, dynamic> body;
  final calls = <String>[];
  AiDraftDecision? applied;
  Object? applyError;
  AiApplyResult applyResult = AiApplyResult.unknown;
  Object? draftError;

  @override
  Future<AiQueue> waiting(String patientId, {String? episodeId}) async =>
      const AiQueue();

  @override
  Future<AiDraft> create(
    String patientId,
    AiDraftInput input, {
    void Function(int sent, int total)? onSendProgress,
  }) async {
    calls.add('create');
    return AiDraft.fromResponse(body);
  }

  @override
  Future<AiDraft> draft(String patientId, String draftId) async {
    calls.add('get $draftId');
    if (draftError != null) throw draftError!;
    return AiDraft.fromResponse(body);
  }

  @override
  Future<AiApplyResult> apply(
    String patientId,
    String draftId,
    AiDraftDecision d,
  ) async {
    calls.add('apply $draftId');
    if (applyError != null) throw applyError!;
    applied = d;
    return applyResult;
  }

  @override
  Future<void> discard(String patientId, String draftId) async {
    calls.add('discard $draftId');
    throw Exception('server down');
  }

  @override
  Future<List<GuidedPrompt>> guided(
    String patientId, {
    String? sectionId,
    String? episodeId,
  }) async => const [];
}

class _MemoryStore implements SecretStore {
  final values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<Map<String, String>> readAll() async => {...values};

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> delete(String key) async => values.remove(key);

  @override
  Future<void> reset() async => values.clear();
}

class _Look {
  const _Look(this.width, {this.dark = false, this.rtl = false});
  final double width;
  final bool dark;
  final bool rtl;

  @override
  String toString() =>
      '${width.toInt()}${dark ? ' dark' : ''}${rtl ? ' rtl' : ''}';
}

final _looks = ValueVariant<_Look>({
  const _Look(390),
  const _Look(390, dark: true, rtl: true),
  const _Look(1280),
});

Future<void> _pump(WidgetTester tester, Widget child) async {
  final l = _looks.currentValue ?? const _Look(390);
  tester.view.physicalSize = Size(l.width, 2400);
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
          theme: ThemeData(
            brightness: l.dark ? Brightness.dark : Brightness.light,
          ),
          builder: (context, c) => Directionality(
            textDirection: l.rtl ? TextDirection.rtl : TextDirection.ltr,
            child: c!,
          ),
          home: NewLookTheme(isDark: l.dark, child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('draft json: sections, states, medicines', () {
    final d = AiDraft.fromResponse(_fixture());
    expect(d.id, '12');
    expect(d.episodeId, '7');
    expect(d.sections.map((s) => s.id), ['31', '40']);
    expect(d.sections.first.nameFor('ar'), 'Kidney function');
    expect(d.count(AiItemState.filled), 2);
    expect(d.count(AiItemState.conflict), 1);
    expect(d.count(AiItemState.needsDate), 1);
    // The server leaves out readings already saved (duplicates_skipped).
    expect(d.count(AiItemState.duplicate), 0);
    final i1 = d.items.first;
    expect(i1.id, '71.0');
    expect(i1.questionId, '71');
    expect(i1.isReading, isTrue);
    expect(i1.valueText, '3.2');
    expect(i1.date, DateTime(2026, 12, 1));
    // An older server does not say which box a list is picked from.
    expect(i1.editable, isTrue);
    final conflict = d.items.firstWhere((i) => i.id == '80');
    expect(conflict.savedText, 'Normal');
    expect(conflict.editable, isFalse);
    expect(d.medications.single.title, 'Furosemide 40 mg');
    expect(d.medications.single.detail, '1 tablet · oral · once daily');
    expect(d.isEmpty, isFalse);
    expect(
      const AiDraftDecision(
        accepted: {'71.0'},
        dates: {},
      ).toJson()['accepted_medications'],
      isEmpty,
    );
  });

  test('recorded server draft (P4-L7, mock model) parses', () {
    final d = AiDraft.fromResponse(
      jsonDecode(
        File('test/fixtures/api/v4/ai-draft-recorded.json').readAsStringSync(),
      ),
    );
    expect(d.status, AiDraftStatus.ready);
    expect(d.sections, isNotEmpty);
    expect(d.items.every((i) => i.questionId == i.id), isTrue);
    expect(d.count(AiItemState.conflict), greaterThan(0));
    final c = d.items.firstWhere((i) => i.state == AiItemState.conflict);
    expect(c.savedText, isNotEmpty);
    expect(d.expiresAt, isNotNull);
  });

  test('contract draft: transcript, reading units, needs date', () {
    final d = AiDraft.fromResponse(
      jsonDecode(
        File(
          'test/fixtures/api/v4/contract/patient-ai-draft.json',
        ).readAsStringSync(),
      ),
    );
    expect(d.sourceText, startsWith('Admitted 3 days ago'));
    final r0 = d.items.firstWhere((i) => i.id == '71.0');
    expect(r0.isReading, isTrue);
    expect(r0.unit, 'mg/dL');
    final r1 = d.items.firstWhere((i) => i.id == '71.1');
    expect(r1.state, AiItemState.needsDate);
    // The server's doubts and its date offer (AI review, 21 Dec 2026).
    expect(r0.flags, [AiFlag.unitConverted]);
    expect(r0.doubtful, isFalse);
    expect(r1.flags, [AiFlag.undated]);
    expect(r1.date, isNull);
    expect(r1.suggestedDate, DateTime(2026, 12, 10));
    // A plain answer comes with `readings: []` and must still be listed.
    expect(d.items.map((i) => i.id), ['20', '22', '71.0', '71.1']);
    final unsure = d.items.firstWhere((i) => i.id == '22');
    expect(unsure.state, AiItemState.conflict);
    expect(unsure.display, 'Snake bite');
    expect(unsure.flags, [AiFlag.lowConfidence]);
    expect(unsure.doubtful, isTrue);
    expect(d.warnings, [AiDraft.readingIncomplete]);
    expect(d.incomplete, isTrue);
    // Every value has the box it is corrected in.
    expect(d.items.every((i) => i.editable), isTrue);
    expect(unsure.input!.values, ['Sepsis', 'Nephrotoxic medicine', 'Others']);
    expect(r0.input!.type, FormQuestionType.string);
    expect(r0.isImpossible('250'), isTrue);
    expect(r0.isImpossible('2.5'), isFalse);
    expect(d.files.single.isPhoto, isTrue);
    expect(d.files.single.url, startsWith('https://'));
  });

  test('the drafts that wait, and what the next reading takes (contract)', () {
    final queue = AiQueue.fromResponse(
      jsonDecode(
        File(
          'test/fixtures/api/v4/contract/patient-ai-drafts-waiting.json',
        ).readAsStringSync(),
      ),
    );
    final d = queue.waiting.single;
    expect((d.id, d.answers, d.medications, d.files), ('41', 3, 2, 1));
    expect(d.createdAt, isNotNull);
    final next = queue.next!;
    expect((next.free, next.creditCost, next.balance), (false, 1, 8));
    expect((next.freeDaily, next.freeLeftToday), (5, 2));
    expect(next.isShort, isFalse);
  });

  test('an older draft with no flags or warnings still parses', () {
    final d = AiDraft.fromResponse(_fixture());
    expect(d.items.every((i) => i.flags.isEmpty && !i.doubtful), isTrue);
    expect(d.items.every((i) => i.suggestedDate == null), isTrue);
    expect(d.incomplete, isFalse);
  });

  test('every flag the server sends has a line, or is shown another way', () {
    for (final code in const [
      'out_of_range',
      'unusual',
      'big_change',
      'date_check',
      'low_confidence',
      'unit_converted',
      'unit_check',
      'computed_from_percent',
      'percent_value',
      'digits_check',
    ]) {
      expect(AiFlag.message(code), isNotNull, reason: code);
    }
    // An undated reading shows "Needs date" instead of a line.
    expect(AiFlag.message(AiFlag.undated), isNull);
    expect(AiFlag.message('a_code_from_a_newer_server'), isNull);
    final ar =
        jsonDecode(File('assets/translations/ar.json').readAsStringSync())
            as Map<String, dynamic>;
    for (final code in const [
      'out_of_range',
      'big_change',
      'unit_check',
      'percent_value',
    ]) {
      expect(ar.containsKey(AiFlag.message(code)), isTrue, reason: code);
    }
  });

  test('guided prompts from the server sections', () {
    final list = GuidedPrompt.listFromResponse({
      'value': true,
      'data': {
        'episode_id': 7,
        'sections': [
          {
            'section_id': 7,
            'section': 'Medical decision',
            'prompts': [
              {'question_id': 81, 'prompt': 'Dialysis?', 'type': 'select'},
            ],
          },
        ],
        'medications_prompt': 'Discharge medicines',
      },
    });
    expect(list.map((p) => p.prompt), ['Dialysis?', 'Discharge medicines']);
    expect(list.first.questionId, '81');
    expect(list.first.sectionId, '7');
  });

  test('input type from what was given', () {
    expect(const AiDraftInput(text: 'x').inputType, 'text');
    expect(AiDraftInput(audio: File('a.m4a')).inputType, 'audio');
    expect(AiDraftInput(files: [File('a.jpg')]).inputType, 'images');
    expect(AiDraftInput(text: 'x', files: [File('a.jpg')]).inputType, 'mixed');
    expect(AiDraftInput(audio: File('a'), guided: true).inputType, 'guided');
  });

  group('cubit', () {
    test('nothing is written before Apply; Apply sends the choices', () async {
      final api = _Api();
      final store = MemoryPendingAiDraftStore();
      final events = <String, Map<String, Object>>{};
      final cubit = AiDraftReviewCubit(
        api,
        '45',
        store: store,
        track: (e, p) => events[e] = p,
      );
      await cubit.open(draft: AiDraft.fromResponse(api.body));
      expect(store.ids['45'], '12');
      expect(cubit.state.phase, AiReviewPhase.ready);
      expect(cubit.state.acceptedCount, 0);

      cubit.acceptSection('31');
      // Filled only: the conflict keeps the saved value, the undated reading
      // and the duplicate are left out.
      expect(cubit.state.accepted, {'71.0'});
      cubit.toggle('71.1', true);
      expect(cubit.state.accepted, {'71.0'});

      cubit.setDate('71.1', DateTime(2026, 12, 3));
      cubit.chooseNew('80', true);
      cubit.edit('90', 'AKI on CKD');
      cubit.edit('80', 'x'); // not editable
      cubit.toggleMedication('m1', true);
      expect(cubit.state.acceptedCount, 5);
      expect(api.calls, isEmpty);

      expect(await cubit.apply(), isTrue);
      expect(api.calls, ['apply 12']);
      final body = api.applied!.toJson();
      // Question ids; a reading's question once.
      expect((body['accepted'] as List).toSet(), {71, 80, 90});
      expect(body['edited'], {'90': 'AKI on CKD'});
      expect(body['replace'], [80]);
      expect(body['reading_dates'], {'71.1': '2026-12-03'});
      expect((body['accepted_readings'] as List).toSet(), {'71.0', '71.1'});
      expect(body['accepted_files'], isEmpty);
      expect(body['accepted_medications'], ['m1']);
      expect(cubit.state.phase, AiReviewPhase.applied);
      expect(store.ids, isEmpty);
      expect(events['ai_draft_applied'], {
        'accepted': 5,
        'edited': 1,
        'conflicts_taken': 1,
      });
      await cubit.close();
    });

    test('the ticks wait on the device until they are applied', () async {
      final drafts = KeptDrafts(
        store: _MemoryStore(),
        doctorId: () async => 7,
      );
      final api = _Api();
      AiDraftReviewCubit make() => AiDraftReviewCubit(
        api,
        '45',
        keepAs: (id) => KeptForm('ai-review:45:$id', drafts: drafts),
      );
      final first = make();
      await first.open(draft: AiDraft.fromResponse(api.body));
      first
        ..acceptSection('31')
        ..setDate('71.1', DateTime(2026, 12, 3))
        ..edit('90', 'AKI on CKD')
        ..toggleMedication('m1', true);
      await first.close();

      final second = make();
      await second.open(draftId: '12');
      expect(second.state.accepted, {'71.0', '71.1', '90'});
      expect(second.state.dates['71.1'], DateTime(2026, 12, 3));
      expect(second.state.edited['90']?.text, 'AKI on CKD');
      expect(second.state.medications, {'m1'});

      expect(second.state.restCount, greaterThan(0));
      expect(await second.apply(keepRest: true), isTrue);
      expect(api.applied!.toJson()['keep_rest'], isTrue);
      await second.close();

      final third = make();
      await third.open(draftId: '12');
      expect(third.state.acceptedCount, 0);
      await third.close();
    });

    test('Skip drops a reading; unticking drops a field', () async {
      final api = _Api();
      final cubit = AiDraftReviewCubit(api, '45');
      await cubit.open(draft: AiDraft.fromResponse(api.body));
      cubit.setDate('71.1', DateTime(2026, 12, 3));
      cubit.skipDate('71.1');
      cubit.toggle('71.0', true);
      cubit.toggle('71.0', false);
      expect(cubit.state.acceptedCount, 0);
      expect(await cubit.apply(), isFalse);
      expect(api.calls, isEmpty);
      await cubit.close();
    });

    test('a failed Apply keeps the review; a gone draft expires', () async {
      final api = _Api()..applyError = _http(500);
      final store = MemoryPendingAiDraftStore();
      final cubit = AiDraftReviewCubit(api, '45', store: store);
      await cubit.open(draft: AiDraft.fromResponse(api.body));
      cubit.toggle('71.0', true);
      expect(await cubit.apply(), isFalse);
      expect(cubit.state.phase, AiReviewPhase.ready);
      expect(cubit.state.problem, AiReviewProblem.applyFailed);
      expect(cubit.state.accepted, {'71.0'});
      expect(store.ids['45'], '12');

      api.applyError = _http(409); // draft_closed
      expect(await cubit.apply(), isFalse);
      expect(cubit.state.phase, AiReviewPhase.expired);
      expect(store.ids, isEmpty);
      await cubit.close();
    });

    test('an Apply whose answer was lost went through after all', () async {
      final api = _Api()..applyError = _http(500);
      final cubit = AiDraftReviewCubit(api, '45');
      await cubit.open(draft: AiDraft.fromResponse(api.body));
      cubit.toggle('71.0', true);
      expect(await cubit.apply(), isFalse);

      api.applyError = _http(409);
      (api.body['data'] as Map)
        ..['status'] = 'applied'
        ..['applied'] = {
          'answers': ['71'],
        };
      expect(await cubit.apply(), isTrue);
      expect(
        cubit.state.phase,
        anyOf(AiReviewPhase.applied, AiReviewPhase.partlyApplied),
      );
      await cubit.close();
    });

    test('a draft that sticks is not asked for without end', () async {
      final api = _Api();
      (api.body['data'] as Map)['status'] = 'processing';
      final cubit = AiDraftReviewCubit(api, '45', pollEvery: Duration.zero);
      await cubit.open(draft: AiDraft.fromResponse(api.body));
      await cubit.stream.firstWhere((s) => s.phase == AiReviewPhase.failed);
      final asked = api.calls.length;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(api.calls, hasLength(asked));
      // No draft in the state: the page offers Try again.
      expect(cubit.state.draft, isNull);
      (api.body['data'] as Map)['status'] = 'ready';
      await cubit.retry();
      expect(cubit.state.phase, AiReviewPhase.ready);
      await cubit.close();
    });

    test('reopened by id; 404 or past expires_at means expired', () async {
      final api = _Api();
      final cubit = AiDraftReviewCubit(api, '45');
      await cubit.open(draftId: '12');
      expect(cubit.state.phase, AiReviewPhase.ready);
      await cubit.close();

      final gone = _Api()..draftError = _http(404);
      final c2 = AiDraftReviewCubit(gone, '45');
      await c2.open(draftId: '12');
      expect(c2.state.phase, AiReviewPhase.expired);
      await c2.close();

      final old = _Api();
      (old.body['data'] as Map)['expires_at'] = '2020-01-01T00:00:00Z';
      final c3 = AiDraftReviewCubit(old, '45');
      await c3.open(draftId: '12');
      expect(c3.state.phase, AiReviewPhase.expired);
      await c3.close();

      final down = _Api()..draftError = _http(500);
      final c4 = AiDraftReviewCubit(down, '45');
      await c4.open(draftId: '12');
      expect(c4.state.phase, AiReviewPhase.failed);
      down.draftError = null;
      await c4.retry();
      expect(c4.state.phase, AiReviewPhase.ready);
      await c4.close();
    });

    test('processing drafts are polled until ready', () async {
      final api = _Api();
      final working = _fixture();
      (working['data'] as Map)['status'] = 'processing';
      final cubit = AiDraftReviewCubit(
        api,
        '45',
        pollEvery: const Duration(milliseconds: 10),
      );
      await cubit.open(draft: AiDraft.fromResponse(working));
      expect(cubit.state.phase, AiReviewPhase.working);
      await Future<void>.delayed(const Duration(milliseconds: 40));
      expect(api.calls, contains('get 12'));
      expect(cubit.state.phase, AiReviewPhase.ready);
      await cubit.close();
    });

    test('discard clears the draft even when the server fails', () async {
      final api = _Api();
      final store = MemoryPendingAiDraftStore();
      final events = <String>[];
      final cubit = AiDraftReviewCubit(
        api,
        '45',
        store: store,
        track: (e, _) => events.add(e),
      );
      await cubit.open(draft: AiDraft.fromResponse(api.body));
      await cubit.discard();
      expect(api.calls, ['discard 12']);
      expect(store.ids, isEmpty);
      expect(cubit.state.phase, AiReviewPhase.discarded);
      expect(events, ['ai_draft_discarded']);
      await cubit.close();
    });
  });

  testWidgets('nothing found: what was read, and the photo can stay', (
    tester,
  ) async {
    Map<String, dynamic> empty({List<Object> files = const []}) => {
      'data': {
        'id': 90,
        'status': 'ready',
        'input_type': 'images',
        'transcript': 'Hospital name only.',
        'files': files,
      },
    };
    final store = MemoryPendingAiDraftStore()..ids['45'] = '90';
    final bare = AiDraftReviewCubit(_Api(body: empty()), '45', store: store);
    await bare.open(draftId: '90');
    // The banner has nothing to come back to.
    expect(store.ids, isEmpty);
    await _pump(
      tester,
      BlocProvider.value(value: bare, child: const AiDraftReviewPage()),
    );
    expect(find.text('Hospital name only.'), findsOneWidget);
    expect(find.byKey(const ValueKey('ai-keep-files')), findsNothing);
    expect(find.byKey(const ValueKey('ai-apply')), findsNothing);
    expect(find.text('Close'), findsOneWidget);

    final api = _Api(
      body: empty(
        files: [
          {'id': 'f1', 'name': 'scan.jpg'},
        ],
      ),
    );
    final cubit = AiDraftReviewCubit(api, '45', store: store);
    await cubit.open(draftId: '90');
    await _pump(
      tester,
      BlocProvider.value(
        key: const ValueKey('kept'),
        value: cubit,
        child: const AiDraftReviewPage(),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('ai-keep-files')));
    await tester.pump();
    expect(api.applied?.files, {'f1'});
    expect(cubit.state.phase, AiReviewPhase.applied);
  }, variant: _looks);

  test('values found but none accepted: the files alone can stay', () async {
    final body = _fixture();
    (body['data'] as Map)['files'] = [
      {'id': 'f1', 'name': 'scan.jpg'},
    ];
    final api = _Api(body: body);
    final cubit = AiDraftReviewCubit(api, '45');
    await cubit.open(draft: AiDraft.fromResponse(body));
    expect(cubit.state.acceptedCount, 0);
    expect(await cubit.apply(), isTrue);
    expect(api.applied?.files, {'f1'});
    expect(api.applied?.accepted, isEmpty);
  });

  testWidgets('review screen: accept, conflict, date skip, apply', (
    tester,
  ) async {
    final api = _Api();
    final cubit = AiDraftReviewCubit(api, '45');
    await cubit.open(draft: AiDraft.fromResponse(api.body));
    bool? popped;
    await _pump(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () async {
                popped = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) => BlocProvider.value(
                      value: cubit,
                      child: const AiDraftReviewPage(),
                    ),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('ai-review-counts')), findsOneWidget);
    expect(find.byKey(const ValueKey('ai-section-31')), findsOneWidget);
    final wide = _looks.currentValue!.width >= 900;
    // The server sends no transcript yet: no source panel on any width.
    expect(find.byKey(const ValueKey('ai-source')), findsNothing);
    final apply = find.byKey(const ValueKey('ai-apply'));
    expect(tester.widget<NLPrimaryButton>(apply).onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('ai-accept-section-31')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('ai-take-80')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('ai-skip-71.1')));
    await tester.tap(find.byKey(const ValueKey('ai-skip-71.1')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const ValueKey('ai-med-m1')));
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('ai-med-m1')),
        matching: find.byType(InkWell),
      ),
    );
    await tester.pump();
    if (wide) {
      await tester.tap(find.byKey(const ValueKey('ai-evidence-80')));
      await tester.pump();
    }
    expect(find.text('Apply 3 accepted'), findsOneWidget);
    expect(api.calls, isEmpty);

    await tester.tap(apply);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nl-question-yes')));
    await tester.pumpAndSettle();
    expect(api.calls, ['apply 12']);
    expect(popped, isTrue);
    expect(tester.takeException(), isNull);
    await cubit.close();
  }, variant: _looks);

  AiDraft contractDraft() => AiDraft.fromResponse(
    jsonDecode(
      File(
        'test/fixtures/api/v4/contract/patient-ai-draft.json',
      ).readAsStringSync(),
    ),
  );

  test('the apply answer says what was left out (contract)', () {
    final result = AiApplyResult.fromResponse(
      jsonDecode(
        File(
          'test/fixtures/api/v4/contract/patient-ai-draft-applied.json',
        ).readAsStringSync(),
      ),
    );
    expect(result.isKnown, isTrue);
    final left = result.notSaved(
      contractDraft(),
      const AiDraftDecision(
        accepted: {'20', '22', '71.0', '71.1'},
        medications: {'m1', 'm2'},
      ),
    );
    expect({for (final i in left) i.id: i.reason}, {
      '22': 'conflict',
      '71.1': 'needs_date',
    });
    // Not accepted: not missed.
    expect(
      result.notSaved(contractDraft(), const AiDraftDecision(accepted: {'20'})),
      isEmpty,
    );
    // A reading already in the file is not a loss; an accepted answer the
    // server says nothing about is.
    final quiet = const AiApplyResult(skipped: {'71.0': 'duplicate'}).notSaved(
      contractDraft(),
      const AiDraftDecision(accepted: {'20', '71.0'}, medications: {'m1'}),
    );
    expect(quiet.map((i) => i.id), ['20', 'm1']);
    expect(quiet.first.reason, isNull);
    // An answer without the lists reports nothing.
    expect(
      AiApplyResult.fromResponse({
        'value': true,
      }).notSaved(contractDraft(), const AiDraftDecision(accepted: {'20'})),
      isEmpty,
    );
  });

  testWidgets('what Apply left out is listed, and back still refreshes', (
    tester,
  ) async {
    for (final back in [false, true]) {
      final api = _Api()
        ..applyResult = const AiApplyResult(skipped: {'71.0': 'locked'});
      final cubit = AiDraftReviewCubit(api, '45');
      await cubit.open(draft: AiDraft.fromResponse(api.body));
      cubit.toggle('71.0', true);
      bool? popped;
      await _pump(
        tester,
        Builder(
          key: UniqueKey(),
          builder: (context) => TextButton(
            onPressed: () async {
              popped = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: cubit,
                    child: const AiDraftReviewPage(),
                  ),
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ai-apply')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('nl-question-yes')));
      await tester.pumpAndSettle();
      expect(cubit.state.phase, AiReviewPhase.partlyApplied);
      expect(
        find.byKey(const ValueKey('ai-not-saved-71.0')),
        findsOneWidget,
      );
      expect(
        find.text('This section is locked because the case was submitted.'),
        findsOneWidget,
      );
      expect(popped, isNull);
      if (back) {
        await tester.binding.handlePopRoute();
      } else {
        await tester.tap(find.byKey(const ValueKey('ai-not-saved-done')));
      }
      await tester.pumpAndSettle();
      expect(popped, isTrue);
      expect(tester.takeException(), isNull);
      await cubit.close();
    }
  }, variant: _looks);

  testWidgets('a stopped medicine says so, with its date', (tester) async {
    final body = _fixture();
    final meds = (body['data'] as Map)['medications'] as List;
    final first = meds.first as Map;
    (body['data'] as Map)['medications'] = [
      {...first, 'id': 'a', 'stopped': true, 'end_date': '2026-11-02'},
      {...first, 'id': 'b', 'stopped': true, 'end_date': null},
      {...first, 'id': 'c', 'stopped': false, 'end_date': null},
    ];
    final cubit = AiDraftReviewCubit(_Api(), '45');
    await cubit.open(draft: AiDraft.fromResponse(body));
    await _pump(
      tester,
      Scaffold(
        body: BlocProvider.value(value: cubit, child: const AiDraftReviewView()),
      ),
    );
    expect(findDated('Stopped on 2 Nov 2026'), findsOneWidget);
    expect(find.byKey(const ValueKey('ai-med-stopped-b')), findsOneWidget);
    expect(find.byKey(const ValueKey('ai-med-stopped-c')), findsNothing);
    await cubit.close();
  }, variant: _looks);

  testWidgets('a medicine already in the list: stop that one, or say so', (
    tester,
  ) async {
    final body = _fixture();
    final first = ((body['data'] as Map)['medications'] as List).first as Map;
    final listed = {
      'id': 301,
      'name_text': 'Amlodipine',
      'strength': '5 mg',
      'setting': 'current',
    };
    (body['data'] as Map)['medications'] = [
      {...first, 'id': 'a', 'stopped': true, 'already_listed': listed},
      {...first, 'id': 'b', 'stopped': false, 'already_listed': listed},
      {...first, 'id': 'c', 'stopped': true, 'already_listed': null},
    ];
    final api = _Api(body: body);
    final cubit = AiDraftReviewCubit(api, '45');
    await cubit.open(draft: AiDraft.fromResponse(body));
    await _pump(
      tester,
      Scaffold(
        body: BlocProvider.value(
          value: cubit,
          child: const AiDraftReviewView(),
        ),
      ),
    );
    expect(
      find.text('Stops the Amlodipine 5 mg already in the list.'),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('ai-med-listed-b')), findsOneWidget);
    expect(find.byKey(const ValueKey('ai-med-listed-c')), findsNothing);
    for (final id in ['a', 'b', 'c']) {
      cubit.toggleMedication(id, true);
    }
    await cubit.apply();
    expect(api.applied!.toJson()['stop_listed'], ['a']);
    await cubit.close();
  }, variant: _looks);

  /// The fixture with doubts on the first reading and a date offer on the
  /// undated one.
  Map<String, dynamic> flagged() {
    final body = _fixture();
    final item =
        (((body['data'] as Map)['sections'] as List).first as Map)['items']
            as List;
    final readings = (item.first as Map)['readings'] as List;
    (readings[0] as Map)['flags'] = ['big_change'];
    (readings[1] as Map)
      ..['flags'] = ['undated']
      ..['suggested_date'] = '2026-12-02';
    (body['data'] as Map)['warnings'] = ['reading_incomplete'];
    return body;
  }

  test(
    'Accept section leaves a doubtful value for the doctor to tick',
    () async {
      final api = _Api(body: flagged());
      final cubit = AiDraftReviewCubit(api, '45');
      await cubit.open(draft: AiDraft.fromResponse(api.body));

      cubit.acceptSection('31');
      expect(cubit.state.accepted, isEmpty);

      // Ticked one by one, it is accepted like any other value.
      cubit.toggle('71.0', true);
      expect(cubit.state.accepted, {'71.0'});
      await cubit.close();
    },
  );

  test('a single answer shows the unit its value is in', () {
    final item = AiDraftItem.listFromJson({
      'question_id': 105,
      'question': 'Neutrophils',
      'type': 'string',
      'status': 'new',
      'value': '60',
      'unit': '%',
      'readings': [],
      'flags': [],
    }).single;

    expect(item.valueText, '60 %');
    expect(item.mustCorrect, isFalse);
  });

  test('a value in another unit cannot be accepted as it stands', () async {
    final body = _fixture();
    final sections = (body['data'] as Map)['sections'] as List;
    final labs = ((sections.first as Map)['items'] as List).first as Map;
    ((labs['readings'] as List)[0] as Map)
      ..['flags'] = ['unit_check']
      ..['unit'] = 'mmol/L';
    ((sections[1] as Map)['items'] as List).add({
      'question_id': 91,
      'question': 'Lactate',
      'type': 'number',
      'value': '18',
      'other': null,
      'status': 'new',
      'current': null,
      'evidence': 'lactate 18 mg/dl',
      'confidence': 0.9,
      'flags': ['unit_check'],
    });
    final api = _Api(body: body);
    final cubit = AiDraftReviewCubit(api, '45');
    await cubit.open(draft: AiDraft.fromResponse(api.body));
    final reading = cubit.state.draft!.items.firstWhere((i) => i.id == '71.0');
    expect(reading.mustCorrect, isTrue);
    expect(reading.valueText, '3.2 mmol/L');

    // Not by a tick, and not with its section.
    cubit.toggle('71.0', true);
    cubit.toggle('91', true);
    cubit.acceptSection('31');
    cubit.acceptSection('40');
    expect(cubit.state.accepted, {'90'});

    // The same number typed back is still in the other unit.
    cubit.edit('91', '18');
    expect(cubit.state.accepted, {'90'});

    // The doctor's own number, in the question's unit, is theirs to save.
    cubit.edit('91', '2');
    expect(cubit.state.accepted, {'90', '91'});
    expect(cubit.state.edited['91']!.toJson(), '2');

    // The same for a reading, which keeps its own key.
    cubit.edit('71.0', '3.1');
    expect(cubit.state.accepted, {'90', '91', '71.0'});
    await cubit.apply();
    final body2 = api.applied!.toJson();
    expect(body2['edited'], {'91': '2'});
    expect(body2['edited_readings'], {'71.0': '3.1'});

    // Back to what was read: it can't stay ticked.
    cubit.restore('71.0');
    expect(cubit.state.accepted, {'90', '91'});
    await cubit.close();
  });

  test(
    'a suggested date is written only once the doctor confirms it',
    () async {
      final api = _Api(body: flagged());
      final cubit = AiDraftReviewCubit(api, '45');
      await cubit.open(draft: AiDraft.fromResponse(api.body));
      final undated = cubit.state.draft!.items.firstWhere(
        (i) => i.id == '71.1',
      );
      expect(undated.suggestedDate, DateTime(2026, 12, 2));

      // Not accepted, and no date sent, until the doctor takes the offer.
      cubit.toggle('71.1', true);
      expect(cubit.state.accepted, isEmpty);
      expect(cubit.state.dates, isEmpty);

      cubit.setDate('71.1', undated.suggestedDate!);
      await cubit.apply();
      expect(api.applied!.toJson()['reading_dates'], {'71.1': '2026-12-02'});
      expect(api.applied!.toJson()['accepted_readings'], ['71.1']);
      await cubit.close();
    },
  );

  testWidgets('review screen marks doubts, the cut read and the date offer', (
    tester,
  ) async {
    final api = _Api(body: flagged());
    final cubit = AiDraftReviewCubit(api, '45');
    await cubit.open(draft: AiDraft.fromResponse(api.body));
    await _pump(
      tester,
      BlocProvider.value(value: cubit, child: const AiDraftReviewPage()),
    );

    expect(find.byKey(const ValueKey('ai-review-incomplete')), findsOneWidget);
    expect(find.byKey(const ValueKey('ai-review-doubts')), findsOneWidget);
    expect(find.text('To check 1'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('ai-flag-71.0-big_change')),
      findsOneWidget,
    );
    expect(
      find.text('Very different from the nearby readings. Check the number.'),
      findsOneWidget,
    );
    // "undated" is the Needs date control, not a line.
    expect(find.byKey(const ValueKey('ai-flag-71.1-undated')), findsNothing);

    final offer = find.byKey(const ValueKey('ai-suggest-71.1'));
    expect(findDated('Use 2 Dec 2026'), findsOneWidget);
    await tester.ensureVisible(offer);
    await tester.tap(offer);
    await tester.pump();
    expect(cubit.state.dates['71.1'], DateTime(2026, 12, 2));
    expect(cubit.state.accepted, {'71.1'});
    expect(offer, findsNothing);
    expect(tester.takeException(), isNull);
    await cubit.close();
  }, variant: _looks);

  testWidgets('edit a value in place', (tester) async {
    final api = _Api();
    final cubit = AiDraftReviewCubit(api, '45');
    await cubit.open(draft: AiDraft.fromResponse(api.body));
    await _pump(
      tester,
      BlocProvider.value(value: cubit, child: const AiDraftReviewPage()),
    );
    await tester.ensureVisible(find.byKey(const ValueKey('ai-edit-90')));
    await tester.tap(find.byKey(const ValueKey('ai-edit-90')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('ai-edit-field')),
        matching: find.byType(EditableText),
      ),
      'AKI on CKD',
    );
    await tester.tap(find.byKey(const ValueKey('ai-edit-save')));
    await tester.pumpAndSettle();
    expect(find.text('AKI on CKD'), findsOneWidget);
    expect(cubit.state.edited['90']!.toJson(), 'AKI on CKD');
    expect(cubit.state.accepted, {'90'});
    await cubit.close();
  });

  /// The contract draft, open for a long time.
  Map<String, dynamic> contractBody() {
    final body =
        jsonDecode(
              File(
                'test/fixtures/api/v4/contract/patient-ai-draft.json',
              ).readAsStringSync(),
            )
            as Map<String, dynamic>;
    (body['data'] as Map)['expires_at'] = '2099-01-01T00:00:00Z';
    return body;
  }

  Finder key(String value) => find.byKey(ValueKey(value));

  Future<void> press(WidgetTester tester, String value) async {
    await tester.ensureVisible(key(value));
    await tester.pumpAndSettle();
    await tester.tap(key(value));
    await tester.pumpAndSettle();
  }

  testWidgets('a value outside what is possible is corrected in its own box, '
      'not ticked', (tester) async {
    final body = contractBody();
    final lab =
        (((body['data'] as Map)['sections'] as List)[1] as Map)['items']
            as List;
    (((lab.first as Map)['readings'] as List).first as Map)
      ..['value'] = '250'
      ..['flags'] = ['out_of_range'];
    final api = _Api(body: body);
    final cubit = AiDraftReviewCubit(api, '45');
    await cubit.open(draft: AiDraft.fromResponse(body));
    await _pump(
      tester,
      BlocProvider.value(value: cubit, child: const AiDraftReviewPage()),
    );
    expect(key('ai-accept-71.0'), findsNothing);
    await press(tester, 'ai-correct-71.0');
    expect(key('ai-edit-sheet'), findsOneWidget);
    final box = find.descendant(
      of: key('ai-edit-field'),
      matching: find.byType(EditableText),
    );
    // Still impossible: it can't be used.
    await tester.enterText(box, '300');
    await tester.pumpAndSettle();
    expect(
      tester.widget<NLPrimaryButton>(key('ai-edit-save')).onPressed,
      isNull,
    );
    await tester.enterText(box, '2.5');
    await tester.pumpAndSettle();
    await press(tester, 'ai-edit-save');
    expect(cubit.state.accepted, {'71.0'});
    expect(key('ai-accept-71.0'), findsOneWidget);
    expect(key('ai-corrected-71.0'), findsOneWidget);
    expect(key('ai-flag-71.0-out_of_range'), findsNothing);
    await press(tester, 'ai-edit-71.0');
    await press(tester, 'ai-edit-restore');
    expect(cubit.state.accepted, isEmpty);
    expect(tester.takeException(), isNull);
    await cubit.close();
  }, variant: _looks);

  testWidgets('chips filter the list, and one press accepts what needs no '
      'check', (tester) async {
    final body = contractBody();
    final api = _Api(body: body);
    final cubit = AiDraftReviewCubit(api, '45');
    await cubit.open(draft: AiDraft.fromResponse(body));
    await _pump(
      tester,
      BlocProvider.value(value: cubit, child: const AiDraftReviewPage()),
    );
    expect(key('ai-apply-why'), findsOneWidget);
    await press(tester, 'ai-show-conflicts');
    expect(key('ai-item-22'), findsOneWidget);
    expect(key('ai-item-20'), findsNothing);
    expect(key('ai-medications'), findsNothing);
    await press(tester, 'ai-show-medicines');
    expect(key('ai-medications'), findsOneWidget);
    expect(key('ai-item-22'), findsNothing);
    await press(tester, 'ai-show-all');

    // Not the conflict, the undated reading or the stopped medicine.
    await press(tester, 'ai-accept-all');
    expect(cubit.state.accepted, {'20', '71.0'});
    expect(cubit.state.medications, {'m1'});
    expect(key('ai-accept-all'), findsNothing);
    expect(key('ai-apply-why'), findsNothing);
    await cubit.close();
  }, variant: _looks);

  testWidgets('a skipped reading says so and can come back', (tester) async {
    final api = _Api();
    final cubit = AiDraftReviewCubit(api, '45');
    await cubit.open(draft: AiDraft.fromResponse(api.body));
    await _pump(
      tester,
      BlocProvider.value(value: cubit, child: const AiDraftReviewPage()),
    );
    await press(tester, 'ai-skip-71.1');
    expect(key('ai-skipped-71.1'), findsOneWidget);
    expect(key('ai-date-71.1'), findsNothing);
    await press(tester, 'ai-unskip-71.1');
    expect(key('ai-skipped-71.1'), findsNothing);
    expect(key('ai-date-71.1'), findsOneWidget);
    await cubit.close();
  }, variant: _looks);

  test('a reading keeps its hour, and a stopped medicine its day or none', () async {
    final body = contractBody();
    final api = _Api(body: body);
    final cubit = AiDraftReviewCubit(api, '45');
    await cubit.open(draft: AiDraft.fromResponse(body));
    cubit.setDate('71.1', DateTime(2026, 12, 10, 18, 5), timed: true);
    cubit.toggleMedication('m2', true);
    await cubit.apply();
    var sent = api.applied!.toJson();
    expect(sent['reading_dates'], {'71.1': '2026-12-10 18:05'});
    expect(sent.containsKey('stop_dates'), isFalse);

    cubit.setDate('71.1', DateTime(2026, 12, 9));
    cubit.setStopDate('m2', DateTime(2026, 11, 2));
    await cubit.apply();
    sent = api.applied!.toJson();
    expect(sent['reading_dates'], {'71.1': '2026-12-09'});
    expect(sent['stop_dates'], {'m2': '2026-11-02'});
    await cubit.close();
  });

  testWidgets('a stopped medicine with no date says so, and never a made-up '
      'day', (tester) async {
    final body = contractBody();
    final cubit = AiDraftReviewCubit(_Api(body: body), '45');
    await cubit.open(draft: AiDraft.fromResponse(body));
    await _pump(
      tester,
      BlocProvider.value(value: cubit, child: const AiDraftReviewPage()),
    );
    expect(find.text('Stopped, date unknown'), findsOneWidget);
    expect(key('ai-med-stop-date-m2'), findsOneWidget);
    cubit.setStopDate('m2', DateTime(2026, 11, 2));
    await tester.pumpAndSettle();
    expect(findDated('Stopped on 2 Nov 2026'), findsOneWidget);
    await press(tester, 'ai-med-stop-unknown-m2');
    expect(find.text('Stopped, date unknown'), findsOneWidget);
    await cubit.close();
  }, variant: _looks);

  testWidgets('what was not saved opens the field it belongs to', (
    tester,
  ) async {
    final api = _Api()
      ..applyResult = const AiApplyResult(skipped: {'71.0': 'out_of_range'});
    final cubit = AiDraftReviewCubit(api, '45');
    await cubit.open(draft: AiDraft.fromResponse(api.body));
    cubit.toggle('71.0', true);
    await cubit.apply();
    AiNotSaved? went;
    await _pump(
      tester,
      BlocProvider.value(
        value: cubit,
        child: AiDraftReviewPage(onGoToField: (i) => went = i),
      ),
    );
    await press(tester, 'ai-not-saved-go-71.0');
    expect((went?.sectionId, went?.questionId), ('31', '71'));
    await cubit.close();
  });

  testWidgets('expired draft offers Start again', (tester) async {
    final api = _Api()..draftError = _http(410);
    final cubit = AiDraftReviewCubit(api, '45');
    await cubit.open(draftId: '12');
    var again = 0;
    await _pump(
      tester,
      BlocProvider.value(
        value: cubit,
        child: AiDraftReviewPage(onStartAgain: () => again++),
      ),
    );
    expect(find.text('This draft expired. Start again.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ai-review-start-again')));
    expect(again, 1);
    await cubit.close();
  });

  testWidgets('desktop: back and title start the page, body from the start', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1300, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var popped = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              await Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const AiFullPage(
                    title: 'Review AI draft',
                    child: SizedBox(
                      key: ValueKey('ai-body'),
                      width: double.infinity,
                      height: 50,
                    ),
                  ),
                ),
              );
              popped = true;
            },
            child: const Text('go'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('ai-page-back')), findsNothing);
    expect(find.byKey(const ValueKey('nl-page-back')), findsOneWidget);
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('nl-page-back'))).dx,
      40,
    );
    final body = find.byKey(const ValueKey('ai-body'));
    expect(tester.getTopLeft(body).dx, 24);
    expect(tester.getSize(body).width, 1300 - 48);

    await tester.tap(find.byKey(const ValueKey('nl-page-back')));
    await tester.pumpAndSettle();
    expect(popped, isTrue);
  });
}
