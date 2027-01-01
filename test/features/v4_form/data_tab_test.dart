import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/data/national_id_repository.dart';
import 'package:egy_akin/features/v4_form/domain/national_id.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab_cubit.dart';
import 'package:egy_akin/features/v4_form/presentation/section_form.dart';
import 'package:flutter_test/flutter_test.dart';

dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

/// The contract form plus an AI-filled answer, an "Others" select, a
/// question type this app does not know and an "All normal" section.
/// Adds the national ID (4) and Age (7) questions to the history section.
var _withNationalId = false;

dynamic _form() {
  final raw = _c('patient-form.json');
  final sections = raw['data']['sections'] as List;
  final history = sections.first as Map;
  if (_withNationalId) {
    (history['questions'] as List).insertAll(0, [
      {'id': 4, 'question': 'National ID', 'type': 'string', 'conditions': []},
      {
        'id': 7,
        'question': 'Age',
        'type': 'string',
        'keyboard_type': 'number',
        'conditions': [],
      },
    ]);
  }
  (history['questions'] as List).addAll([
    {
      'id': 330,
      'question': 'Smoking',
      'type': 'select',
      'values': ['Never', 'Current', 'Others'],
      'mandatory': true,
      'allowed_states': ['unknown', 'declined'],
      'conditions': [],
      'answer': {
        'value': 'Current',
        'state': 'answered',
        'source': 'ai_draft',
        'confirmed': true,
      },
    },
    {
      'id': 999,
      'question': 'Body map',
      'type': 'body_map',
      'mandatory': true,
      'conditions': [],
      'answer': null,
    },
  ]);
  sections.add({
    'id': 50,
    'key': 'exam',
    'name': 'Examination',
    'sort': 8,
    'scope_default': 'episode',
    'allow_all_normal': true,
    'questions': [
      {
        'id': 501,
        'question': 'Edema',
        'type': 'select',
        'values': ['None', 'Mild', 'Severe'],
        'normal_value': 'None',
        'mandatory': true,
        'allowed_states': ['not_assessed'],
        'conditions': [],
        'answer': null,
      },
    ],
  });
  return raw;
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
  const _Look(1280, dark: true),
});

Future<DataTabCubit> _pump(
  WidgetTester tester, {
  bool failFirst = false,
  List<DataEpisode>? episodes,
  bool canEdit = true,
  Set<int> serverLeavesOpen = const {},
  PatientForm? form,
  void Function(BuildContext context, String episodeId)? askReopen,
}) async {
  final look = _looks.currentValue!;
  final size = Size(look.width, 1600);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  var calls = 0;
  final cubit = DataTabCubit(
    askReopen: askReopen,
    loadForm: (id) async {
      calls++;
      if (form != null) return form;
      if (failFirst && calls == 1) throw Exception('offline');
      final raw = _form();
      // The server locks a submitted episode's own sections.
      if (episodes?.any((e) => e.id == id && !e.isOpen) ?? id == '3') {
        for (final s in raw['data']['sections'] as List) {
          s['locked'] =
              s['scope_default'] != 'patient' && !serverLeavesOpen.contains(s['id']);
        }
      }
      return PatientForm.fromResponse(raw);
    },
    episodes:
        episodes ??
        const [
          DataEpisode(id: '7', name: 'AKI · Stage 2', classificationKey: 'aki'),
          DataEpisode(id: '3', name: 'AKI 2024', isOpen: false),
        ],
    activeClassifications: const {'aki'},
  );
  await cubit.load();
  addTearDown(cubit.close);
  await tester.pumpWidget(
    DesktopShellScope(
      active: look.width >= 900,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ],
        child: ScreenUtilInit(
          designSize: responsiveDesignSize(size),
          builder: (_, __) => MaterialApp(
            theme: ThemeData(
              brightness: look.dark ? Brightness.dark : Brightness.light,
            ),
            builder: (context, child) => Directionality(
              textDirection: look.rtl ? TextDirection.rtl : TextDirection.ltr,
              child: child!,
            ),
            home: Scaffold(
              body: BlocProvider.value(
                value: cubit,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: DataTab(canEdit: canEdit, wide: look.width >= 900),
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

Future<void> _openHistory(WidgetTester tester) async {
  final row = find.byKey(const ValueKey('section-row-7-1'));
  await tester.ensureVisible(row);
  await tester.tap(row);
  await tester.pumpAndSettle();
}

Future<void> _openRow(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pumpAndSettle();
}

/// The patient line, without the marks that keep its order in Arabic.
Finder _line(String text) => find.byWidgetPredicate(
  (w) =>
      w is Text && w.data?.replaceAll(RegExp('[\u2068\u2069]'), '') == text,
);

void main() {
  testWidgets('each registry has its own progress, kept fresh without '
      'reading the forms again', (tester) async {
    final cubit = await _pump(
      tester,
      episodes: const [
        DataEpisode(id: '7', name: 'AKI', percent: 9),
        DataEpisode(id: '8', name: 'CKD', percent: 62),
        DataEpisode(id: '9', name: 'Dialysis'),
      ],
    );
    expect(tester.takeException(), isNull);
    Finder inCard(String id, Finder what) => find.descendant(
      of: find.byKey(ValueKey('data-episode-$id')),
      matching: what,
    );
    final progress = find.byKey(const ValueKey('data-episode-progress'));
    expect(inCard('7', find.text('9%')), findsOneWidget);
    expect(inCard('8', find.text('62%')), findsOneWidget);
    expect(progress, findsNWidgets(2));

    final forms = cubit.state.forms;
    await cubit.updateEpisodes(const [
      DataEpisode(id: '7', name: 'AKI', percent: 12),
      DataEpisode(id: '8', name: 'CKD', percent: 62),
      DataEpisode(id: '9', name: 'Dialysis'),
    ], activeClassifications: const {'aki'});
    await tester.pumpAndSettle();
    expect(inCard('7', find.text('12%')), findsOneWidget);
    expect(cubit.state.forms, same(forms));
  }, variant: _looks);

  testWidgets('sections once, episodes, counts and filters', (tester) async {
    final cubit = await _pump(tester);
    expect(tester.takeException(), isNull);

    // Patient-level history once (from the first episode), then episodes.
    expect(find.byKey(const ValueKey('data-patient-sections')), findsOneWidget);
    expect(find.byKey(const ValueKey('section-row-7-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('section-row-3-1')), findsNothing);
    expect(find.byKey(const ValueKey('data-episode-7')), findsOneWidget);
    expect(find.byKey(const ValueKey('section-row-7-6')), findsOneWidget);

    // Submitted episode collapsed with a lock until tapped.
    expect(find.byKey(const ValueKey('section-row-3-6')), findsNothing);
    await tester.tap(find.text('AKI 2024'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('section-row-3-6')), findsOneWidget);

    // History: DM to confirm; Examination: edema missing, counted in the open
    // episode only; smoking AI-filled once.
    expect(find.text('1 to confirm'), findsOneWidget);
    expect(find.text('To confirm (1)'), findsOneWidget);
    expect(find.text('Missing (1)'), findsOneWidget);
    expect(find.text('AI-filled (1)'), findsOneWidget);

    final chip = find.byKey(const ValueKey('data-filter-toConfirm'));
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('section-row-7-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('section-row-7-50')), findsNothing);
    expect(cubit.state.filter, DataFilter.toConfirm);
  }, variant: _looks);

  testWidgets('a section with no answer is never "Complete"', (tester) async {
    final empty = PatientForm.fromResponse({
      'data': {
        'patient_id': 45,
        'episode_id': 7,
        'sections': [
          for (final (id, answer) in [(1, null), (2, 'No')])
            {
              'id': id,
              'name': 'Section $id',
              'scope_default': 'episode',
              'questions': [
                {
                  'id': id * 10,
                  'question': 'Optional $id',
                  'type': 'string',
                  'mandatory': false,
                  'conditions': <Object>[],
                  'answer': answer == null ? null : {'value': answer},
                },
              ],
            },
        ],
      },
    });
    await _pump(tester, form: empty, episodes: const [
      DataEpisode(id: '7', name: 'CKD'),
    ]);
    Finder inRow(String id, String text) => find.descendant(
      of: find.byKey(ValueKey('section-row-7-$id')),
      matching: find.text(text),
    );
    expect(inRow('1', 'Not started'), findsOneWidget);
    expect(inRow('1', 'Complete'), findsNothing);
    expect(inRow('2', 'Complete'), findsOneWidget);
  }, variant: _looks);

  testWidgets('locked answers are not "missing", and the doctor can ask to '
      'reopen', (tester) async {
    String? asked;
    final cubit = await _pump(
      tester,
      askReopen: (_, id) => asked = id,
      episodes: const [
        DataEpisode(
          id: '7',
          name: 'AKI',
          isOpen: false,
          canRequestReopen: true,
        ),
      ],
    );
    // A filter that would show nothing is not offered.
    expect(find.textContaining('Missing ('), findsNothing);
    cubit.showEpisode('7');
    await tester.pumpAndSettle();
    expect(find.text('1 left empty'), findsOneWidget);
    expect(find.text('1 missing'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('reopen-ask-7')));
    expect(asked, '7');

    // Inside a locked section too.
    asked = null;
    final row = find.byKey(const ValueKey('section-row-7-6'));
    await tester.ensureVisible(row);
    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reopen-ask-7')).last);
    expect(asked, '7');
    if (_looks.currentValue!.width < 900) {
      await tester.tap(find.byKey(const ValueKey('nl-page-back')));
      await tester.pumpAndSettle();
    }

    await cubit.updateEpisodes([
      DataEpisode(
        id: '7',
        name: 'AKI',
        isOpen: false,
        reopenRequestedAt: DateTime(2026, 12, 24),
      ),
    ], activeClassifications: const {'aki'});
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('reopen-ask-7')), findsNothing);
    expect(find.byKey(const ValueKey('reopen-waiting-7')), findsWidgets);
  }, variant: _looks);

  testWidgets('coming for one registry opens its card and scrolls to it', (
    tester,
  ) async {
    final cubit = await _pump(tester);
    cubit.setFilter(DataFilter.toConfirm);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('section-row-3-6')), findsNothing);
    cubit.showEpisode('3');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('section-row-3-6')), findsOneWidget);
    expect(cubit.state.focusEpisodeId, isNull);
    expect(tester.takeException(), isNull);
  }, variant: _looks);

  testWidgets('desktop: a section picked far down opens where the doctor is', (
    tester,
  ) async {
    if (_looks.currentValue!.width < 900) return;
    await _pump(tester);
    tester.view.physicalSize = const Size(1280, 300);
    await tester.pumpAndSettle();
    final page = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    page.jumpTo(page.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(page.pixels, greaterThan(100));
    await _openRow(tester, 'section-row-7-6');

    final title = find.byKey(const ValueKey('data-open-title'));
    expect(tester.getTopLeft(title).dy, inInclusiveRange(0, 60));

    // Back up the page: no empty space is left above the form.
    page.jumpTo(0);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(title).dy, inInclusiveRange(0, 60));
  }, variant: _looks);

  testWidgets('a section page says whose answers these are', (tester) async {
    final cubit = await _pump(tester);
    cubit.patient = (name: 'Ahmed Ali', age: 58);
    if (_looks.currentValue!.width >= 900) return;
    await _openHistory(tester);
    // Asked once per patient: no registry in the line.
    expect(_line('Ahmed Ali · 58 y'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('nl-page-back')));
    await tester.pumpAndSettle();
    final row = find.byKey(const ValueKey('section-row-7-6'));
    await tester.ensureVisible(row);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(_line('Ahmed Ali · 58 y · AKI · Stage 2'), findsOneWidget);
  }, variant: _looks);

  testWidgets('a submitted episode leaves patient-level sections editable', (
    tester,
  ) async {
    final cubit = await _pump(
      tester,
      episodes: const [DataEpisode(id: '7', name: 'AKI', isOpen: false)],
    );
    expect(cubit.canEditSection('7', '1'), isTrue);
    expect(cubit.canEditSection('7', '6'), isFalse);

    bool canEdit() => tester
        .widget<SectionFormView>(find.byType(SectionFormView))
        .canEdit;
    await _openHistory(tester);
    expect(canEdit(), isTrue);
    if (_looks.currentValue!.width < 900) {
      await tester.tap(find.byKey(const ValueKey('nl-page-back')));
      await tester.pumpAndSettle();
    }
    // "AKI" is also an option of Provisional diagnosis in the open section.
    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('data-episode-7')),
        matching: find.text('AKI'),
      ),
    );
    await tester.pumpAndSettle();
    final lab = find.byKey(const ValueKey('section-row-7-6'));
    await tester.ensureVisible(lab);
    await tester.tap(lab);
    await tester.pumpAndSettle();
    expect(canEdit(), isFalse);
  }, variant: _looks);

  testWidgets('after the submit, a section the server leaves open is '
      'editable', (tester) async {
    final cubit = await _pump(
      tester,
      episodes: const [DataEpisode(id: '7', name: 'AKI', isOpen: false)],
      serverLeavesOpen: {50},
    );
    expect(cubit.canEditSection('7', '50'), isTrue);
    expect(cubit.canEditSection('7', '6'), isFalse);
    expect(cubit.isEpisodeLocked('7'), isTrue);
    await tester.tap(find.text('AKI'));
    await tester.pumpAndSettle();
    final row = find.byKey(const ValueKey('section-row-7-50'));
    await tester.ensureVisible(row);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('all-normal-50')), findsOneWidget);
  }, variant: _looks);

  testWidgets('an episode ended without a submit is not locked', (
    tester,
  ) async {
    final cubit = await _pump(
      tester,
      episodes: const [DataEpisode(id: '7', name: 'CKD', isOpen: false)],
      serverLeavesOpen: {6, 40, 50},
    );
    expect(cubit.isEpisodeLocked('7'), isFalse);
    expect(find.byIcon(Icons.lock_outline_rounded), findsNothing);
  }, variant: _looks);

  testWidgets('search jumps to the question', (tester) async {
    await _pump(tester);
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('data-search')),
        matching: find.byType(TextFormField),
      ),
      'creat',
    );
    await tester.pumpAndSettle();
    // Creatinine is an episode question: one hit per episode.
    expect(find.byKey(const ValueKey('search-hit-7-71')), findsOneWidget);
    expect(find.byKey(const ValueKey('search-hit-3-71')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('search-hit-7-71')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('v4-question-71')), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Phone: the section opened as its own page; go back to the tab.
    if (_looks.currentValue!.width < 900) {
      await tester.tap(find.byKey(const ValueKey('nl-page-back')));
      await tester.pumpAndSettle();
    }
    await tester.enterText(
      find
          .descendant(
            of: find.byKey(const ValueKey('data-search')),
            matching: find.byType(TextFormField),
          )
          .first,
      'zzzz',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('search-empty')), findsOneWidget);

    // The cross empties it and the sections are back.
    await tester.tap(find.byKey(const ValueKey('data-search-clear')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('search-empty')), findsNothing);
    expect(find.byKey(const ValueKey('data-search-clear')), findsNothing);
    expect(find.byKey(const ValueKey('section-row-7-1')), findsOneWidget);
  }, variant: _looks);

  testWidgets('section form: show-if, AI tag, unknown type, other answer', (
    tester,
  ) async {
    final cubit = await _pump(tester);
    await _openHistory(tester);

    // DM = Yes (carried, unconfirmed) → duration shown with its reason.
    expect(find.byKey(const ValueKey('to-confirm-16')), findsOneWidget);
    expect(find.byKey(const ValueKey('v4-question-310')), findsOneWidget);
    expect(find.byKey(const ValueKey('shown-because-310')), findsOneWidget);
    expect(find.byKey(const ValueKey('ai-tag-330')), findsOneWidget);
    expect(find.byKey(const ValueKey('update-app-999')), findsOneWidget);
    expect(find.text('Update the app to answer this'), findsOneWidget);

    // DM = No hides the duration at once; editing confirms the pre-fill.
    await tester.tap(find.byKey(const ValueKey('option-16-No')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('v4-question-310')), findsNothing);
    expect(find.byKey(const ValueKey('to-confirm-16')), findsNothing);
    expect(cubit.state.drafts['7']!['16']!.value, 'No');

    // Editing an AI answer drops the tag.
    final never = find.byKey(const ValueKey('option-330-Never'));
    await tester.ensureVisible(never);
    await tester.pumpAndSettle();
    await tester.tap(never);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('ai-tag-330')), findsNothing);

    // "Others" opens its text field.
    await tester.tap(find.byKey(const ValueKey('option-330-Others')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('other-text-330')), findsOneWidget);

    // Other answer → Declined, shown as a chip, counted as answered.
    final other = find.byKey(const ValueKey('other-answer-330'));
    await tester.ensureVisible(other);
    await tester.tap(other);
    await tester.pumpAndSettle();
    final declined = find.byKey(const ValueKey('state-option-declined'));
    await tester.ensureVisible(declined);
    await tester.pumpAndSettle();
    await tester.tap(declined);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('state-chip-330')), findsOneWidget);
    expect(cubit.state.drafts['7']!['330']!.state, 'declined');
    expect(tester.takeException(), isNull);
  }, variant: _looks);

  testWidgets('answers of questions no longer asked are read only', (
    tester,
  ) async {
    final cubit = await _pump(tester);
    await _openHistory(tester);

    expect(find.byKey(const ValueKey('old-answers-1')), findsOneWidget);
    expect(find.text('Smoking before 2020'), findsOneWidget);
    expect(find.byKey(const ValueKey('other-answer-331')), findsNothing);
    // The answer is a line of text: there is nothing to press.
    expect(find.byKey(const ValueKey('option-331-No')), findsNothing);
    expect(find.byKey(const ValueKey('read-only-331')), findsOneWidget);
    expect(cubit.state.drafts['7'] ?? const {}, isEmpty);

    final section = cubit.state.formOf('7')!.sections.first;
    expect(section.allQuestions.map((q) => q.id), isNot(contains('331')));
    expect(section.withAnswers(const {}).oldAnswers, hasLength(1));
    expect(tester.takeException(), isNull);
  }, variant: _looks);

  testWidgets('All normal fills empty answers and Undo clears them', (
    tester,
  ) async {
    final cubit = await _pump(tester);
    final row = find.byKey(const ValueKey('section-row-7-50'));
    await tester.ensureVisible(row);
    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('all-normal-50')));
    await tester.pumpAndSettle();
    expect(cubit.state.drafts['7']!['501']!.value, 'None');
    expect(find.text('Set by All normal'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(cubit.state.drafts['7']!.containsKey('501'), isFalse);
  }, variant: _looks);

  testWidgets('a submitted episode opens read-only', (tester) async {
    await _pump(tester);
    await tester.tap(find.text('AKI 2024'));
    await tester.pumpAndSettle();
    final row = find.byKey(const ValueKey('section-row-3-50'));
    await tester.ensureVisible(row);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('all-normal-50')), findsNothing);
    expect(find.byKey(const ValueKey('other-answer-501')), findsNothing);
  }, variant: _looks);

  testWidgets('a failed episode retries on its own', (tester) async {
    final cubit = await _pump(
      tester,
      failFirst: true,
      episodes: const [DataEpisode(id: '7', name: 'AKI')],
    );
    expect(find.byKey(const ValueKey('data-retry')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('data-retry')));
    await tester.pumpAndSettle();
    expect(cubit.state.formOf('7'), isNotNull);
    expect(find.byKey(const ValueKey('section-row-7-1')), findsOneWidget);
  }, variant: _looks);

  test('SectionFormPage keeps the cubit it is given', () {
    final cubit = DataTabCubit(
      loadForm: (_) async => PatientForm.fromResponse(_form()),
      episodes: const [DataEpisode(id: '7', name: 'AKI')],
    );
    final page = SectionFormPage(
      cubit: cubit,
      episodeId: '7',
      sectionId: '1',
      title: 'History',
    );
    expect(page.cubit, same(cubit));
    cubit.close();
  });

  testWidgets('national ID fills Age as the doctor types', (tester) async {
    _withNationalId = true;
    sl.registerSingleton<NationalIdRepository>(_IdRepo());
    addTearDown(() {
      _withNationalId = false;
      sl.unregister<NationalIdRepository>();
    });
    final cubit = await _pump(tester);
    await _openHistory(tester);
    final field = find.descendant(
      of: find.byKey(const ValueKey('national-id-field')),
      matching: find.byType(EditableText),
    );
    await tester.ensureVisible(field);
    await tester.enterText(field, '29001010123456');
    await tester.pumpAndSettle();
    expect(cubit.state.drafts['7']!['4']!.value, '29001010123456');
    expect(cubit.state.drafts['7']!['7']!.value, '36');
  }, variant: _looks);
}

class _IdRepo implements NationalIdRepository {
  @override
  Future<NationalIdResult?> parse(String nationalId) async =>
      NationalIdResult.fromResponse({
        'value': true,
        'data': {
          'valid': true,
          'age': 36,
          'gender': 'Male',
          'governorate_code': '88',
          'governorate': null,
        },
      });
}
