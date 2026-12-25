import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/services/kept_drafts.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab_cubit.dart';
import 'package:egy_akin/features/v4_form/presentation/section_form.dart';
import 'package:egy_akin/features/v4_form/presentation/unsaved_changes_guard.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_v4.dart';
import 'package:egy_akin/features/v4_patient_file/data/patient_file_repository.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_overview.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_summary.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/patient_file_cubit.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/patient_file_screen.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/v4_patient_file_page.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../app/services/session_vault_test.dart' show FakeSecretStore;
import '../desktop_harness.dart';

dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

const _aki = DataEpisode(id: '7', name: 'AKI');
const _ckd = DataEpisode(id: '9', name: 'CKD');
const _no = FormAnswer(value: 'No', source: 'manual');

/// Question 16 sits in section 1, 71 in section 6.
String _sectionOf(PatientForm f, String question) =>
    f.sections.firstWhere((s) => s.allQuestions.any((q) => q.id == question)).id;

class _Repo implements PatientFileRepository {
  /// Left out of the overview until the doctor adds it.
  bool withAki = false;

  @override
  Future<PatientOverview> overview(String patientId) async {
    final body = _c('patient-overview-owner.json') as Map;
    final episodes = body['data']['episodes'] as List;
    if (!withAki) episodes.removeWhere((e) => e['id'] == 9);
    return PatientOverview.fromResponse(body);
  }

  @override
  Future<List<JourneyItem>> journey(String patientId) async => const [];

  @override
  Future<PatientSummary> summary(String patientId) async =>
      throw Exception('no summary yet');

  @override
  Future<List<PatientFileItem>> files(String patientId) async => const [];
}

class _Api implements PatientApiV4 {
  @override
  Future<PatientForm> form(String patientId, {String? episodeId}) async =>
      PatientForm.fromResponse(_c('patient-form.json'));

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

void main() {
  group('updateEpisodes', () {
    late List<String> loads;
    DataTabCubit make(List<DataEpisode> episodes) {
      loads = [];
      return DataTabCubit(
        loadForm: (id) async {
          loads.add(id);
          return PatientForm.fromResponse(_c('patient-form.json'));
        },
        saveAnswers: (_) async => const AnswersSaveResult(),
        episodes: episodes,
      );
    }

    test('a new episode loads and the edits stay', () async {
      final c = make(const [_aki]);
      await c.load();
      c.setAnswer('7', '71', const FormAnswer(value: '2'));
      await c.updateEpisodes(
        const [_ckd, _aki],
        activeClassifications: {'ckd'},
      );
      expect(c.isClosed, isFalse);
      expect(c.state.formOf('9'), isNotNull);
      expect(c.state.drafts['7']?['71']?.value, '2');
      expect(c.activeClassifications, {'ckd'});
      // Patient-level sections stay on the episode that showed them.
      expect(c.state.patientLevelEpisodeId, '7');
      await c.close();
    });

    test('nothing changed: nothing is read again', () async {
      final c = make(const [_aki, _ckd]);
      await c.load();
      loads.clear();
      await c.updateEpisodes(
        const [_aki, _ckd],
        activeClassifications: const {},
      );
      expect(loads, isEmpty);
      await c.close();
    });

    test('a submitted episode is read again (its lock)', () async {
      final c = make(const [_aki, _ckd]);
      await c.load();
      loads.clear();
      await c.updateEpisodes(const [
        DataEpisode(id: '7', name: 'AKI', isOpen: false),
        _ckd,
      ], activeClassifications: const {});
      expect(loads.toSet(), {'7', '9'});
      expect(c.state.episodes.map((e) => e.id), ['9', '7']);
      expect(c.state.patientLevelEpisodeId, '7');
      await c.close();
    });

    test('a removed episode goes, its patient-level edits move', () async {
      final c = make(const [_aki, _ckd]);
      await c.load();
      final form = c.state.formOf('7')!;
      final patientLevel = form.sections
          .where((s) => s.isPatientLevel)
          .expand((s) => s.allQuestions)
          .first
          .id;
      final own = form.sections
          .where((s) => !s.isPatientLevel)
          .expand((s) => s.allQuestions)
          .first
          .id;
      c
        ..setAnswer('7', patientLevel, _no)
        ..setAnswer('7', own, _no);
      await c.updateEpisodes(const [_ckd], activeClassifications: const {});
      expect(c.state.forms.keys, ['9']);
      expect(c.state.drafts.keys, ['9']);
      expect(c.state.drafts['9']!.keys, [patientLevel]);
      expect(c.state.patientLevelEpisodeId, '9');
      await c.close();
    });
  });

  test('hasUnsaved counts only what a save would send', () async {
    final c = DataTabCubit(
      loadForm: (_) async =>
          PatientForm.fromResponse(_c('patient-form.json')),
      saveAnswers: (_) async => const AnswersSaveResult(),
      episodes: const [_aki],
    );
    await c.load();
    expect(c.hasUnsaved, isFalse);
    // 310 shows only when 16 is Yes: with No it is hidden, never sent.
    c.setAnswer('7', '16', _no);
    expect(c.hasUnsaved, isTrue);
    await c.saveSection('7', '1');
    expect(c.hasUnsaved, isFalse);
    await c.close();
  });

  group('saveAll', () {
    late List<List<Map<String, dynamic>>> sent;
    var locked = false;
    Object? fail;
    DataTabCubit make() {
      sent = [];
      locked = false;
      fail = null;
      return DataTabCubit(
        loadForm: (_) async {
          final raw = _c('patient-form.json');
          if (locked) {
            for (final s in raw['data']['sections'] as List) {
              if (s['id'] == 6) s['locked'] = true;
            }
          }
          return PatientForm.fromResponse(raw);
        },
        saveAnswers: (items) async {
          sent.add(items);
          if (fail != null) throw fail!;
          return const AnswersSaveResult();
        },
        episodes: const [_ckd, _aki],
      );
    }

    test('saves every section with edits', () async {
      final c = make();
      await c.load();
      c
        ..setAnswer('9', '16', _no)
        ..setAnswer('7', '71', const FormAnswer(value: '2'));
      expect(await c.saveAll(), isTrue);
      expect(sent.map((i) => i.single['question_id']).toSet(), {'16', '71'});
      expect(c.hasUnsaved, isFalse);
      await c.close();
    });

    test('for one episode: its own and the patient-level sections', () async {
      final c = make();
      await c.load();
      expect(c.sectionWithQuestion('9', '16')!.isPatientLevel, isTrue);
      c
        ..setAnswer('9', '16', _no)
        ..setAnswer('9', '71', const FormAnswer(value: '1'))
        ..setAnswer('7', '71', const FormAnswer(value: '2'));
      expect(await c.saveAll(forEpisode: '7'), isTrue);
      expect(
        [for (final i in sent) (i.single['episode_id'], i.single['question_id'])]
            .toSet(),
        {('9', '16'), ('7', '71')},
      );
      expect(c.hasUnsaved, isTrue);
      await c.close();
    });

    test('a failed save keeps the edit and says so', () async {
      final c = make();
      await c.load();
      c.setAnswer('7', '71', const FormAnswer(value: '2'));
      fail = const PatientApiException(PatientApiFailure.offline);
      expect(await c.saveAll(), isFalse);
      expect(c.state.drafts['7']?['71']?.value, '2');
      await c.close();
    });

    test('an edit of a section locked meanwhile goes, with a line', () async {
      final c = make();
      await c.load();
      c
        ..setAnswer('9', '16', _no)
        ..setAnswer('7', '71', const FormAnswer(value: '2'));
      locked = true;
      await c.refreshForms();
      expect(c.state.drafts['7'], isEmpty);
      expect(c.state.messages['7']?['71']?.text, answerLockedMessage);
      expect(c.state.drafts['9']?['16']?.value, 'No');
      await c.close();
    });
  });

  testWidgets('the app going to the background saves the edits of a file, '
      'not of one section', (tester) async {
    final sent = <Object>[];
    final cubit = DataTabCubit(
      loadForm: (_) async =>
          PatientForm.fromResponse(_c('patient-form.json')),
      saveAnswers: (items) async {
        sent.add(items);
        return const AnswersSaveResult();
      },
      episodes: const [_aki],
    );
    addTearDown(cubit.close);
    await cubit.load();
    Future<void> background() async {
      for (final s in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(
      UnsavedChangesGuard(
        key: const ValueKey('section'),
        cubit: cubit,
        section: (episodeId: '7', sectionId: '1'),
        child: const SizedBox(),
      ),
    );
    cubit.setAnswer('7', '16', _no);
    await background();
    expect(sent, isEmpty);

    await tester.pumpWidget(
      UnsavedChangesGuard(
        key: const ValueKey('file'),
        cubit: cubit,
        child: const SizedBox(),
      ),
    );
    await background();
    expect(sent, hasLength(1));
    expect(cubit.hasUnsaved, isFalse);
    await background();
    expect(sent, hasLength(1), reason: 'nothing left to save');
  });

  testWidgets('a section page asks before it closes with edits', (
    tester,
  ) async {
    final cubit = DataTabCubit(
      loadForm: (_) async =>
          PatientForm.fromResponse(_c('patient-form.json')),
      saveAnswers: (_) async => const AnswersSaveResult(),
      episodes: const [_aki],
    );
    addTearDown(cubit.close);
    await cubit.load();
    await pumpDesktop(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => SectionFormPage(
                cubit: cubit,
                episodeId: '7',
                sectionId: _sectionOf(cubit.state.formOf('7')!, '16'),
                title: 'History',
              ),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );
    final back = find.byKey(const ValueKey('nl-page-back'));
    final dialog = find.byKey(const ValueKey('nl-question'));

    // No edits: closes at once.
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
    expect(back, findsNothing);

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    cubit.setAnswer('7', '16', _no);
    await tester.pumpAndSettle();
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(dialog, findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nl-question-no')));
    await tester.pumpAndSettle();
    expect(back, findsOneWidget);

    await tester.tap(back);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nl-question-yes')));
    await tester.pumpAndSettle();
    expect(back, findsNothing);
    // The edit waits in the file.
    expect(cubit.state.drafts['7']?['16']?.value, 'No');
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('the desktop sidebar asks before it closes a page with edits', (
    tester,
  ) async {
    final cubit = DataTabCubit(
      loadForm: (_) async =>
          PatientForm.fromResponse(_c('patient-form.json')),
      saveAnswers: (_) async => const AnswersSaveResult(),
      episodes: const [_aki],
    );
    addTearDown(cubit.close);
    await cubit.load();
    await pumpDesktop(
      tester,
      UnsavedChangesGuard(cubit: cubit, child: const Text('file')),
    );
    final shell = DesktopShellController.instance;
    final dialog = find.byKey(const ValueKey('nl-question'));
    var left = 0;
    Future<void> leave() async {
      shell.leavePages(() => left++);
      await tester.pumpAndSettle();
    }

    await leave();
    expect(left, 1, reason: 'no edits: at once');

    cubit.setAnswer('7', '16', _no);
    await tester.pumpAndSettle();
    await leave();
    expect(dialog, findsOneWidget);
    // A second click while the question is open asks nothing more.
    await leave();
    expect(dialog, findsOneWidget);
    expect(left, 1);
    await tester.tap(find.byKey(const ValueKey('nl-question-no')));
    await tester.pumpAndSettle();
    expect(left, 1);

    await leave();
    await tester.tap(find.byKey(const ValueKey('nl-question-yes')));
    await tester.pumpAndSettle();
    expect(left, 2);
    expect(dialog, findsNothing);

    // The page is gone: it asks no more.
    await tester.pumpWidget(const SizedBox());
    await leave();
    expect(left, 3);
  }, variant: desktopWidths);

  testWidgets('answers of a session that ended are back when the file opens', (
    tester,
  ) async {
    final store = FakeSecretStore();
    sl.registerSingleton<KeptDrafts>(
      KeptDrafts(store: store, doctorId: () async => 5),
    );
    addTearDown(sl.unregister<KeptDrafts>);
    await pumpDesktop(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => V4PatientFilePage(
                patientId: '45',
                repository: _Repo(),
                api: _Api(),
                openSections: () {},
              ),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );
    final notice = find.byKey(const ValueKey('put-back-notice'));
    Future<DataTabCubit> openData() async {
      await tester.tap(find.text('Data'));
      await tester.pumpAndSettle();
      return tester
          .element(find.byKey(const ValueKey('data-episode-7')))
          .read<DataTabCubit>();
    }

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(notice, findsNothing);
    (await openData()).setAnswer('7', '16', _no);
    await tester.pumpAndSettle();

    // Signed out by the server: the page goes without a question.
    final navigator = tester.state<NavigatorState>(find.byType(Navigator).last);
    navigator.pop();
    await tester.pumpAndSettle();
    expect(store.values.keys, ['5|file:45']);

    // Told on whatever tab the file opens.
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(notice, findsOneWidget);
    expect((await openData()).state.drafts['7']?['16']?.value, 'No');
    expect(tester.takeException(), isNull);

    // Left without saving: gone for good.
    await navigator.maybePop();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('nl-question-yes')));
    await tester.pumpAndSettle();
    expect(find.byType(PatientFileScreen), findsNothing);
    expect(store.values, isEmpty);
  }, variant: desktopWidths);

  testWidgets('the file keeps its form when an episode is added, and asks '
      'before it closes with edits', (tester) async {
    final repo = _Repo();
    await pumpDesktop(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => V4PatientFilePage(
                patientId: '45',
                repository: repo,
                api: _Api(),
                openSections: () {},
              ),
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Data'));
    await tester.pumpAndSettle();
    final cubit = tester
        .element(find.byKey(const ValueKey('data-episode-7')))
        .read<DataTabCubit>();
    expect(find.byKey(const ValueKey('data-episode-9')), findsNothing);
    cubit.setAnswer('7', '16', _no);

    repo.withAki = true;
    await tester
        .element(find.byType(PatientFileScreen))
        .read<PatientFileCubit>()
        .refresh();
    await tester.pumpAndSettle();
    expect(cubit.isClosed, isFalse);
    expect(cubit.state.drafts['7']?['16']?.value, 'No');
    expect(find.byKey(const ValueKey('data-episode-9')), findsOneWidget);

    final navigator = tester.state<NavigatorState>(find.byType(Navigator).last);
    await navigator.maybePop();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('nl-question')), findsOneWidget);
    expect(find.byType(PatientFileScreen), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nl-question-yes')));
    await tester.pumpAndSettle();
    expect(find.byType(PatientFileScreen), findsNothing);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);
}
