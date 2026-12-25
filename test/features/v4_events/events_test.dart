import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_events/domain/event_record.dart';
import 'package:egy_akin/features/v4_events/presentation/event_records_card.dart';
import 'package:egy_akin/features/v4_events/presentation/event_records_cubit.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab_cubit.dart';
import 'package:egy_akin/features/v4_form/presentation/section_form.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/computed_field.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import '../own_order.dart';

dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

/// The contract's peritonitis section plus a "Type" select question.
FormSection _section() {
  final raw = _c('patient-form.json');
  final sections = raw['data']['sections'] as List;
  final s = sections.firstWhere((s) => s['id'] == 40) as Map;
  (s['questions'] as List).insert(0, {
    'id': 401,
    'question': 'Type',
    'type': 'select',
    'values': ['Bacterial', 'Fungal'],
    'conditions': [],
  });
  s['old_answers'] = [
    {'id': 490, 'question': 'Fluid look', 'type': 'string'},
  ];
  return PatientForm.fromResponse(
    raw,
  ).allSections.firstWhere((x) => x.id == '40');
}

class _Api implements EventRecordsApi {
  final calls = <String>[];
  final saved = <List<Map<String, dynamic>>>[];
  List<EventRecord> list = [
    EventRecord.fromJson({
      'id': 3,
      'occurred_at': '2026-08-14',
      'answers': {
        '401': {'value': 'Bacterial'},
        '400': {'value': 'Staph aureus'},
      },
    })!,
    EventRecord.fromJson({
      'id': 4,
      'occurred_at': '2026-11-02',
      'answers': [
        {'question_id': 401, 'value': 'Fungal'},
      ],
    })!,
  ];
  Object? failDelete;
  Object? failSave;

  /// Question ids the server leaves out of `saved`.
  Set<String> hides = {};

  @override
  Future<List<EventRecord>> records(String episodeId, String sectionId) async {
    calls.add('list:$episodeId:$sectionId');
    return list;
  }

  @override
  Future<EventRecord?> addRecord(
    String episodeId,
    String sectionId,
    DateTime occurredAt,
  ) async {
    calls.add('add:$sectionId:${occurredAt.day}');
    return EventRecord(id: '9', occurredAt: occurredAt);
  }

  @override
  Future<void> updateRecord(String recordId, DateTime occurredAt) async =>
      calls.add('update:$recordId:${occurredAt.day}');

  @override
  Future<void> deleteRecord(String recordId) async {
    calls.add('delete:$recordId');
    if (failDelete != null) throw failDelete!;
  }

  @override
  Future<AnswersSaveResult> saveAnswers(
    List<Map<String, dynamic>> items,
  ) async {
    saved.add(items);
    if (failSave != null) throw failSave!;
    if (hides.isEmpty) return const AnswersSaveResult();
    return AnswersSaveResult(
      saved: {
        for (final i in items)
          if (!hides.contains(i['question_id']))
            (
              questionId: '${i['question_id']}',
              instanceId: '${i['instance_id']}',
            ),
      },
    );
  }
}

EventRecordsCubit _cubit(
  _Api api, {
  Duration undo = const Duration(milliseconds: 20),
  List<String>? events,
}) => EventRecordsCubit(
  api: api,
  episodeId: '7',
  section: _section(),
  undoWindow: undo,
  track: (e, _) => events?.add(e),
);

void main() {
  group('models', () {
    test('record answers as a map or a list', () {
      final api = _Api();
      expect(api.list.first.answers['400']?.value, 'Staph aureus');
      expect(api.list.last.answers['401']?.value, 'Fungal');
      expect(EventRecord.fromJson({'occurred_at': '2026-01-01'}), isNull);
    });

    test('computed value: calculable, or what it needs', () {
      final ok = ComputedValue.fromJson({
        'status': 'ok',
        'value': '38.2',
        'unit': 'mL/min/1.73m²',
        'formula': 'CKD-EPI 2021',
        'version': '1',
        'input_date': '2026-11-28',
      })!;
      expect(ok.calculable, true);
      final no = ComputedValue.fromJson({
        'status': 'not_calculable',
        'missing_inputs': [
          {'question_id': 71, 'label': 'Creatinine', 'section_id': 6},
        ],
      })!;
      expect(no.calculable, false);
      expect(no.missingInputs.single.questionId, '71');
      expect(no.missingInputs.single.sectionId, '6');
      final q = FormQuestion.fromJson({
        'id': 500,
        'question': 'eGFR',
        'type': 'computed',
        'computed': {'status': 'ok', 'value': '38'},
      })!;
      expect(q.isComputed, true);
      expect(q.computed?.value, '38');
    });
  });

  group('cubit', () {
    test('lists records newest first', () async {
      final c = _cubit(_Api());
      await c.load();
      expect(c.state.records.map((r) => r.id), ['4', '3']);
      await c.close();
    });

    test('a new record is created, then its answers saved with it', () async {
      final api = _Api();
      final events = <String>[];
      final c = _cubit(api, events: events);
      await c.load();
      final ok = await c.save(
        occurredAt: DateTime(2026, 12, 1),
        answers: {
          '401': const FormAnswer(value: 'Bacterial', source: 'manual'),
          '400': const FormAnswer(state: AnswerState.unknown),
        },
      );
      expect(ok, true);
      expect(api.calls.last, 'add:40:1');
      expect(api.saved.single, [
        {
          'question_id': '401',
          'episode_id': '7',
          'instance_id': '9',
          'value': 'Bacterial',
          'other': null,
          'source': 'manual',
        },
        {
          'question_id': '400',
          'episode_id': '7',
          'instance_id': '9',
          'state': 'unknown',
          'source': 'manual',
        },
      ]);
      expect(c.state.records.first.id, '9');
      expect(events, ['event_record_added']);
      await c.close();
    });

    test('editing the date updates the record', () async {
      final api = _Api();
      final c = _cubit(api);
      await c.load();
      await c.save(
        record: c.state.records.last,
        occurredAt: DateTime(2026, 8, 15),
        answers: const {},
      );
      expect(api.calls.last, 'update:3:15');
      expect(api.saved, isEmpty);
      await c.close();
    });

    test('a failed save keeps the sheet and says why', () async {
      final api = _Api()
        ..failSave = const PatientApiException(
          PatientApiFailure.invalid,
          errors: {
            '400': ['Pick an organism from the list.'],
          },
        );
      final c = _cubit(api);
      await c.load();
      final ok = await c.save(
        record: c.state.records.first,
        occurredAt: c.state.records.first.occurredAt!,
        answers: {'400': const FormAnswer(value: 'x')},
      );
      expect(ok, false);
      expect(c.state.error, 'invalid');
      expect(c.state.refused['400'], contains('organism'));
      await c.close();
    });

    test('answers the server left out are refused, not listed', () async {
      final api = _Api()..hides = {'400'};
      final c = _cubit(api);
      await c.load();
      final ok = await c.save(
        occurredAt: DateTime(2026, 12, 1),
        answers: {
          '401': const FormAnswer(value: 'Bacterial'),
          '400': const FormAnswer(value: 'x'),
        },
      );
      expect(ok, false);
      expect(c.state.error, 'invalid');
      expect(c.state.refused, {'400': answerNotSavedMessage});
      final record = c.state.records.firstWhere((r) => r.id == '9');
      expect(record.answers.keys, ['401']);
      expect(c.created?.id, '9');

      // Clearing it (never stored) and saving again: same record, saved.
      final again = await c.save(
        record: c.created,
        occurredAt: DateTime(2026, 12, 1),
        answers: {'400': null},
      );
      expect(again, true);
      expect(api.calls.where((x) => x.startsWith('add')), hasLength(1));
      await c.close();
    });

    test('a new record whose answers fail is kept, not added twice', () async {
      final api = _Api()
        ..failSave = const PatientApiException(PatientApiFailure.offline);
      final c = _cubit(api);
      await c.load();
      final answers = {'401': const FormAnswer(value: 'Fungal')};
      final day = DateTime(2026, 12, 1);
      expect(await c.save(occurredAt: day, answers: answers), false);
      expect(c.state.records.map((r) => r.id), contains('9'));
      api.failSave = null;
      expect(
        await c.save(record: c.created, occurredAt: day, answers: answers),
        true,
      );
      expect(api.calls.where((x) => x.startsWith('add')), hasLength(1));
      expect(c.state.records.where((r) => r.id == '9'), hasLength(1));
      await c.close();
    });

    test('delete hides now, undo brings it back', () async {
      final api = _Api();
      final c = _cubit(api, undo: const Duration(seconds: 5));
      await c.load();
      c.delete(c.state.records.first);
      expect(c.state.records.map((r) => r.id), ['3']);
      c.undoDelete();
      expect(c.state.records.map((r) => r.id), ['4', '3']);
      expect(api.calls.where((x) => x.startsWith('delete')), isEmpty);
      await c.close();
    });

    test('delete reaches the server after the undo window', () async {
      final api = _Api();
      final events = <String>[];
      final c = _cubit(api, events: events);
      await c.load();
      c.delete(c.state.records.first);
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(api.calls.last, 'delete:4');
      expect(events, ['event_record_deleted']);
      await c.close();
    });

    test('a refused delete shows the record again', () async {
      final api = _Api()
        ..failDelete = const PatientApiException(PatientApiFailure.offline);
      final c = _cubit(api);
      await c.load();
      c.delete(c.state.records.first);
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(c.state.records.map((r) => r.id), ['4', '3']);
      expect(c.state.deleteFailure?.record.id, '4');
      expect(c.state.deleteFailure?.signedOut, isFalse);
      c.delete(c.state.records.first);
      expect(c.state.deleteFailure, isNull);
      await c.close();
    });

    test('a record the server no longer has counts as deleted', () async {
      final api = _Api()
        ..failDelete = const PatientApiException(PatientApiFailure.notFound);
      final c = _cubit(api);
      await c.load();
      c.delete(c.state.records.first);
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(c.state.records.map((r) => r.id), ['3']);
      expect(c.state.deleteFailure, isNull);
      await c.close();
    });
  });

  group('screens', () {
    final looks = ValueVariant<(double, bool, bool)>({
      (390, false, false),
      (390, true, true),
      (1280, false, false),
      (1280, true, false),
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

    Future<void> tap(WidgetTester tester, String key) async {
      final f = find.byKey(ValueKey(key));
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    Future<EventRecordsCubit> pumpCard(
      WidgetTester tester,
      _Api api, {
      bool canEdit = true,
    }) async {
      final cubit = _cubit(api, undo: const Duration(seconds: 5));
      addTearDown(cubit.close);
      await pump(
        tester,
        BlocProvider.value(
          value: cubit..load(),
          child: EventRecordsCard(canEdit: canEdit),
        ),
      );
      return cubit;
    }

    testWidgets('records list with date · type and detail', (tester) async {
      await pumpCard(tester, _Api());
      expect(findDated('2 Nov 2026 · Fungal'), findsOneWidget);
      expect(findDated('14 Aug 2026 · Bacterial'), findsOneWidget);
      expect(find.text('Staph aureus'), findsOneWidget);
      expect(find.byKey(const ValueKey('record-add-40')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }, variant: looks);

    testWidgets('no records: inline empty line and Add record', (tester) async {
      await pumpCard(tester, _Api()..list = []);
      expect(find.byKey(const ValueKey('records-empty-40')), findsOneWidget);
      expect(find.byKey(const ValueKey('record-add-40')), findsOneWidget);
    }, variant: looks);

    testWidgets('add a record from the sheet (side panel on desktop)', (
      tester,
    ) async {
      final api = _Api();
      await pumpCard(tester, api);
      await tap(tester, 'record-add-40');
      expect(find.byKey(const ValueKey('record-save')), findsOneWidget);
      expect(find.byKey(const ValueKey('record-delete')), findsNothing);
      await tap(tester, 'option-401-Fungal');
      await tap(tester, 'record-save');
      expect(api.calls, contains(startsWith('add:40:')));
      expect(api.saved.single.single['value'], 'Fungal');
      expect(find.byKey(const ValueKey('record-save')), findsNothing);
      expect(tester.takeException(), isNull);
    }, variant: looks);

    testWidgets('delete a record, then undo', (tester) async {
      final api = _Api();
      final cubit = await pumpCard(tester, api);
      await tap(tester, 'record-4');
      await tap(tester, 'record-delete');
      await tap(tester, 'nl-question-yes');
      expect(find.byKey(const ValueKey('record-4')), findsNothing);
      expect(find.byKey(const ValueKey('record-deleted')), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('record-4')), findsOneWidget);
      expect(cubit.state.pendingDelete, isNull);
    }, variant: looks);

    testWidgets('a delete that fails brings the record back and says so', (
      tester,
    ) async {
      final api = _Api()
        ..failDelete = const PatientApiException(PatientApiFailure.offline);
      await pumpCard(tester, api);
      final failed = find.byKey(const ValueKey('record-delete-failed'));
      for (final failure in [
        PatientApiFailure.offline,
        PatientApiFailure.signedOut,
      ]) {
        api.failDelete = PatientApiException(failure);
        await tap(tester, 'record-4');
        await tap(tester, 'record-delete');
        await tap(tester, 'nl-question-yes');
        expect(failed, findsNothing);
        await tester.pump(const Duration(seconds: 6));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('record-4')), findsOneWidget);
        expect(failed, findsOneWidget);
        expect(
          find.text('Your sign-in has ended. Sign in again.'),
          failure == PatientApiFailure.signedOut
              ? findsOneWidget
              : findsNothing,
        );
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(failed, findsNothing);
      }
      expect(tester.takeException(), isNull);
    }, variant: looks);

    testWidgets('read-only records have no add or save', (tester) async {
      await pumpCard(tester, _Api(), canEdit: false);
      expect(find.byKey(const ValueKey('record-add-40')), findsNothing);
      await tap(tester, 'record-3');
      expect(find.byKey(const ValueKey('record-save')), findsNothing);
    }, variant: looks);

    testWidgets('a record keeps the answer of a question no longer asked', (
      tester,
    ) async {
      final api = _Api()
        ..list = [
          EventRecord.fromJson({
            'id': 3,
            'occurred_at': '2026-08-14',
            'answers': {
              '490': {'value': 'Cloudy'},
            },
          })!,
          EventRecord.fromJson({'id': 4, 'occurred_at': '2026-11-02'})!,
        ];
      await pumpCard(tester, api);
      await tap(tester, 'record-3');
      expect(find.byKey(const ValueKey('old-answers-40')), findsOneWidget);
      expect(find.byKey(const ValueKey('old-answer-490')), findsOneWidget);
      await tap(tester, 'record-save');
      expect(api.saved.expand((s) => s), isEmpty);
      await tap(tester, 'record-4');
      expect(find.byKey(const ValueKey('old-answers-40')), findsNothing);
      expect(tester.takeException(), isNull);
    }, variant: looks);

    testWidgets('a repeating section in the form shows its records', (
      tester,
    ) async {
      final api = _Api();
      final data = DataTabCubit(
        loadForm: (_) async =>
            PatientForm.fromResponse(_c('patient-form.json')),
        episodes: const [DataEpisode(id: '7', name: 'PD')],
        activeClassifications: const {'pd'},
        recordsApi: api,
      );
      addTearDown(data.close);
      await data.load();
      await pump(
        tester,
        BlocProvider.value(
          value: data,
          child: const SectionFormView(episodeId: '7', sectionId: '40'),
        ),
      );
      expect(api.calls, ['list:7:40']);
      expect(find.byKey(const ValueKey('records-40')), findsOneWidget);
      expect(find.byKey(const ValueKey('v4-question-400')), findsNothing);
    }, variant: looks);

    testWidgets('calculated value: value, method, info sheet', (tester) async {
      final q = FormQuestion.fromJson({
        'id': 500,
        'question': 'eGFR',
        'type': 'computed',
        'computed': {
          'status': 'ok',
          'value': '38.2',
          'unit': 'mL/min/1.73m²',
          'formula': 'CKD-EPI 2021',
          'version': '1',
          'input_date': '2026-11-28',
          'inputs': [
            {'label': 'Creatinine', 'value': '2.1', 'date': '2026-11-28'},
          ],
          'reference': 'Inker 2021',
        },
      })!;
      await pump(tester, ComputedField(question: q));
      expect(find.text('Calculated'), findsOneWidget);
      expect(find.text('38.2 mL/min/1.73m²'), findsOneWidget);
      expect(findDated('CKD-EPI 2021 · 28 Nov 2026'), findsOneWidget);
      await tap(tester, 'computed-value-500');
      expect(find.byKey(const ValueKey('computed-info-500')), findsOneWidget);
      expect(find.text('Inker 2021'), findsOneWidget);
    }, variant: looks);

    testWidgets('not calculable: needs an input, go to field', (tester) async {
      final q = FormQuestion.fromJson({
        'id': 500,
        'question': 'eGFR',
        'type': 'computed',
        'computed': {
          'status': 'not_calculable',
          'missing_inputs': [
            {'question_id': 71, 'label': 'Creatinine', 'section_id': 6},
          ],
        },
      })!;
      MissingInput? went;
      await pump(
        tester,
        ComputedField(question: q, onGoToField: (m) => went = m),
      );
      expect(find.text('Not calculable'), findsOneWidget);
      expect(find.text('Needs Creatinine'), findsOneWidget);
      await tap(tester, 'computed-go-500-71');
      expect(went?.sectionId, '6');
    }, variant: looks);

    test('P3-L3 computed questions in the form fixture', () {
      final raw =
          jsonDecode(
                File(
                  'test/fixtures/api/v4/contract/patient-form.json',
                ).readAsStringSync(),
              )
              as Map;
      final questions = {
        for (final s in raw['data']['sections'] as List)
          for (final q in (s as Map)['questions'] as List)
            '${(q as Map)['id']}': q,
      };
      final tsat = FormQuestion.fromJson(questions['512'])!.computed!;
      expect(tsat.calculable, isTrue);
      expect(tsat.value, '20');
      expect(tsat.unit, '%');
      final urr = FormQuestion.fromJson(questions['530'])!.computed!;
      expect(urr.calculable, isFalse);
      expect(urr.reason, 'missing_inputs');
      final m = urr.missingInputs.single;
      expect(m.questionId, '528');
      expect(m.code, 'hd_post_hd_bun');
      expect(m.sectionId, '6');
    });

    testWidgets('P3-L3 reasons, inputs outside the bank, yes/no and text', (
      tester,
    ) async {
      final missing = FormQuestion.fromJson({
        'id': 501,
        'question': 'URR',
        'type': 'computed',
        'computed': {
          'status': 'not_calculable',
          'reason': 'missing_inputs',
          'missing_inputs': [
            {
              'question_id': null,
              'section_id': null,
              'code': 'post_bun',
              'label': 'Post-dialysis BUN',
            },
          ],
        },
      })!;
      await pump(tester, ComputedField(question: missing, onGoToField: (_) {}));
      expect(find.text('Needs Post-dialysis BUN'), findsOneWidget);
      expect(find.text('Go to field'), findsNothing);

      final invalid = FormQuestion.fromJson({
        'id': 502,
        'question': 'TSAT',
        'type': 'computed',
        'computed': {
          'status': 'not_calculable',
          'reason': 'invalid_inputs',
          'missing_inputs': [],
        },
      })!;
      await pump(tester, ComputedField(question: invalid));
      expect(
        find.byKey(const ValueKey('computed-invalid-502')),
        findsOneWidget,
      );

      final chronic = FormQuestion.fromJson({
        'id': 503,
        'question': 'CKD chronicity',
        'type': 'computed',
        'computed': {'status': 'ok', 'value': true, 'unit': null},
      })!;
      await pump(tester, ComputedField(question: chronic));
      expect(find.text('Yes'), findsOneWidget);

      final albuminuria = FormQuestion.fromJson({
        'id': 504,
        'question': 'Albuminuria',
        'type': 'computed',
        'computed': {'status': 'ok', 'value': 'A2', 'unit': null},
      })!;
      await pump(tester, ComputedField(question: albuminuria));
      expect(find.text('A2'), findsOneWidget);
    }, variant: looks);
  });
}
