import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/data/national_id_repository.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/domain/national_id.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab_cubit.dart';
import 'package:egy_akin/features/v4_form/presentation/section_form.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

/// Typing in a box must never build it again: a new box has no cursor, and
/// the rest of the number goes nowhere (1.4 was saved as 1).
Map<String, dynamic> _q(
  int id,
  String name,
  String type, [
  Map<String, dynamic> more = const {},
]) => {
  'id': id,
  'question': name,
  'type': type,
  'conditions': <dynamic>[],
  'allowed_states': <String>[],
  'answer': null,
  ...more,
};

Map<String, dynamic> _answer(String value, String source, bool confirmed) => {
  'value': value,
  'state': 'answered',
  'source': source,
  'confirmed': confirmed,
};

const _states = {
  'allowed_states': ['unknown', 'not_assessed'],
};
const _number = {'keyboard_type': 'number', 'unit': 'mg/dL'};
const _units = {
  'units': [
    {'unit': 'mg/dL', 'factor': 1},
    {'unit': 'µmol/L', 'factor': 0.0113},
  ],
};

PatientForm _form() => PatientForm.fromResponse({
  'data': {
    'sections': [
      {
        'id': 1,
        'key': 'labs',
        'name': 'Labs',
        'sort': 1,
        'scope_default': 'episode',
        'questions': [
          _q(4, 'National ID', 'string'),
          _q(7, 'Age', 'string', _number),
          _q(10, 'Shown by the last box', 'string', {
            'conditions': [
              {
                'group_no': 1,
                'depends_on_question_id': 30,
                'operator': 'answered',
              },
            ],
          }),
          _q(11, 'Text', 'string'),
          _q(12, 'Text with other answers', 'string', _states),
          _q(13, 'Number', 'string', _number),
          _q(14, 'Number with other answers', 'string', {
            ..._number,
            ..._states,
          }),
          _q(15, 'Number with units', 'string', {..._number, ..._units}),
          _q(16, 'From AI', 'string', {
            ..._number,
            'answer': _answer('9', 'ai_draft', true),
          }),
          _q(17, 'Carried', 'string', {
            ..._number,
            'answer': _answer('9', 'carried', false),
          }),
          _q(18, 'Set by All normal', 'string'),
          _q(19, 'Others text', 'select', {
            'values': ['A', 'Others'],
            'answer': _answer('Others', 'manual', true),
          }),
          _q(30, 'Last box', 'string', _number),
        ],
      },
    ],
  },
});

class _SlowIds implements NationalIdRepository {
  final answer = Completer<NationalIdResult?>();

  @override
  Future<NationalIdResult?> parse(String nationalId) => answer.future;
}

Future<DataTabCubit> _pump(WidgetTester tester, double width) async {
  final size = Size(width, 3000);
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final cubit = DataTabCubit(
    loadForm: (_) async => _form(),
    episodes: const [DataEpisode(id: '7', name: 'AKI')],
    answerHistory: (_) async => const [],
    saveAnswers: (_) async => throw UnimplementedError(),
  );
  await cubit.load();
  addTearDown(cubit.close);
  await tester.pumpWidget(
    DesktopShellScope(
      active: width >= 900,
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeBloc>(create: (_) => ThemeBloc()),
          BlocProvider<LocalizationBloc>(create: (_) => LocalizationBloc()),
        ],
        child: ScreenUtilInit(
          designSize: responsiveDesignSize(size),
          builder: (_, __) => MaterialApp(
            home: Scaffold(
              body: BlocProvider.value(
                value: cubit,
                child: const SingleChildScrollView(
                  child: SectionFormView(episodeId: '7', sectionId: '1'),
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

Finder _box(String key) => find.descendant(
  of: find.byKey(ValueKey(key)),
  matching: find.byType(EditableText),
);

/// One key after the other, as a keyboard does: into the box that has the
/// cursor, and nowhere when none has it.
Future<void> _type(WidgetTester tester, String text) async {
  for (final char in text.split('')) {
    final focused = FocusManager.instance.primaryFocus?.context
        ?.findAncestorStateOfType<EditableTextState>();
    if (focused == null) return;
    final now = focused.textEditingValue.text + char;
    tester.testTextInput.updateEditingValue(
      TextEditingValue(
        text: now,
        selection: TextSelection.collapsed(offset: now.length),
      ),
    );
    await tester.pumpAndSettle();
  }
}

void main() {
  final sizes = ValueVariant<double>({390, 1280});
  String? value(DataTabCubit c, int id) =>
      '${c.state.drafts['7']?['$id']?.value}';

  for (final (id, key, kind) in [
    (11, 'text-11', 'an empty text'),
    (12, 'text-12', 'an empty text with "Other answer"'),
    (13, 'smart-number-13', 'an empty number'),
    (14, 'smart-number-14', 'an empty number with "Other answer"'),
    (15, 'smart-number-15', 'an empty number with units'),
    (30, 'smart-number-30', 'a box that shows another one above it'),
  ]) {
    testWidgets('$kind keeps every character', (tester) async {
      final cubit = await _pump(tester, sizes.currentValue!);
      await tester.tap(_box(key));
      await tester.pump();
      await _type(tester, '1.4');
      expect(value(cubit, id), '1.4');
    }, variant: sizes);
  }

  // In a browser with a screen reader the box is an element of the page: a
  // new parent there makes a new element, and the cursor is gone.
  testWidgets('for a screen reader the box stays in its place', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, sizes.currentValue!);
    List<int> place(String key) {
      final ids = <int>[];
      for (
        SemanticsNode? node = tester.getSemantics(_box(key));
        node != null;
        node = node.parent
      ) {
        ids.add(node.id);
      }
      return ids;
    }

    for (final key in ['text-12', 'smart-number-14', 'smart-number-15']) {
      final before = place(key);
      await tester.tap(_box(key));
      await tester.pump();
      await _type(tester, '1.4');
      expect(place(key), before, reason: key);
    }
    handle.dispose();
  }, variant: sizes);

  for (final (id, kind) in [(16, 'an AI answer'), (17, 'a carried answer')]) {
    testWidgets('$kind takes more than one character', (tester) async {
      final cubit = await _pump(tester, sizes.currentValue!);
      await tester.tap(_box('smart-number-$id'));
      await tester.pump();
      await _type(tester, '.25');
      expect(value(cubit, id), '9.25');
    }, variant: sizes);
  }

  testWidgets('an answer set by All normal takes more than one character', (
    tester,
  ) async {
    final cubit = await _pump(tester, sizes.currentValue!);
    cubit.setAnswer(
      '7',
      '18',
      const FormAnswer(value: 'Clear', source: allNormalSource),
    );
    await tester.pumpAndSettle();
    await tester.tap(_box('text-18'));
    await tester.pump();
    await _type(tester, 'abc');
    expect(value(cubit, 18), endsWith('abc'));
  }, variant: sizes);

  testWidgets('the text of Others keeps every character', (tester) async {
    final cubit = await _pump(tester, sizes.currentValue!);
    await tester.tap(_box('other-text-19'));
    await tester.pump();
    await _type(tester, 'abc');
    expect(cubit.state.drafts['7']!['19']!.other, 'abc');
  }, variant: sizes);

  testWidgets('what the national ID fills never stops the typing elsewhere', (
    tester,
  ) async {
    final ids = _SlowIds();
    sl.registerSingleton<NationalIdRepository>(ids);
    addTearDown(() => sl.unregister<NationalIdRepository>());
    final cubit = await _pump(tester, sizes.currentValue!);
    await tester.tap(_box('national-id-field'));
    await tester.pump();
    await _type(tester, '29001010123456');
    expect(value(cubit, 4), '29001010123456');
    await tester.tap(_box('text-11'));
    await tester.pump();
    await _type(tester, 'ab');
    ids.answer.complete(
      NationalIdResult.fromResponse({
        'value': true,
        'data': {'valid': true, 'age': 36, 'gender': 'Male'},
      }),
    );
    await tester.pumpAndSettle();
    await _type(tester, 'cd');
    expect(value(cubit, 11), 'abcd');
    expect(
      tester.widget<EditableText>(_box('smart-number-7')).controller.text,
      '36',
    );
  }, variant: sizes);
}
