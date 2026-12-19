import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_ai_entry/data/ai_draft_api.dart';
import 'package:egy_akin/features/v4_ai_entry/data/pending_ai_draft.dart';
import 'package:egy_akin/features/v4_ai_entry/domain/ai_draft.dart';
import 'package:egy_akin/features/v4_ai_entry/presentation/ai_draft_review_cubit.dart';
import 'package:egy_akin/features/v4_ai_entry/presentation/ai_draft_review_page.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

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
  Object? draftError;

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
  Future<void> apply(
    String patientId,
    String draftId,
    AiDraftDecision d,
  ) async {
    calls.add('apply $draftId');
    if (applyError != null) throw applyError!;
    applied = d;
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
    // The server keeps a reading's value as extracted: not editable.
    expect(i1.editable, isFalse);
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
    expect(
      d.items.firstWhere((i) => i.id == '71.1').state,
      AiItemState.needsDate,
    );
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
    expect(api.calls, ['apply 12']);
    expect(popped, isTrue);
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
    expect(cubit.state.edited, {'90': 'AKI on CKD'});
    expect(cubit.state.accepted, {'90'});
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
}
