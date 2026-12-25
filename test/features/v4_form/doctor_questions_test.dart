// The doctor's question changes (Q-6): units, option words, "Others",
// ICD-10, Country and Governorate, automatic diagnoses, the desktop layout
// and the save status, over the contract form.
import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/domain/form_status.dart';
import 'package:egy_akin/features/v4_form/domain/reading_moment.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab_cubit.dart';
import 'package:egy_akin/features/v4_form/presentation/section_form.dart';
import 'package:egy_akin/features/v4_form/presentation/widgets/v4_question_field.dart';
import 'package:egy_akin/features/v4_lookup/dictionary_lookup.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _body() =>
    jsonDecode(
          File(
            'test/fixtures/api/v4/contract/patient-form.json',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>;

PatientForm _form() => PatientForm.fromResponse(_body());

FormQuestion _q(String id) =>
    _form().allQuestions.firstWhere((q) => q.id == id);

const _mgdl = {'unit': 'mg/dL', 'factor': 1, 'is_main': true};
const _umol = {'unit': 'µmol/L', 'factor': 0.0113, 'is_main': false};

/// A single number with two units, as a new or an older server sends it.
FormQuestion _number({bool oldServer = false, Object? answer}) =>
    FormQuestion.fromJson({
      'id': 900,
      'question': 'Creatinine at discharge',
      'type': 'string',
      'keyboard_type': 'number',
      'unit': 'mg/dL',
      'units': [_mgdl, _umol],
      'hard_max': 40,
      if (!oldServer) 'option_labels': null,
      'answer': answer,
    })!;

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Size size = const Size(390, 1400),
}) async {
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
          home: NewLookTheme(
            child: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: child,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// One field that keeps its own answer, as the section form does.
class _Host extends StatefulWidget {
  const _Host(this.question, {super.key, this.parentAnswer, this.onAdd});

  final FormQuestion question;
  final String? parentAnswer;
  final ReadingAdder? onAdd;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late FormAnswer? answer = widget.question.answer;

  void put(FormAnswer? a) => setState(() => answer = a);

  @override
  Widget build(BuildContext context) => V4QuestionField(
    question: widget.question,
    answer: answer,
    status: QuestionStatus.answered,
    parentAnswer: widget.parentAnswer,
    questionOf: (id) =>
        _form().allQuestions.where((q) => q.id == id).firstOrNull,
    onAddReading: widget.onAdd,
    onChanged: put,
  );
}

Future<_HostState> _host(
  WidgetTester tester,
  FormQuestion q, {
  String? parentAnswer,
  ReadingAdder? onAdd,
}) async {
  final key = GlobalKey<_HostState>();
  await _pump(
    tester,
    _Host(q, key: key, parentAnswer: parentAnswer, onAdd: onAdd),
  );
  return key.currentState!;
}

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(_key(key));
  await tester.pumpAndSettle();
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String key, String text) async {
  await tester.enterText(
    find.descendant(of: _key(key), matching: find.byType(EditableText)),
    text,
  );
  await tester.pumpAndSettle();
}

String _typed(WidgetTester tester, String key) => tester
    .widget<EditableText>(
      find.descendant(of: _key(key), matching: find.byType(EditableText)),
    )
    .controller
    .text;

class _Server {
  Map<String, dynamic> body = _body();
  AnswersSaveResult result = const AnswersSaveResult();
  Object? fail;
  bool failReload = false;
  int loads = 0;
  final saved = <Map<String, dynamic>>[];
  final readings = <Map<String, dynamic>>[];

  Future<PatientForm> load(String episodeId) async {
    if (loads++ > 0 && failReload) throw Exception('offline');
    return PatientForm.fromResponse(jsonDecode(jsonEncode(body)));
  }

  Future<AnswersSaveResult> save(List<Map<String, dynamic>> items) async {
    if (fail case final e?) throw e;
    saved.addAll(items);
    return result;
  }

  Future<Observation?> addReading(Map<String, dynamic> reading) async {
    if (fail case final e?) throw e;
    readings.add(reading);
    return const Observation(
      id: '1',
      questionId: '71',
      warning: 'Creatinine 14.2 mg/dL is unusual.',
    );
  }

  DataTabCubit cubit() => DataTabCubit(
    loadForm: load,
    saveAnswers: save,
    saveReading: addReading,
    answerHistory: (_) async => const [],
    episodes: const [DataEpisode(id: '7', name: 'AKI')],
  );
}

AnswersSaveResult _added() => AnswersSaveResult.fromResponse(
  jsonDecode(
    File(
      'test/fixtures/api/v4/contract/patient-answers-save.json',
    ).readAsStringSync(),
  ),
);

FormAnswer _list(List<String> codes) =>
    FormAnswer(value: codes, source: 'manual');

void main() {
  group('what a save sends', () {
    test('a single number goes with its unit', () {
      final q = _number();
      expect(FormAnswer.saveBody(q, const FormAnswer(value: '2')), {
        'value': '2',
        'unit': 'mg/dL',
      });
      expect(
        FormAnswer.saveBody(
          q,
          const FormAnswer(value: '176.8', unit: 'µmol/L'),
        ),
        {'value': '176.8', 'unit': 'µmol/L'},
      );
    });

    test('an unknown unit is never sent as the main one', () {
      final q = _q('130');
      expect(q.answer!.isUnitUnknown, isTrue);
      expect(FormAnswer.saveBody(q, q.answer), {'value': '2100'});
    });

    test('an older server gets no unit', () {
      expect(
        FormAnswer.saveBody(
          _number(oldServer: true),
          const FormAnswer(value: '2'),
        ),
        {'value': '2'},
      );
    });

    test('picked ICD-10 codes go as other_codes, a typed text as other', () {
      final q = _q('166');
      expect(FormAnswer.saveBody(q, q.answer), {
        'value': ['AKI', 'Others'],
        'other_codes': ['E85'],
      });
      expect(
        FormAnswer.saveBody(
          q,
          const FormAnswer(value: ['Others'], other: 'Something old'),
        ),
        {
          'value': ['Others'],
          'other': 'Something old',
        },
      );
    });

    test('copies of a question keep the new keys', () {
      final q = _q('24').withAnswer(null).withoutStates();
      expect(q.suggestions.single.label, 'Itching');
      expect(q.optionLabel('Others', 'en'), 'Other (specify)');
      expect(_number().withoutStates().picksUnit, isTrue);
      expect(_number().withoutUnits().picksUnit, isFalse);
    });
  });

  group('number with units', () {
    testWidgets('the picked unit is sent, the range follows it', (
      tester,
    ) async {
      final host = await _host(tester, _number());
      await _tap(tester, 'unit-900');
      await _tap(tester, 'unit-option-900-µmol/L');
      await _type(tester, 'smart-number-900', '176.8');
      expect(host.answer!.value, '176.8');
      expect(host.answer!.unit, 'µmol/L');
      // 176.8 µmol/L is 2 mg/dL: nothing wrong with it.
      expect(_key('smart-number-message-900'), findsNothing);

      // Emptied and typed again: still the unit the doctor picked.
      await _type(tester, 'smart-number-900', '');
      expect(host.answer, isNull);
      await _type(tester, 'smart-number-900', '200');
      expect(host.answer!.unit, 'µmol/L');

      await _tap(tester, 'unit-900');
      await _tap(tester, 'unit-option-900-mg/dL');
      expect(host.answer!.unit, 'mg/dL');
      expect(_key('smart-number-message-900'), findsOneWidget);
    });

    testWidgets('the number the server converted replaces the typed one', (
      tester,
    ) async {
      final host = await _host(tester, _number());
      await _tap(tester, 'unit-900');
      await _tap(tester, 'unit-option-900-µmol/L');
      await _type(tester, 'smart-number-900', '176.8');
      host.put(
        const FormAnswer(value: '2', unit: 'mg/dL', unitStatus: 'known'),
      );
      await tester.pumpAndSettle();
      expect(_typed(tester, 'smart-number-900'), '2');
      expect(find.text('mg/dL'), findsOneWidget);
      expect(find.text('µmol/L'), findsNothing);
    });

    testWidgets('unit unknown is said, never shown as the main unit', (
      tester,
    ) async {
      final host = await _host(tester, _q('130'));
      expect(_key('unit-unknown-130'), findsOneWidget);
      expect(find.text('×10³/µL'), findsNothing);
      await _type(tester, 'smart-number-130', '2200');
      expect(host.answer!.isUnitUnknown, isTrue);
      await _tap(tester, 'unit-130');
      await _tap(tester, 'unit-option-130-cells/µL');
      expect(host.answer!.unit, 'cells/µL');
      expect(_key('unit-unknown-130'), findsNothing);
    });

    testWidgets('a value kept as typed shows its own unit', (tester) async {
      await _host(tester, _q('129'));
      expect(find.text('%'), findsOneWidget);
      expect(_key('unit-unknown-129'), findsNothing);
    });

    testWidgets('an older server: no choice of unit', (tester) async {
      final host = await _host(tester, _number(oldServer: true));
      await tester.tap(_key('unit-900'));
      await tester.pumpAndSettle();
      expect(_key('unit-option-900-µmol/L'), findsNothing);
      await _type(tester, 'smart-number-900', '2');
      expect(host.answer!.unit, isNull);
    });
  });

  group('readings', () {
    testWidgets('each reading shows its own unit', (tester) async {
      await _host(tester, _q('105'));
      expect(find.text('70 · unit unknown'), findsOneWidget);
      expect(find.text('5.1 ×10³/µL'), findsOneWidget);
      // The server knows that nobody wrote the day of the old one.
      expect(find.text('Date unknown'), findsOneWidget);
      expect(find.textContaining('Mar 2025'), findsNothing);
    });

    testWidgets('a new number is saved at once with its unit', (tester) async {
      final calls = <(String, String?)>[];
      Object? fail = const PatientApiException(
        PatientApiFailure.invalid,
        message: 'Not possible',
      );
      final host = await _host(
        tester,
        _q('71'),
        onAdd: ({required value, required at, unit}) async {
          if (fail != null) throw fail!;
          calls.add((value, unit));
        },
      );
      await _tap(tester, 'add-reading-71');
      await _type(tester, 'smart-number-71-new', '200');
      await _tap(tester, 'unit-71-new');
      await _tap(tester, 'unit-option-71-new-µmol/L');
      await _tap(tester, 'reading-add');
      // Refused: the sheet stays open and says why.
      expect(find.text('Not possible'), findsOneWidget);
      fail = null;
      await _tap(tester, 'reading-add');
      expect(calls, [('200', 'µmol/L')]);
      expect(_key('reading-add'), findsNothing);
      expect(host.answer, same(host.widget.question.answer));
    });

    testWidgets('casts are picked from the options', (tester) async {
      final host = await _host(tester, _q('113'));
      expect(find.text('Hyaline, Granular'), findsOneWidget);
      await _tap(tester, 'add-reading-113');
      expect(_key('smart-number-113-new'), findsNothing);
      await _tap(tester, 'option-113-new-Granular');
      await _tap(tester, 'option-113-new-Others');
      expect(find.text('Other (specify)'), findsOneWidget);
      await _type(tester, 'other-text-113-new', 'Waxy');
      await _tap(tester, 'reading-add');
      final list = host.answer!.value! as List;
      expect(list, hasLength(2));
      expect((list.last as Map)['value'], 'Granular, Waxy');
      expect((list.last as Map).keys, ['timestamp', 'value']);
    });
  });

  group('options', () {
    testWidgets('options show their words, the value is saved', (tester) async {
      final host = await _host(tester, _q('24'));
      expect(find.text('Dysuria'), findsOneWidget);
      expect(find.text('Dysuria micturation'), findsNothing);
      await _tap(tester, 'option-24-Dysuria micturation');
      expect(host.answer!.value, contains('Dysuria micturation'));
    });

    testWidgets('a text typed before is one tap', (tester) async {
      final host = await _host(
        tester,
        _q('24').withAnswer(_list(['Others'])),
      );
      await _tap(tester, 'suggestion-24-Itching');
      expect(host.answer!.value, ['Others']);
      expect(host.answer!.other, 'Itching');
      expect(_typed(tester, 'other-text-24'), 'Itching');
      expect(_key('suggestion-24-Itching'), findsNothing);
    });

    testWidgets('a long list is searched in both languages', (tester) async {
      final host = await _host(
        tester,
        FormQuestion.fromJson({
          'id': 324,
          'question': 'Country',
          'type': 'select',
          'values': ['Egypt', for (var i = 0; i < 9; i++) 'Country $i'],
          'option_labels': {
            'Egypt': {'en': 'Egypt', 'ar': 'مصر'},
          },
        })!,
      );
      await _tap(tester, 'option-picker-324');
      await tester.enterText(_key('picker-search-324'), 'مصر');
      await tester.pumpAndSettle();
      await _tap(tester, 'picker-option-324-Egypt');
      expect(host.answer!.value, 'Egypt');
    });
  });

  group('country and governorate', () {
    testWidgets('a country with a list offers it', (tester) async {
      await _host(
        tester,
        _q('11').withAnswer(null),
        parentAnswer: 'Egypt',
      );
      expect(_key('option-11-Cairo'), findsOneWidget);
    });

    testWidgets('a country without one takes a typed name', (tester) async {
      final host = await _host(tester, _q('11'), parentAnswer: 'France');
      expect(_key('option-11-Cairo'), findsNothing);
      expect(_typed(tester, 'text-11'), 'Lyon');
      await _type(tester, 'text-11', 'Paris');
      expect(FormAnswer.saveBody(host.widget.question, host.answer), {
        'value': 'Others',
        'other': 'Paris',
      });
      await _type(tester, 'text-11', '');
      expect(host.answer, isNull);
    });

    test('a new country clears the governorate', () async {
      final server = _Server();
      final cubit = server.cubit();
      await cubit.load();
      cubit.setAnswer('7', '324', const FormAnswer(value: 'France'));
      expect(cubit.state.drafts['7']!.containsKey('11'), isFalse);
      cubit.setAnswer('7', '324', const FormAnswer(value: 'Egypt'));
      expect(cubit.state.drafts['7']!.containsKey('11'), isTrue);
      expect(cubit.state.drafts['7']!['11'], isNull);
      await cubit.close();
    });

    testWidgets('the nationality offered is not an answer until tapped', (
      tester,
    ) async {
      rememberDictionaryItem(
        const DictionaryItem(code: 'FR', label: 'France', labelAr: 'فرنسا'),
      );
      final host = await _host(tester, _q('700'));
      expect(host.answer, isNull);
      await _tap(tester, 'suggested-700-France');
      expect(host.answer!.value, 'FR');
      expect(find.text('France'), findsOneWidget);
    });
  });

  group('ICD-10', () {
    testWidgets('Others of Provisional diagnosis shows its codes', (
      tester,
    ) async {
      final host = await _host(tester, _q('166'));
      expect(find.text('E85 · Amyloidosis'), findsOneWidget);
      expect(_key('other-text-166'), findsNothing);
      await tester.tap(
        find.descendant(
          of: _key('lookup-chip-E85'),
          matching: find.byIcon(Icons.clear),
        ),
      );
      await tester.pumpAndSettle();
      // Without a code a text can be typed instead.
      expect(host.answer!.otherCodes, isEmpty);
      expect(_key('other-text-166'), findsOneWidget);
      expect(FormAnswer.saveBody(host.widget.question, host.answer), {
        'value': ['AKI', 'Others'],
        'other': null,
      });
    });

    testWidgets('automatic codes say where from and can be taken off', (
      tester,
    ) async {
      final host = await _host(tester, _q('566'));
      expect(_key('lookup-auto-N17.9'), findsOneWidget);
      expect(_key('lookup-auto-N18.4'), findsNothing);
      expect(
        tester.widget<NLOwnText>(_key('lookup-auto-from-N17.9')).text,
        contains(_q('166').question),
      );
      await tester.tap(
        find.descendant(
          of: _key('lookup-chip-N17.9'),
          matching: find.byIcon(Icons.clear),
        ),
      );
      await tester.pumpAndSettle();
      expect(host.answer!.value, ['N18.4', 'E85']);
      expect(host.answer!.autoCodes.map((a) => a.code), ['E85']);
    });

    test('codes added by a save join the edits waiting', () async {
      final server = _Server()
        ..result = AnswersSaveResult(addedDiagnoses: _added().addedDiagnoses);
      final cubit = server.cubit();
      await cubit.load();
      // The doctor is editing the list while another answer is saved.
      cubit
        ..setAnswer('7', '566', _list(['N18.4']))
        ..setAnswer('7', '71', null);
      expect(await cubit.saveSection('7', '6'), isTrue);
      final draft = cubit.state.drafts['7']!['566']!;
      expect(draft.value, ['N18.4', 'N17.9']);
      expect(draft.autoCodes.single.option, 'AKI');
      expect(
        dictionaryItemFor('N17.9').label,
        'Acute kidney failure, unspecified',
      );
      await cubit.close();
    });

    test('codes added by a save show when the form is not read again', () async {
      final server = _Server()
        ..result = _added()
        ..failReload = true;
      final questions =
          (((server.body['data'] as Map)['sections'] as List).first
                  as Map)['questions']
              as List;
      final list =
          questions.firstWhere((q) => (q as Map)['id'] == 566) as Map;
      (list['answer'] as Map)['value'] = ['N18.4'];
      final cubit = server.cubit();
      await cubit.load();
      cubit.setAnswer('7', '71', null);
      await cubit.saveSection('7', '6');
      expect(
        cubit.state
            .formOf('7')!
            .allQuestions
            .firstWhere((q) => q.id == '566')
            .answer!
            .value,
        ['N18.4', 'N17.9'],
      );
      await cubit.close();
    });
  });

  group('cubit', () {
    test('a reading is posted with its unit and local time', () async {
      final server = _Server();
      final cubit = server.cubit();
      await cubit.load();
      await cubit.addReading(
        '7',
        '71',
        value: '1256',
        unit: 'µmol/L',
        at: ReadingMoment.today()
            .onDay(DateTime(2026, 12, 2))
            .atTime('09:05'),
      );
      expect(server.readings.single, {
        'question_id': '71',
        'episode_id': '7',
        'value': '1256',
        'unit': 'µmol/L',
        'observed_at': '2026-12-02T09:05:00',
      });
      expect(server.loads, 2);
      expect(cubit.state.messages['7']!['71']!.text, contains('unusual'));
      expect(cubit.state.drafts['7'] ?? const {}, isEmpty);
      await cubit.close();
    });

    test('a refused unit shows the sentence, not its key', () async {
      final server = _Server()
        ..fail = const PatientApiException(
          PatientApiFailure.invalid,
          message: 'Use one of: mg/dL',
          errors: {
            '129': ['unit_not_accepted'],
          },
        );
      final cubit = server.cubit();
      await cubit.load();
      cubit.setAnswer('7', '129', const FormAnswer(value: '1', unit: 'x'));
      expect(await cubit.saveSection('7', '6'), isFalse);
      expect(cubit.state.messages['7']!['129']!.text, 'Use one of: mg/dL');
      await cubit.close();
    });

    test('a question is found where the form shows it', () async {
      final cubit = _Server().cubit();
      await cubit.load();
      // The server names section 6; the form has question 24 in section 1.
      expect(cubit.placeOf('7', '24', sectionId: '6')!.section.id, '1');
      expect(cubit.placeOf('7', '12345', sectionId: '6')!.section.id, '6');
      expect(cubit.placeOf('7', '12345', sectionId: '99'), isNull);
      await cubit.close();
    });
  });

  group('section form', () {
    Future<DataTabCubit> open(
      WidgetTester tester,
      Size size, {
      bool page = false,
      bool pin = false,
      _Server? server,
    }) async {
      final cubit = (server ?? _Server()).cubit();
      addTearDown(cubit.close);
      await cubit.load();
      await _pump(
        tester,
        size: size,
        page
            ? SizedBox(
                height: size.height - 32,
                child: SectionFormPage(
                  cubit: cubit,
                  episodeId: '7',
                  sectionId: '6',
                  title: 'Labs',
                ),
              )
            : BlocProvider.value(
                value: cubit,
                child: SectionFormView(
                  episodeId: '7',
                  sectionId: '6',
                  pinSaveStatus: pin,
                ),
              ),
      );
      return cubit;
    }

    testWidgets('desktop: two columns, small icons beside the question', (
      tester,
    ) async {
      await open(tester, const Size(1280, 1400));
      final a = tester.getTopLeft(_key('v4-question-71'));
      final b = tester.getTopLeft(_key('v4-question-105'));
      expect(a.dy, b.dy);
      expect(b.dx, greaterThan(a.dx));
      expect(_key('answer-history-open-71'), findsOneWidget);
      expect(
        tester.widget(_key('answer-history-open-71')),
        isA<QuestionIconButton>(),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('phone: one column, and only the small button for other answers', (tester) async {
      await open(tester, const Size(390, 1400));
      expect(
        tester.getTopLeft(_key('v4-question-105')).dy,
        greaterThan(tester.getTopLeft(_key('v4-question-71')).dy),
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is QuestionIconButton && w.icon != Icons.more_horiz_rounded,
        ),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('the status says saved, changed, then saved again', (
      tester,
    ) async {
      final server = _Server();
      final cubit = await open(
        tester,
        const Size(1280, 900),
        page: true,
        server: server,
      );
      String status() =>
          tester.widget<Text>(_key('section-save-status')).data!;
      expect(status(), 'Saved');
      expect(
        tester.widget<NLPrimaryButton>(_key('section-save')).label,
        'Save',
      );
      cubit.setAnswer('7', '129', const FormAnswer(value: '55', unit: '%'));
      await tester.pumpAndSettle();
      expect(status(), 'Unsaved changes: 1');
      await tester.tap(_key('section-save-top'));
      await tester.pumpAndSettle();
      expect(status(), 'Saved');
      expect(server.saved.single['unit'], '%');
    });

    testWidgets('the status stays in view while a long page scrolls', (
      tester,
    ) async {
      await open(tester, const Size(1280, 300), pin: true);
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -250),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(_key('section-save-status')).dy,
        inInclusiveRange(0, 40),
      );
    });
  });
}
