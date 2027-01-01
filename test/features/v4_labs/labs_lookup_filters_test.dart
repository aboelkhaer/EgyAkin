import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart' hide Center;
import 'package:egy_akin/features/all_doctors_patients/domain/patient_filter_text.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/domain/reading_moment.dart';
import 'package:egy_akin/features/v4_labs/domain/lab_table.dart';
import 'package:egy_akin/features/v4_labs/presentation/labs_table_cubit.dart';
import 'package:egy_akin/features/v4_labs/presentation/labs_table_view.dart';
import 'package:egy_akin/features/v4_lookup/dictionary_lookup.dart';
import 'package:egy_akin/features/v4_lookup/lookup_cubit.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_v4.dart';
import 'package:egy_akin/features/v4_patients_list/presentation/patient_filters.dart';
import 'package:egy_akin/features/v4_patients_list/presentation/patients_list_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

/// The contract form, with the generic "additional lab" question added
/// when [extra] (P2-L13).
PatientForm _form({bool extra = false}) {
  final body = _c('patient-form.json') as Map;
  if (extra) {
    final sections = (body['data'] as Map)['sections'] as List;
    ((sections.first as Map)['questions'] as List).add({
      'id': 999,
      'code': 'additional_lab',
      'question': 'Additional lab',
      'type': 'repeatable',
      'keyboard_type': 'number',
    });
  }
  return PatientForm.fromResponse(body);
}

class _Api implements PatientApiV4 {
  _Api({this.extra = false});

  final bool extra;
  final posted = <Map<String, dynamic>>[];
  final searched = <String>[];

  @override
  Future<PatientForm> form(String patientId, {String? episodeId}) async =>
      _form(extra: extra);

  @override
  Future<List<Observation>> observations(
    String patientId, {
    String? questionId,
    String? episodeId,
  }) async {
    final list = Observation.listFromResponse(_c('patient-observations.json'));
    return [
      ...list,
      for (final (i, b) in posted.indexed)
        Observation(
          id: '${950 + i}',
          questionId: '${b['question_id']}',
          value: num.tryParse('${b['value']}'),
          unit: b['unit'] as String?,
          observedAt: DateTime.parse(b['observed_at'] as String),
          typedName: b['typed_name'] as String?,
          typedUnit: b['typed_unit'] as String?,
          reviewStatus: b['typed_name'] == null ? null : 'pending',
        ),
    ];
  }

  @override
  Future<Observation?> addObservation(
    String patientId,
    Map<String, dynamic> body,
  ) async {
    posted.add(body);
    return Observation.fromResponse(_c('patient-observation-saved.json'));
  }

  @override
  Future<List<DictionaryItem>> dictionaryItems(
    String key, {
    String? search,
    String? parent,
  }) async {
    searched.add('$key:$search');
    if (search == 'zz') return const [];
    return DictionaryItem.listFromResponse(_c('dictionary-items.json'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

/// Creatinine on [days] days.
class _LongStayApi extends _Api {
  _LongStayApi(this.days);

  final int days;

  @override
  Future<List<Observation>> observations(
    String patientId, {
    String? questionId,
    String? episodeId,
  }) async => [
    for (var d = 0; d < days; d++)
      Observation(
        id: '$d',
        questionId: '71',
        value: d,
        unit: 'mg/dL',
        observedAt: DateTime(2026, 3, 1 + d, 12),
      ),
  ];
}

/// Only the submitted episode 5 asked for question 71.
class _ClosedLabApi extends _Api {
  @override
  Future<PatientForm> form(String patientId, {String? episodeId}) async {
    if (episodeId == '5') return _form();
    final body = _c('patient-form.json') as Map;
    for (final s in (body['data'] as Map)['sections'] as List) {
      (s as Map)['questions'] = [];
      s['children'] = [];
    }
    return PatientForm.fromResponse(body);
  }

  @override
  Future<List<Observation>> observations(
    String patientId, {
    String? questionId,
    String? episodeId,
  }) async => [
    Observation(
      id: '1',
      questionId: '71',
      episodeId: '5',
      value: 2,
      unit: 'mg/dL',
      observedAt: DateTime(2026, 3, 1, 12),
    ),
  ];
}

/// Every read of the readings waits for its turn.
class _SlowApi extends _Api {
  final waits = <Completer<List<Observation>>>[];

  @override
  Future<List<Observation>> observations(
    String patientId, {
    String? questionId,
    String? episodeId,
  }) => (waits..add(Completer())).last.future;
}

/// The contract form; episode 9 (CKD) also asks for its own lab.
class _TwoFormsApi extends _Api {
  final reads = <String?>[];

  @override
  Future<PatientForm> form(String patientId, {String? episodeId}) async {
    reads.add(episodeId);
    if (episodeId != '9') return _form();
    final body = _c('patient-form.json') as Map;
    final sections = (body['data'] as Map)['sections'] as List;
    ((sections.first as Map)['questions'] as List).add({
      'id': 500,
      'code': 'pth',
      'question': 'PTH',
      'type': 'repeatable',
      'keyboard_type': 'number',
    });
    return PatientForm.fromResponse(body);
  }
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

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  _Look? look,
  bool page = false,
}) async {
  final l = look ?? _looks.currentValue ?? const _Look(390);
  tester.view.physicalSize = Size(l.width, 1800);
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
          home: page
              ? child
              : Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String key, String text) =>
    tester.enterText(
      find.descendant(
        of: find.byKey(ValueKey(key)),
        matching: find.byType(EditableText),
      ),
      text,
    );

void main() {
  group('lab table', () {
    test('built from the form and fixed observations', () {
      final t = LabTable.build(
        _form().allQuestions,
        Observation.listFromResponse(_c('patient-observations.json')),
      );
      expect(t.rows.map((r) => r.name), [
        'Casts (Urine)',
        'Creatinine',
        'Neutrophil count',
        'Tacrolimus trough',
      ]);
      final scr = t.rows.firstWhere((r) => r.questionId == '71');
      expect(scr.unitChoices, ['mg/dL', 'µmol/L']);
      expect(t.rows.last.extra, isTrue);
      expect(t.dates, hasLength(4));
      // The oldest first, as the chart reads; a day nobody wrote last.
      expect(t.dates.first!.isBefore(t.dates[2]!), isTrue);
      expect(t.cell(scr, t.dates[2]).single.originalUnit, 'µmol/L');
      expect(t.hasNoDate, isTrue);
      expect(t.cell(scr, null).single.value, 3.4);
      expect(t.extraQuestionId, isNull);
      expect(
        LabTable.build(
          _form(extra: true).allQuestions,
          const [],
        ).extraQuestionId,
        '999',
      );
    });

    test('the usual kidney labs first, the vital signs last', () {
      FormQuestion q(int id, [int? rank]) => FormQuestion.fromJson({
        'id': id,
        'question': 'Q$id',
        'type': 'repeatable',
        'keyboard_type': 'number',
        'lab_rank': rank,
      })!;
      final t = LabTable.build([
        q(48), // heart rate
        q(300),
        q(107, 1),
        q(200),
        q(71, 0),
      ], const []);
      expect(t.rows.map((r) => r.questionId), [
        '71',
        '107',
        '300',
        '200',
        '48',
      ]);
    });

    test('vital signs, plain names and rows answered in words', () {
      LabRow row(int id, String name, String? unit, [String? reading]) =>
          LabRow.of(
            FormQuestion.fromJson({
              'id': id,
              'question': name,
              'type': 'repeatable',
              'unit': unit,
              'reading_type': reading,
              'keyboard_type': reading == null ? 'number' : 'text',
            })!,
          );
      expect(row(48, 'Heart rate/minute', null).isVital, isTrue);
      expect(row(71, 'Creatinine', 'mg/dL').isVital, isFalse);
      expect(row(107, 'Urea mg/dl', 'mg/dL').nameWithoutUnit, 'Urea');
      expect(row(98, 'Albumin gm/dl', 'g/dL').nameWithoutUnit, 'Albumin');
      expect(
        row(251, 'Serum uric acid (mg/dl)', 'mg/dL').nameWithoutUnit,
        'Serum uric acid',
      );
      // Another unit in the name is not hidden.
      expect(row(93, 'HCO3 /mmhg', 'mEq/L').nameWithoutUnit, 'HCO3 /mmhg');
      expect(row(152, 'PTT', 'seconds').nameWithoutUnit, 'PTT');
      expect(row(113, 'Casts', null, 'multiple').isNumber, isFalse);
    });

    testWidgets('a long stay builds only the dates on screen', (tester) async {
      await _pump(
        tester,
        LabsTablePage(patientId: '45', api: _LongStayApi(60)),
        page: true,
        look: const _Look(390),
      );
      Finder cells() => find.byWidgetPredicate(
        (w) => '${w.key}'.contains('lab-cell-q71-'),
        skipOffstage: false,
      );
      expect(cells().evaluate().length, lessThan(20));

      // The last date is still reached by scrolling, in line with its lab.
      final dates = find.descendant(
        of: find.byKey(const ValueKey('labs-dates')),
        matching: find.byType(Scrollable),
      );
      final position = tester.state<ScrollableState>(dates).position;
      expect(position.maxScrollExtent, greaterThan(60 * 92 - 390));
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      final last = cells().last;
      expect(
        tester.getTopLeft(last).dy,
        tester.getTopLeft(find.byKey(const ValueKey('lab-row-q71'))).dy,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('unknown and other units are said, never compared', (
      tester,
    ) async {
      final api = _Api();
      await _pump(
        tester,
        LabsTablePage(patientId: '45', api: api),
        page: true,
        look: const _Look(1280),
      );
      expect(find.text('60 %'), findsOneWidget);
      expect(find.text('70 · unit unknown'), findsOneWidget);
      // Casts are not a number to type here.
      await tester.tap(find.byKey(const ValueKey('labs-add')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('add-lab-q105')), findsOneWidget);
      expect(find.byKey(const ValueKey('add-lab-q113')), findsNothing);
    });

    test('a lab of a closed registry is shown, and not offered', () async {
      final cubit = LabsTableCubit(_ClosedLabApi(), '45');
      await cubit.load();
      final row = cubit.state.table.rowsWithReadings.single;
      expect(row.questionId, '71');
      expect(row.closed, isTrue);
      expect(row.takesNumbers, isFalse);
      await cubit.close();
    });

    test('a table that answers late does not replace a newer one', () async {
      final api = _SlowApi();
      final cubit = LabsTableCubit(api, '45');
      Observation at(int day) => Observation(
        id: '$day',
        questionId: '71',
        value: 1,
        observedAt: DateTime(2026, 3, day, 12),
      );
      final older = cubit.load();
      final newer = cubit.load();
      api.waits[1].complete([at(1), at(2)]);
      await newer;
      expect(cubit.state.table.dates, hasLength(2));
      api.waits[0].complete([at(1)]);
      await older;
      expect(cubit.state.table.dates, hasLength(2));
      await cubit.close();
    });

    test('a reading without a date goes to the Date unknown column', () {
      final t = LabTable.build(_form().allQuestions, [
        const Observation(id: '1', questionId: '71', value: 1),
      ]);
      expect(t.dates, [null]);
      expect(t.hasNoDate, isTrue);
    });

    test('unit picker sends the chosen unit; extra lab is typed', () async {
      final api = _Api(extra: true);
      final events = <String>[];
      final cubit = LabsTableCubit(
        api,
        '45',
        track: (e, p) => events.add('$e $p'),
      );
      await cubit.load();
      final scr = cubit.state.table.rows.firstWhere(
        (r) => r.questionId == '71',
      );
      final warning = await cubit.addReading(
        row: scr,
        value: ' 176.8 ',
        unit: 'µmol/L',
        at: ReadingMoment.today().onDay(DateTime(2026, 12, 2)),
      );
      expect(api.posted.last, {
        'question_id': '71',
        'value': '176.8',
        'unit': 'µmol/L',
        'observed_at': '2026-12-02',
      });
      expect(warning, contains('unusual'));
      expect(events.last, 'observation_added {code: scr}');

      await cubit.addExtraLab(
        name: 'Cyclosporin',
        unit: 'ng/mL',
        value: '120',
        at: ReadingMoment.today().onDay(DateTime(2026, 12, 3)),
      );
      expect(api.posted.last['question_id'], '999');
      expect(api.posted.last['typed_name'], 'Cyclosporin');
      // The table is read again after the sheet has closed.
      await Future<void>.delayed(Duration.zero);
      expect(
        cubit.state.table.rows.where((r) => r.extra).map((r) => r.name),
        contains('Cyclosporin'),
      );
      await cubit.close();
    });

    test('extra lab without the field in the form: no question id', () async {
      final api = _Api();
      final cubit = LabsTableCubit(api, '45', track: (_, _) {});
      await cubit.load();
      expect(cubit.state.table.extraQuestionId, isNull);
      await cubit.addExtraLab(
        name: 'Zinc',
        unit: 'umol/L',
        value: '3.1',
        at: ReadingMoment.today().onDay(DateTime(2026, 12, 3)),
      );
      expect(api.posted.last, {
        'value': '3.1',
        'typed_name': 'Zinc',
        'typed_unit': 'umol/L',
        'observed_at': '2026-12-03',
      });
      await cubit.close();
    });

    testWidgets('a pull down closes the sheet, and asks about a typed value', (
      tester,
    ) async {
      await _pump(
        tester,
        LabsTablePage(patientId: '45', api: _Api()),
        look: const _Look(390),
        page: true,
      );
      final sheet = find.byKey(const ValueKey('add-reading-sheet'));
      Future<void> pull(Finder from) async {
        await tester.timedDrag(
          from,
          const Offset(0, 900),
          const Duration(milliseconds: 600),
        );
        await tester.pumpAndSettle();
      }

      await tester.tap(find.byKey(const ValueKey('labs-add')));
      await tester.pumpAndSettle();
      await pull(find.byKey(const ValueKey('add-lab-q71')));
      expect(sheet, findsNothing);

      await tester.tap(find.byKey(const ValueKey('labs-add')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add-lab-q71')));
      await tester.pumpAndSettle();
      await _type(tester, 'smart-number-add', '2');
      await tester.pumpAndSettle();
      await pull(find.byKey(const ValueKey('add-save')));
      expect(find.text('Leave without saving?'), findsOneWidget);
      expect(sheet, findsOneWidget);
    });

    testWidgets('table, pending pill, add a reading', (tester) async {
      final api = _Api(extra: true);
      await _pump(tester, LabsTablePage(patientId: '45', api: api), page: true);
      expect(find.byKey(const ValueKey('lab-row-q71')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('lab-not-reviewed-xtacrolimus trough')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('labs-no-date')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('labs-add')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add-lab-q71')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('unit-add')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('unit-option-add-µmol/L')));
      await tester.pumpAndSettle();
      await _type(tester, 'smart-number-add', '200');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add-save')));
      await tester.pumpAndSettle();
      expect(api.posted.single['unit'], 'µmol/L');
      expect(find.byKey(const ValueKey('add-reading-sheet')), findsNothing);
      // The save warning shows.
      expect(find.textContaining('unusual'), findsOneWidget);
    }, variant: _looks);

    testWidgets('Arabic digits are read, and words are refused', (
      tester,
    ) async {
      final api = _Api(extra: true);
      await _pump(tester, LabsTablePage(patientId: '45', api: api), page: true);
      await tester.tap(find.byKey(const ValueKey('labs-add')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add-lab-q71')));
      await tester.pumpAndSettle();
      final save = find.byKey(const ValueKey('add-save'));
      final error = find.byKey(const ValueKey('smart-number-message-add'));
      expect(error, findsNothing);
      await _type(tester, 'smart-number-add', '2.1 mg');
      await tester.pumpAndSettle();
      expect(error, findsOneWidget);
      expect(tester.widget<NLPrimaryButton>(save).onPressed, isNull);
      await _type(tester, 'smart-number-add', '<0.1');
      await tester.pumpAndSettle();
      expect(error, findsNothing);
      expect(tester.widget<NLPrimaryButton>(save).onPressed, isNotNull);
      await _type(tester, 'smart-number-add', '٢٫١');
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(api.posted.single['value'], '2.1');
    }, variant: _looks);

    testWidgets('a misspelt or typed lab leads to the one in the list', (
      tester,
    ) async {
      final api = _Api();
      await _pump(
        tester,
        LabsTablePage(patientId: '45', api: api),
        page: true,
        look: const _Look(390),
      );
      await tester.tap(find.byKey(const ValueKey('labs-add')));
      await tester.pumpAndSettle();
      await _type(tester, 'add-lab-search', 'creatinin');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('add-lab-q71')), findsOneWidget);
      expect(find.byKey(const ValueKey('add-lab-q105')), findsNothing);
      await _type(tester, 'add-lab-search', 'kreatinine');
      await tester.pumpAndSettle();
      expect(find.text('Did you mean?'), findsOneWidget);
      expect(find.byKey(const ValueKey('add-lab-q71')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('add-lab-extra-open')));
      await tester.pumpAndSettle();
      expect(find.text('Use Creatinine'), findsOneWidget);
      await _type(tester, 'extra-name', 'Tacrolimus trough');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('extra-listed')), findsNothing);
      await _type(tester, 'extra-name', 'creatinine');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('extra-use-q71')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('extra-name')), findsNothing);
      await _type(tester, 'smart-number-add', '2');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add-save')));
      await tester.pumpAndSettle();
      expect(api.posted.single['question_id'].toString(), '71');
    });

    testWidgets('several open episodes: the doctor says which one', (
      tester,
    ) async {
      final api = _Api();
      await _pump(
        tester,
        LabsTablePage(
          patientId: '45',
          api: api,
          episodes: const [(id: '7', name: 'AKI'), (id: '9', name: 'CKD')],
        ),
        page: true,
        look: const _Look(390),
      );
      await tester.tap(find.byKey(const ValueKey('labs-add')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add-lab-q71')));
      await tester.pumpAndSettle();
      await _type(tester, 'smart-number-add', '2');
      await tester.pumpAndSettle();
      final save = find.byKey(const ValueKey('add-save'));
      expect(tester.widget<NLPrimaryButton>(save).onPressed, isNull);
      await tester.tap(find.byKey(const ValueKey('add-episode-9')));
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(api.posted.single['episode_id'], '9');
    });

    testWidgets('labs of every open episode; each goes to its own', (
      tester,
    ) async {
      final api = _TwoFormsApi();
      await _pump(
        tester,
        LabsTablePage(
          patientId: '45',
          api: api,
          episodes: const [(id: '7', name: 'AKI'), (id: '9', name: 'CKD')],
        ),
        page: true,
        look: const _Look(390),
      );
      expect(api.reads, ['7', '9']);
      await tester.tap(find.byKey(const ValueKey('labs-add')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('add-lab-q71')), findsOneWidget);
      final pth = find.byKey(const ValueKey('add-lab-q500'));
      await tester.ensureVisible(pth);
      await tester.tap(pth);
      await tester.pumpAndSettle();
      // Only CKD asks for it: nothing to choose.
      expect(find.byKey(const ValueKey('add-episode-7')), findsNothing);
      await _type(tester, 'smart-number-add', '60');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add-save')));
      await tester.pumpAndSettle();
      expect(api.posted.single['question_id'], '500');
      expect(api.posted.single['episode_id'], '9');
    });

    testWidgets('one open episode: nothing to choose, nothing sent', (
      tester,
    ) async {
      final api = _Api();
      await _pump(
        tester,
        LabsTablePage(
          patientId: '45',
          api: api,
          episodes: const [(id: '7', name: 'AKI')],
        ),
        page: true,
        look: const _Look(390),
      );
      await tester.tap(find.byKey(const ValueKey('labs-add')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add-lab-q71')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('add-episode-7')), findsNothing);
      await _type(tester, 'smart-number-add', '2');
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('add-save')));
      await tester.pumpAndSettle();
      expect(api.posted.single.containsKey('episode_id'), isFalse);
    });

    testWidgets('empty table asks for the first reading', (tester) async {
      await _pump(
        tester,
        BlocProvider(
          create: (_) => LabsTableCubit(_EmptyApi(), '45')..load(),
          child: const LabsTableView(),
        ),
        look: const _Look(390),
      );
      expect(find.byKey(const ValueKey('labs-empty')), findsOneWidget);
      expect(find.text('Add the first reading'), findsOneWidget);
    });
  });

  group('lookup', () {
    test('debounced, 2 letters at least, tracks', () async {
      final api = _Api();
      final events = <String>[];
      final cubit = LookupCubit(
        (k, s) => api.dictionaryItems(k, search: s),
        'icd10',
        debounce: Duration.zero,
        track: (e, p) => events.add('$e $p'),
      );
      cubit.setQuery('n');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      expect(api.searched, isEmpty);
      cubit.setQuery('n1');
      cubit.setQuery('n18');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      expect(api.searched, ['icd10:n18']);
      expect(cubit.state.items, hasLength(2));
      expect(events.single, 'dictionary_search {key: icd10, has_result: true}');
      await cubit.close();
    });

    testWidgets('typed words are an answer where the field allows it', (
      tester,
    ) async {
      final api = _Api();
      var values = <DictionaryItem>[];
      await _pump(
        tester,
        StatefulBuilder(
          builder: (context, setState) => DictionaryLookupField(
            dictionaryKey: 'icd10',
            label: 'Indication',
            values: values,
            freeText: true,
            search: (k, s) => api.dictionaryItems(k, search: s),
            onChanged: (v) => setState(() => values = v),
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('lookup-field-icd10')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('lookup-free')), findsNothing);
      await _type(tester, 'lookup-search', 'swollen legs');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lookup-free')));
      await tester.pumpAndSettle();
      expect(values.single.code, isEmpty);
      expect(find.text('swollen legs'), findsOneWidget);
    }, variant: _looks);

    testWidgets('field picks an item and clears it', (tester) async {
      final api = _Api();
      var values = <DictionaryItem>[];
      await _pump(
        tester,
        StatefulBuilder(
          builder: (context, setState) => DictionaryLookupField(
            dictionaryKey: 'icd10',
            label: 'Diagnosis',
            values: values,
            search: (k, s) => api.dictionaryItems(k, search: s),
            onChanged: (v) => setState(() => values = v),
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('lookup-field-icd10')));
      await tester.pumpAndSettle();
      await _type(tester, 'lookup-search', 'zz');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('lookup-none')), findsOneWidget);
      await _type(tester, 'lookup-search', 'N18');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('lookup-item-N18.4')));
      await tester.pumpAndSettle();
      expect(values.single.code, 'N18.4');
      expect(find.textContaining('N18.4'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('lookup-clear')));
      await tester.pumpAndSettle();
      expect(values, isEmpty);
    }, variant: _looks);
  });

  group('filters', () {
    test('query params', () {
      const ckd = ClassificationNode(id: '1', key: 'ckd', name: 'CKD');
      const g3b = ClassificationNode(id: '2', key: 'ckd_g3b', name: 'G3b');
      const f = PatientFilters(
        registry: ckd,
        stages: [g3b, PatientFilters.noStage],
        sex: 'Female',
        age: FilterRange(from: '18', to: '60'),
        egfr: FilterRange(to: '30'),
        icd10: [
          DictionaryItem(code: 'N18', label: 'CKD'),
          DictionaryItem(code: 'N18.4', label: 'CKD 4'),
        ],
        center: Center(id: '5', name: 'Mansoura'),
        study: Study(id: '9', name: 'Thesis'),
        belowMinimum: true,
      );
      expect(f.toQuery(), {
        'classification': 'ckd',
        'stage': 'ckd_g3b,none',
        // Sex, age and last eGFR by the ids of the Patients page's filters.
        'sheet': {
          '7': {'from': '18', 'to': '60'},
          '8': 'Female',
          '9906': {'to': '30'},
        },
        'icd10': 'N18,N18.4',
        'center_id': '5',
        'study_id': '9',
        'minimum_complete': 0,
      });
      expect(PatientFilters.none.toQuery(), isEmpty);
    });

    test('country, nationality and region go as comma lists', () {
      const eg = DictionaryItem(code: 'EG', label: 'Egypt');
      const sd = DictionaryItem(code: 'SD', label: 'Sudan');
      const f = PatientFilters(
        countries: [eg, sd],
        nationalities: [sd],
        regions: ['arab', 'africa'],
      );
      expect(f.toQuery(), {
        'country': 'EG,SD',
        'nationality': 'SD',
        'region': 'arab,africa',
      });
      expect(f.isEmpty, isFalse);
      expect(f.used, ['country', 'nationality', 'region']);
    });

    testWidgets('country filters show only when the server has countries', (
      tester,
    ) async {
      Future<PatientFilters?> open(List<DictionaryItem> countries) async {
        PatientFilters? applied;
        await _pump(
          tester,
          Builder(
            builder: (context) => TextButton(
              onPressed: () async =>
                  applied = await showModalBottomSheet<PatientFilters>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => PatientFiltersSheet(
                      initial: PatientFilters.none,
                      sources: PatientFilterSources(
                        registries: () async => const [],
                        centers: () async => const [],
                        studies: () async => const [],
                        search: (key, _) async =>
                            key == 'countries' ? countries : const [],
                      ),
                    ),
                  ),
              child: const Text('open'),
            ),
          ),
          look: const _Look(390),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();
        final arab = find.byKey(const ValueKey('filter-region-arab'));
        if (countries.isEmpty) {
          expect(arab, findsNothing);
          return null;
        }
        await tester.tap(arab);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('filter-apply')));
        await tester.pumpAndSettle();
        return applied;
      }

      final f = await open(const [DictionaryItem(code: 'EG', label: 'Egypt')]);
      expect(f!.toQuery(), {'region': 'arab'});
      await open(const []);
    });

    testWidgets('sheet applies filters on top of the list base', (
      tester,
    ) async {
      final asked = <Map<String, Object?>>[];
      final cubit = PatientsListCubit((page, filters) async {
        asked.add(filters);
        return PatientListPage.fromResponse(_c('patients-list.json'));
      }, filters: const {'follow_up_due': 1});
      await cubit.load();
      final sources = PatientFilterSources(
        registries: () async => const [
          ClassificationNode(
            id: '1',
            key: 'ckd',
            name: 'CKD',
            kind: 'registry',
            children: [
              ClassificationNode(id: '2', key: 'ckd_g3b', name: 'G3b'),
            ],
          ),
        ],
        centers: () async => const [],
        studies: () async => const [],
      );
      await _pump(
        tester,
        BlocProvider.value(
          value: cubit,
          child: PatientFiltersBar(
            base: const {'follow_up_due': 1},
            hideFollowUpDue: true,
            sources: sources,
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('patients-filter')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('filter-follow-up-due')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('filter-registry-ckd')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('filter-stage-ckd_g3b')));
      await tester.tap(find.byKey(const ValueKey('filter-below-minimum')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('filter-apply')));
      await tester.tap(find.byKey(const ValueKey('filter-apply')));
      await tester.pumpAndSettle();
      expect(asked.last, {
        'follow_up_due': 1,
        'classification': 'ckd',
        'stage': 'ckd_g3b',
        'minimum_complete': 0,
      });
      expect(
        find.byKey(const ValueKey('filter-chip-registry')),
        findsOneWidget,
      );

      // Removing the registry chip drops its stage too.
      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey('filter-chip-registry')),
          matching: find.byType(Icon),
        ),
      );
      await tester.pumpAndSettle();
      expect(asked.last, {'follow_up_due': 1, 'minimum_complete': 0});
      await cubit.close();
    }, variant: _looks);
  });
}

class _EmptyApi implements PatientApiV4 {
  @override
  Future<PatientForm> form(String patientId, {String? episodeId}) async =>
      _form();

  @override
  Future<List<Observation>> observations(
    String patientId, {
    String? questionId,
    String? episodeId,
  }) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}
