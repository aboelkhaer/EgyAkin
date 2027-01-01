import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart' hide PatientCard;
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab_cubit.dart';
import 'package:egy_akin/features/v4_form/presentation/section_form.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart'
    show PatientCard;
import 'package:flutter_test/flutter_test.dart';

dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

/// The contract form; [locked] marks the laboratory section read-only.
PatientForm _form({bool locked = false}) {
  final raw = _c('patient-form.json');
  if (locked) {
    for (final s in raw['data']['sections'] as List) {
      if (s['id'] == 6) s['locked'] = true;
    }
  }
  return PatientForm.fromResponse(raw);
}

PatientApiException _http(int status, String fixture) =>
    PatientApiException.fromDio(
      DioException(
        requestOptions: RequestOptions(path: '/'),
        response: Response(
          requestOptions: RequestOptions(path: '/'),
          statusCode: status,
          data: _c(fixture),
        ),
      ),
    );

class _Server {
  final saved = <List<Map<String, dynamic>>>[];
  final events = <String>[];
  final opened = <String>[];
  int loads = 0;
  Object? fail;
  bool locked = false;

  /// Question ids the server leaves out of `saved` (it hides them).
  Set<String> hides = {};

  /// Loads after the first fail (the reload after a save).
  bool reloadFails = false;

  Future<PatientForm> load(String _) async {
    loads++;
    if (reloadFails && loads > 1) {
      throw const PatientApiException(PatientApiFailure.offline);
    }
    return _form(locked: locked);
  }

  Future<AnswersSaveResult> save(List<Map<String, dynamic>> items) async {
    saved.add(items);
    if (fail != null) throw fail!;
    // The contract body, with `saved` naming what was sent.
    final body = _c('patient-answers-save.json');
    body['data']['saved'] = [
      for (final i in items)
        if (!hides.contains(i['question_id']))
          {
            'question_id': int.parse('${i['question_id']}'),
            // The owner of the answer, not the form's episode.
            'episode_id': null,
            'state': i['value'] == null && i['state'] == null
                ? 'cleared'
                : 'answered',
          },
    ];
    return AnswersSaveResult.fromResponse(body);
  }
}

DataTabCubit _cubit(_Server server, {List<AnswersSaveResult>? results}) =>
    DataTabCubit(
      loadForm: server.load,
      episodes: const [DataEpisode(id: '7', name: 'AKI')],
      saveAnswers: server.save,
      onSaved: results?.add,
      openFile: server.opened.add,
      track: (e, p) => server.events.add('$e $p'),
    );

void main() {
  group('a save that did not work', () {
    test('a refusal that is not the lock keeps the server\'s words', () async {
      final server = _Server()
        ..fail = const PatientApiException(
          PatientApiFailure.forbidden,
          message: 'Account blocked. Contact support.',
        );
      final c = _cubit(server);
      await c.load();
      c.setAnswer('7', '71', const FormAnswer(value: '2', source: 'manual'));
      expect(await c.saveSection('7', '6'), false);
      expect(c.state.saveErrors['7:6'], SectionSaveError.refused);
      expect(c.state.refusals['7:6'], 'Account blocked. Contact support.');
      await c.close();
    });

    for (final (failure, error) in const [
      (PatientApiFailure.duplicate, SectionSaveError.duplicate),
      (PatientApiFailure.throttled, SectionSaveError.throttled),
      (PatientApiFailure.notFound, SectionSaveError.gone),
    ]) {
      test('${failure.name} is told apart, and the edit stays', () async {
        final server = _Server()
          ..fail = PatientApiException(
            failure,
            message: 'The reason',
            card: failure == PatientApiFailure.duplicate
                ? const PatientCard(patientId: '88')
                : null,
          );
        final c = _cubit(server);
        await c.load();
        c.setAnswer('7', '71', const FormAnswer(value: '2', source: 'manual'));
        expect(await c.saveSection('7', '6'), false);
        expect(c.state.saveErrors['7:6'], error);
        expect(c.state.refusals['7:6'], 'The reason');
        expect(
          c.state.otherFiles['7:6']?.patientId,
          failure == PatientApiFailure.duplicate ? '88' : null,
        );
        expect(c.state.drafts['7'], contains('71'));

        server.fail = null;
        expect(await c.saveSection('7', '6'), true);
        expect(c.state.saveErrors, isEmpty);
        expect(c.state.refusals, isEmpty);
        expect(c.state.otherFiles, isEmpty);
        await c.close();
      });
    }

    test('a form that answers late does not replace a newer one', () async {
      final answers = <Completer<PatientForm>>[];
      final c = DataTabCubit(
        loadForm: (_) => (answers..add(Completer())).last.future,
        episodes: const [DataEpisode(id: '7', name: 'AKI')],
      );
      final loaded = c.load();
      answers.single.complete(_form());
      await loaded;
      final older = c.refreshForms();
      final newer = c.refreshForms();
      answers[2].complete(_form(locked: true));
      await newer;
      expect(c.canEditSection('7', '6'), isFalse);
      answers[1].complete(_form());
      await older;
      expect(c.canEditSection('7', '6'), isFalse);
      await c.close();
    });

    test('one wrong value does not hold back the others', () async {
      final sent = <List<Object?>>[];
      final c = DataTabCubit(
        loadForm: _Server().load,
        episodes: const [DataEpisode(id: '7', name: 'AKI')],
        saveAnswers: (items) async {
          final ids = [for (final i in items) i['question_id']];
          sent.add(ids);
          if (ids.contains('71')) {
            throw const PatientApiException(
              PatientApiFailure.invalid,
              errors: {
                '71': ['Not possible'],
              },
            );
          }
          return const AnswersSaveResult();
        },
      );
      await c.load();
      final other = c.state
          .formOf('7')!
          .allQuestions
          .firstWhere(
            (q) =>
                q.id != '71' &&
                (c.sectionOf('7', '6')?.allQuestions.any(
                      (o) => o.id == q.id,
                    ) ??
                    false),
          );
      c.setAnswer('7', '71', const FormAnswer(value: '2', source: 'manual'));
      c.setAnswer(
        '7',
        other.id,
        const FormAnswer(value: '1', source: 'manual'),
      );
      expect(await c.saveSection('7', '6'), false);
      expect(sent.last, [other.id]);
      expect(c.state.messages['7']?['71']?.text, 'Not possible');
      expect(c.state.drafts['7']!.keys, ['71']);
      await c.close();
    });

    test('what waited for the internet is saved when it is back', () async {
      final online = StreamController<bool>();
      final server = _Server()
        ..fail = const PatientApiException(PatientApiFailure.offline);
      final c = DataTabCubit(
        loadForm: server.load,
        episodes: const [DataEpisode(id: '7', name: 'AKI')],
        saveAnswers: server.save,
        online: online.stream,
      );
      await c.load();
      c.setAnswer('7', '71', const FormAnswer(value: '2', source: 'manual'));
      expect(await c.saveSection('7', '6'), false);
      server.fail = null;
      online.add(true);
      await pumpEventQueue();
      expect(server.saved, hasLength(2));
      expect(c.pendingItems('7', '6'), isEmpty);
      await c.close();
    });
  });

  group('save', () {
    test('unconfirmed carried answers are never sent', () async {
      final server = _Server();
      final c = _cubit(server);
      await c.load();
      // Untouched: nothing to save, even with a carried pre-fill on screen.
      expect(c.pendingItems('7', '1'), isEmpty);
      expect(await c.saveSection('7', '1'), false);
      expect(server.saved, isEmpty);

      // A draft that is still an unconfirmed carry is skipped too.
      final carried = c
          .readerFor('7')!
          .answerOf(
            c.state.formOf('7')!.allQuestions.firstWhere((q) => q.id == '16'),
          )!;
      expect(carried.isCarriedUnconfirmed, true);
      c.setAnswer('7', '16', carried);
      expect(c.pendingItems('7', '1'), isEmpty);
      await c.close();
    });

    test('confirm all sends the carried value as confirmed', () async {
      final server = _Server();
      final results = <AnswersSaveResult>[];
      final c = _cubit(server, results: results);
      await c.load();
      expect(c.confirmAll('7', '1'), 1);
      expect(server.events.last, contains('carried_confirmed'));
      expect(server.events.last, contains('all: true'));
      expect(c.pendingItems('7', '1'), [
        {
          'question_id': '16',
          'episode_id': '7',
          'value': 'Yes',
          'confirmed': true,
        },
      ]);
      expect(await c.saveSection('7', '1'), true);
      expect(server.saved.single.single['question_id'], '16');
      // Saved: drafts dropped, forms reloaded, completeness passed on.
      expect(c.state.drafts['7'], isEmpty);
      expect(server.loads, 2);
      expect(results.single.percent, 64);
      expect(server.events.last, contains('section_saved'));
      await c.close();
    });

    test('edits are sent as manual, always with the form\'s episode', () async {
      final server = _Server();
      final c = _cubit(server);
      await c.load();
      c.setAnswer('7', '16', const FormAnswer(value: 'No', source: 'manual'));
      c.setAnswer('7', '71', null);
      expect(c.pendingItems('7', '1'), [
        {
          'question_id': '16',
          'episode_id': '7',
          'value': 'No',
          'other': null,
          'source': 'manual',
        },
      ]);
      expect(c.pendingItems('7', '6'), [
        {
          'question_id': '71',
          'episode_id': '7',
          'value': null,
          'source': 'manual',
        },
      ]);
      // "All normal" fills go out as manual too.
      c.setAnswer(
        '7',
        '16',
        const FormAnswer(value: 'No', source: allNormalSource),
      );
      expect(c.pendingItems('7', '1').single['source'], 'manual');
      // A picked state is sent as the state.
      c.setAnswer(
        '7',
        '16',
        const FormAnswer(state: AnswerState.unknown, source: 'manual'),
      );
      expect(c.pendingItems('7', '1').single['state'], 'unknown');
      await c.close();
    });

    test('a hidden question is never sent', () async {
      final server = _Server();
      final c = _cubit(server);
      await c.load();
      // 310 shows only when 16 is Yes.
      c.setAnswer('7', '16', const FormAnswer(value: 'No', source: 'manual'));
      c.setAnswer('7', '310', const FormAnswer(value: '5', source: 'manual'));
      expect(c.pendingItems('7', '1').map((i) => i['question_id']), ['16']);
      await c.close();
    });

    test('warnings show under fields after a save', () async {
      final server = _Server();
      final c = _cubit(server);
      await c.load();
      c.setAnswer('7', '71', const FormAnswer(value: '14.2', source: 'manual'));
      await c.saveSection('7', '6');
      expect(c.state.messages['7']?['71']?.text, contains('unusual'));
      expect(c.state.messages['7']?['71']?.refused, false);
      await c.close();
    });

    test('an answer the server left out stays, marked not saved', () async {
      final server = _Server()..hides = {'71'};
      final results = <AnswersSaveResult>[];
      final c = _cubit(server, results: results);
      await c.load();
      c.setAnswer('7', '71', const FormAnswer(value: '2', source: 'manual'));
      expect(await c.saveSection('7', '6'), false);
      expect(c.state.saveErrors['7:6'], SectionSaveError.invalid);
      expect(c.state.messages['7']?['71']?.text, answerNotSavedMessage);
      expect(c.state.messages['7']?['71']?.refused, true);
      expect(c.state.drafts['7']?['71']?.value, '2');
      expect(c.state.saving, isEmpty);
      // What was saved with it still refreshes the file.
      expect(results, hasLength(1));

      server.hides = {};
      expect(await c.saveSection('7', '6'), true);
      expect(c.state.messages['7']?['71']?.refused, isNot(true));
      expect(c.state.saveErrors, isEmpty);
      await c.close();
    });

    test('a cleared answer counts as saved', () async {
      final server = _Server();
      final c = _cubit(server);
      await c.load();
      c.setAnswer('7', '71', null);
      expect(await c.saveSection('7', '6'), true);
      expect(c.state.drafts['7'], isEmpty);
      await c.close();
    });

    test('a response without `saved` is not read as skipped', () async {
      final c = DataTabCubit(
        loadForm: _Server().load,
        episodes: const [DataEpisode(id: '7', name: 'AKI')],
        saveAnswers: (_) async => const AnswersSaveResult(),
      );
      await c.load();
      c.setAnswer('7', '71', const FormAnswer(value: '2', source: 'manual'));
      expect(await c.saveSection('7', '6'), true);
      await c.close();
    });

    test('saved, but the form fails to reload: the saved values show', () async {
      final server = _Server()..reloadFails = true;
      final c = _cubit(server);
      await c.load();
      c.setAnswer('7', '16', const FormAnswer(value: 'No', source: 'manual'));
      expect(await c.saveSection('7', '1'), true);
      final q = c.state.formOf('7')!.allQuestions.firstWhere(
        (q) => q.id == '16',
      );
      expect(c.readerFor('7')!.answerOf(q)?.value, 'No');
      expect(c.pendingItems('7', '1'), isEmpty);
      await c.close();
    });

    test('refused values and offline keep the edits', () async {
      final server = _Server()
        ..fail = _http(422, 'patient-answers-out-of-range.json');
      final c = _cubit(server);
      await c.load();
      c.setAnswer('7', '71', const FormAnswer(value: '45', source: 'manual'));
      expect(await c.saveSection('7', '6'), false);
      expect(c.state.messages['7']?['71']?.refused, true);
      expect(c.state.saveErrors['7:6'], SectionSaveError.invalid);
      expect(c.state.drafts['7']?['71']?.value, '45');

      server.fail = const PatientApiException(PatientApiFailure.offline);
      expect(await c.saveSection('7', '6'), false);
      expect(c.state.saveErrors['7:6'], SectionSaveError.offline);
      expect(c.state.drafts['7']?['71']?.value, '45');
      // The retry cleared the old refusal for the field it re-sent.
      expect(c.state.messages['7']?['71'], isNull);
      expect(c.state.saving, isEmpty);
      await c.close();
    });
  });

  test('a non-owner never sends identity answers', () async {
    final server = _Server();
    final c = DataTabCubit(
      loadForm: server.load,
      episodes: const [DataEpisode(id: '7', name: 'AKI')],
      saveAnswers: server.save,
      canSeeIdentity: false,
    );
    await c.load();
    const q = FormQuestion(id: '4', question: 'National ID', type: 'string');
    expect(c.isEditable(q), false);
    c.setAnswer('7', '16', const FormAnswer(value: 'No', source: 'manual'));
    expect(c.pendingItems('7', '1'), hasLength(1));
    await c.close();
  });

  test('a locked section refuses with 403 and is never sent', () async {
    final server = _Server()
      ..fail = const PatientApiException(
        PatientApiFailure.forbidden,
        code: 'section_locked',
      );
    final c = _cubit(server);
    await c.load();
    c.setAnswer('7', '71', const FormAnswer(value: '2', source: 'manual'));
    final before = server.loads;
    expect(await c.saveSection('7', '6'), false);
    expect(c.state.saveErrors['7:6'], SectionSaveError.locked);
    // The form is read again so the lock shows (403 section_locked).
    await pumpEventQueue();
    expect(server.loads, before + 1);
    await c.close();

    final locked = _Server()..locked = true;
    final c2 = _cubit(locked);
    await c2.load();
    c2.setAnswer('7', '71', const FormAnswer(value: '2', source: 'manual'));
    expect(c2.pendingItems('7', '6'), isEmpty);
    await c2.close();
  });

  group('screen', () {
    final looks = ValueVariant<(double, bool, bool)>({
      (390, false, false),
      (390, true, true),
      (1280, false, false),
      (1280, true, false),
    });

    Future<DataTabCubit> pump(
      WidgetTester tester,
      _Server server, {
      String section = '1',
      bool canEdit = true,
    }) async {
      final (width, dark, rtl) = looks.currentValue!;
      final size = Size(width, 1600);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final cubit = _cubit(server);
      addTearDown(cubit.close);
      await cubit.load();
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
                    value: cubit,
                    child: SectionFormView(
                      episodeId: '7',
                      sectionId: section,
                      canEdit: canEdit,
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

    Future<void> tap(WidgetTester tester, String key) async {
      final f = find.byKey(ValueKey(key));
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    testWidgets('confirm one carried answer, then save', (tester) async {
      final server = _Server();
      await pump(tester, server);
      expect(find.byKey(const ValueKey('to-confirm-16')), findsOneWidget);
      final save = find.byKey(const ValueKey('section-save'));
      expect(tester.widget<NLPrimaryButton>(save).onPressed, isNull);
      await tap(tester, 'confirm-16');
      expect(find.byKey(const ValueKey('to-confirm-16')), findsNothing);
      expect(find.text('Save 1 change'), findsOneWidget);
      await tap(tester, 'section-save');
      expect(server.saved.single.single['confirmed'], true);
      expect(find.byKey(const ValueKey('section-saved')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }, variant: looks);

    testWidgets('confirm all unchanged', (tester) async {
      final server = _Server();
      await pump(tester, server);
      expect(find.text('Confirm all unchanged (1)'), findsOneWidget);
      await tap(tester, 'confirm-all');
      expect(find.byKey(const ValueKey('confirm-all')), findsNothing);
      await tap(tester, 'section-save');
      expect(server.saved, hasLength(1));
    }, variant: looks);

    testWidgets('a skipped answer shows the notice, not Saved', (
      tester,
    ) async {
      final server = _Server()..hides = {'16'};
      final cubit = await pump(tester, server);
      cubit.setAnswer(
        '7',
        '16',
        const FormAnswer(value: 'No', source: 'manual'),
      );
      await tester.pumpAndSettle();
      await tap(tester, 'section-save');
      expect(find.byKey(const ValueKey('section-saved')), findsNothing);
      expect(find.byKey(const ValueKey('section-save-error')), findsOneWidget);
      expect(find.text(answerNotSavedMessage), findsOneWidget);
      expect(find.text('Save 1 change'), findsOneWidget);
    }, variant: looks);

    testWidgets('offline save keeps the answers and says so', (tester) async {
      final server = _Server()
        ..fail = const PatientApiException(PatientApiFailure.offline);
      await pump(tester, server);
      await tap(tester, 'confirm-16');
      await tap(tester, 'section-save');
      expect(find.byKey(const ValueKey('section-save-error')), findsOneWidget);
      expect(find.text('Save 1 change'), findsOneWidget);
    }, variant: looks);

    testWidgets('a national ID of another file opens that file', (
      tester,
    ) async {
      final server = _Server()
        ..fail = const PatientApiException(
          PatientApiFailure.duplicate,
          message: 'This number has a file.',
          card: PatientCard(patientId: '88'),
        );
      await pump(tester, server);
      await tap(tester, 'confirm-16');
      await tap(tester, 'section-save');
      expect(find.text('This number has a file.'), findsWidgets);
      await tap(tester, 'existing-open');
      expect(server.opened, ['88']);
      expect(tester.takeException(), isNull);
    }, variant: looks);

    testWidgets('a locked episode is read-only, with no save bar', (
      tester,
    ) async {
      final server = _Server();
      await pump(tester, server, canEdit: false);
      expect(find.byKey(const ValueKey('section-save')), findsNothing);
      expect(find.byKey(const ValueKey('confirm-16')), findsNothing);
      expect(find.byKey(const ValueKey('confirm-all')), findsNothing);
    }, variant: looks);

    testWidgets('a section locked by the server has no save bar', (
      tester,
    ) async {
      final server = _Server()..locked = true;
      await pump(tester, server, section: '6');
      expect(find.byIcon(Icons.lock_outline_rounded), findsOneWidget);
      expect(find.byKey(const ValueKey('section-save')), findsNothing);
    }, variant: looks);
  });
}
