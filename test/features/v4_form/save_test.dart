import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab_cubit.dart';
import 'package:egy_akin/features/v4_form/presentation/section_form.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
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
  int loads = 0;
  Object? fail;
  bool locked = false;

  Future<PatientForm> load(String _) async {
    loads++;
    return _form(locked: locked);
  }

  Future<AnswersSaveResult> save(List<Map<String, dynamic>> items) async {
    saved.add(items);
    if (fail != null) throw fail!;
    return AnswersSaveResult.fromResponse(_c('patient-answers-save.json'));
  }
}

DataTabCubit _cubit(_Server server, {List<AnswersSaveResult>? results}) =>
    DataTabCubit(
      loadForm: server.load,
      episodes: const [DataEpisode(id: '7', name: 'AKI')],
      saveAnswers: server.save,
      onSaved: results?.add,
      track: (e, p) => server.events.add('$e $p'),
    );

void main() {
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
      ..fail = const PatientApiException(PatientApiFailure.forbidden);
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

    testWidgets('offline save keeps the answers and says so', (tester) async {
      final server = _Server()
        ..fail = const PatientApiException(PatientApiFailure.offline);
      await pump(tester, server);
      await tap(tester, 'confirm-16');
      await tap(tester, 'section-save');
      expect(find.byKey(const ValueKey('section-save-error')), findsOneWidget);
      expect(find.text('Save 1 change'), findsOneWidget);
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
