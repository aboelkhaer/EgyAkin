import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart' hide Center;
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/domain/number_range.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab_cubit.dart';
import 'package:egy_akin/features/v4_form/presentation/section_form.dart';
import 'package:egy_akin/features/v4_labs/domain/lab_table.dart';
import 'package:egy_akin/features/v4_labs/domain/readings_api.dart';
import 'package:egy_akin/features/v4_labs/presentation/labs_table_view.dart';
import 'package:egy_akin/features/v4_labs/presentation/readings_sheet.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_v4.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

Map<String, dynamic> _row(
  int id, {
  int question = 71,
  int episode = 7,
  Object? value = 2.1,
  String? unit = 'mg/dL',
  String status = 'known',
  String at = '2026-11-28T06:00:00.000000Z',
  Object? original,
  String? originalUnit,
  String? typed,
  bool canEdit = true,
}) => {
  'id': id,
  'question_id': question,
  'episode_id': episode,
  'value': value is num ? value : null,
  'value_text': value is String ? value : null,
  'unit': unit,
  'unit_status': status,
  'observed_at': at,
  'original_value': original,
  'original_unit': originalUnit,
  'typed_name': typed,
  'typed_unit': typed == null ? null : unit,
  'entered_by': {'id': 1, 'name': 'Dr. Mona'},
  'can_edit': canEdit,
};

/// The server's rows, kept in memory.
class _Server implements ReadingsApi {
  _Server(this.rows);

  final List<Map<String, dynamic>> rows;
  final patched = <String, Map<String, dynamic>>{};
  final deleted = <String>[];
  Object? fail;
  final failsOnce = <String>{};

  List<Observation> list([String? questionId]) => [
    for (final r in rows)
      if (questionId == null || '${r['question_id']}' == questionId)
        Observation.fromJson(r)!,
  ];

  @override
  Future<List<Observation>> readings(String questionId) async =>
      list(questionId);

  @override
  Future<String?> update(String id, Map<String, dynamic> changes) async {
    if (fail != null) throw fail!;
    if (failsOnce.remove(id)) throw Exception('no answer');
    patched[id] = changes;
    final row = rows.firstWhere((r) => '${r['id']}' == id);
    if (changes['value'] != null) {
      row['value'] = num.parse('${changes['value']}');
      row['original_value'] = null;
      row['original_unit'] = null;
    }
    return 'This value is unusual.';
  }

  @override
  Future<void> delete(String id) async {
    if (fail != null) throw fail!;
    deleted.add(id);
    rows.removeWhere((r) => '${r['id']}' == id);
  }
}

class _Client implements PatientApiV4 {
  _Client(this.server);

  final _Server server;

  @override
  Future<PatientForm> form(String patientId, {String? episodeId}) async =>
      _form();

  @override
  Future<List<Observation>> observations(
    String patientId, {
    String? questionId,
    String? episodeId,
  }) async => server.list(questionId);

  @override
  Future<void> deleteObservation(String patientId, String id) =>
      server.delete(id);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

PatientForm _form() => PatientForm.fromResponse({
  'value': true,
  'data': {
    'sections': [
      {
        'id': 6,
        'name': 'Laboratory',
        'scope_default': 'episode',
        'questions': [
          {
            'id': 71,
            'question': 'Creatinine',
            'type': 'repeatable',
            'keyboard_type': 'number',
            'unit': 'mg/dL',
            'allowed_states': ['not_assessed'],
            'conditions': <Object>[],
            'answer': {
              'value': [
                {'timestamp': '2026-11-28T08:00:00.000', 'value': '2.1'},
              ],
              'state': 'answered',
              'source': 'manual',
              'confirmed': true,
            },
          },
        ],
      },
    ],
  },
});

const _lab = LabRow(
  key: 'q71',
  name: 'Creatinine',
  questionId: '71',
  unit: 'mg/dL',
  units: [
    UnitOption(unit: 'mg/dL', factor: 1, isMain: true),
    UnitOption(unit: 'µmol/L', factor: 0.0113),
  ],
  range: NumberRange(unit: 'mg/dL'),
);

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(_key(key));
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, Finder field, String text) async {
  await tester.enterText(
    find.descendant(of: field, matching: find.byType(EditableText)),
    text,
  );
  await tester.pumpAndSettle();
}

Future<int Function()> _open(
  WidgetTester tester,
  _Server server, {
  LabRow lab = _lab,
}) async {
  var changes = 0;
  await pumpDesktop(
    tester,
    Scaffold(
      body: SingleChildScrollView(
        child: ReadingsSheet(api: server, lab: lab, onChanged: () => changes++),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return () => changes;
}

void main() {
  testWidgets('newest first; Edit and Delete only where the server allows', (
    tester,
  ) async {
    await _open(
      tester,
      _Server([
        _row(1),
        _row(2, at: '2026-11-30T06:00:00.000000Z', value: 3, canEdit: false),
      ]),
    );
    expect(
      tester.getTopLeft(_key('reading-2')).dy,
      lessThan(tester.getTopLeft(_key('reading-1')).dy),
    );
    expect(_key('reading-edit-1'), findsOneWidget);
    expect(_key('reading-delete-1'), findsOneWidget);
    expect(_key('reading-edit-2'), findsNothing);
    expect(_key('reading-delete-2'), findsNothing);
    expect(_key('readings-who'), findsOneWidget);
    expect(find.textContaining('Dr. Mona'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('a new number goes with the unit it was typed in', (
    tester,
  ) async {
    final server = _Server([
      _row(1, value: 2, original: '176.8', originalUnit: 'µmol/L'),
    ]);
    final changes = await _open(tester, server);
    expect(find.text('2 mg/dL (176.8 µmol/L)'), findsOneWidget);
    await _tap(tester, 'reading-edit-1');
    // Nothing changed: nothing is sent.
    await _tap(tester, 'reading-save');
    expect(server.patched, isEmpty);

    await _tap(tester, 'reading-edit-1');
    final field = _key('smart-number-reading-1');
    await _type(tester, field, '');
    expect(find.text('Still needed: Value'), findsOneWidget);
    await _type(tester, field, 'abc');
    expect(
      tester.widget<NLPrimaryButton>(_key('reading-save')).onPressed,
      isNull,
    );
    expect(find.text('Enter a number, for example 1.5'), findsOneWidget);
    await _type(tester, field, '١٨٠٫٥');
    await _tap(tester, 'reading-save');
    expect(server.patched, {
      '1': {'value': '180.5', 'unit': 'µmol/L'},
    });
    expect(changes(), 1);
    expect(find.text('Saved. This value is unusual.'), findsOneWidget);
    expect(_key('reading-save'), findsNothing);
  }, variant: desktopWidths);

  testWidgets('an unknown unit stays unknown; a date goes alone', (
    tester,
  ) async {
    final server = _Server([_row(1, value: 70, unit: null, status: 'unknown')]);
    await _open(tester, server);
    await _tap(tester, 'reading-edit-1');
    await _type(tester, _key('smart-number-reading-1'), '71');
    await _tap(tester, 'reading-save');
    expect(server.patched['1'], {'value': '71', 'unit': null});

    server.patched.clear();
    await _tap(tester, 'reading-edit-1');
    await _tap(tester, 'reading-date');
    await tester.tap(find.text('15'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await _tap(tester, 'reading-save');
    final sent = server.patched['1']!;
    expect(sent.keys, ['observed_at']);
    // The time of day stays.
    final local = DateTime.utc(2026, 11, 28, 6).toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    expect(
      sent['observed_at'],
      '2026-11-15T${two(local.hour)}:${two(local.minute)}:00',
    );
  }, variant: desktopWidths);

  testWidgets('delete asks first, and takes the copy in the other episode', (
    tester,
  ) async {
    final server = _Server([_row(1), _row(2, episode: 9)]);
    final changes = await _open(tester, server);
    expect(_key('reading-2'), findsNothing);
    await _tap(tester, 'reading-delete-1');
    await _tap(tester, 'nl-question-no');
    expect(server.deleted, isEmpty);
    await _tap(tester, 'reading-delete-1');
    await _tap(tester, 'nl-question-yes');
    expect(server.deleted, ['1', '2']);
    expect(changes(), 1);
    expect(find.text('No readings yet'), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('a reading stored twice is corrected in both', (tester) async {
    final server = _Server([_row(1), _row(2, episode: 8)])
      ..failsOnce.add('2');
    await _open(tester, server);
    await _tap(tester, 'reading-edit-1');
    await tester.enterText(find.byType(TextField).first, '3.4');
    await tester.pumpAndSettle();
    await _tap(tester, 'reading-save');
    expect(server.patched.keys, ['1', '2']);
  }, variant: desktopWidths);

  testWidgets("a refusal shows the server's words and the list is read again", (
    tester,
  ) async {
    final server = _Server([_row(1)])
      ..fail = const PatientApiException(
        PatientApiFailure.forbidden,
        message: 'The case was submitted.',
      );
    await _open(tester, server);
    await _tap(tester, 'reading-delete-1');
    await _tap(tester, 'nl-question-yes');
    expect(find.text('The case was submitted.'), findsOneWidget);
    expect(_key('reading-1'), findsOneWidget);

    server.fail = const PatientApiException(
      PatientApiFailure.notFound,
      message: 'This reading is gone.',
    );
    server.rows.clear();
    await _tap(tester, 'reading-delete-1');
    await _tap(tester, 'nl-question-yes');
    expect(find.text('This reading is gone.'), findsOneWidget);
    expect(_key('reading-1'), findsNothing);
  }, variant: desktopWidths);

  testWidgets('a typed lab keeps its words; a finding is only deleted', (
    tester,
  ) async {
    final server = _Server([
      _row(5, question: 999, value: 'Positive', unit: null, typed: 'ANCA'),
    ]);
    await _open(
      tester,
      server,
      lab: const LabRow(
        key: 'xanca',
        name: 'ANCA',
        questionId: '999',
        extra: true,
      ),
    );
    await _tap(tester, 'reading-edit-5');
    expect(_key('reading-text'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await _open(
      tester,
      _Server([_row(6, question: 113, value: 'Casts', unit: null)]),
      lab: const LabRow(
        key: 'q113',
        name: 'Urine sediment',
        questionId: '113',
        isNumber: false,
        isChoice: true,
      ),
    );
    expect(_key('reading-edit-6'), findsNothing);
    expect(_key('reading-delete-6'), findsOneWidget);
  }, variant: desktopWidths);

  testWidgets('a cell of the labs table opens its own readings', (
    tester,
  ) async {
    final server = _Server([
      _row(1),
      _row(2, at: '2026-11-30T06:00:00.000000Z', value: 3),
    ]);
    var changed = 0;
    await pumpDesktop(
      tester,
      LabsTablePage(
        patientId: '45',
        api: _Client(server),
        onChanged: () => changed++,
      ),
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'lab-cell-q71-2026-11-30');
    expect(_key('reading-2'), findsOneWidget);
    expect(_key('reading-1'), findsNothing);
    await _tap(tester, 'reading-delete-2');
    await _tap(tester, 'nl-question-yes');
    expect(server.deleted, ['2']);
    expect(changed, 1);
    expect(_key('lab-cell-q71-2026-11-30'), findsNothing);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('from the Data tab, once the section has no unsaved edit of it', (
    tester,
  ) async {
    final server = _Server([_row(1)]);
    var loads = 0;
    final cubit = DataTabCubit(
      loadForm: (_) async {
        loads++;
        return _form();
      },
      saveAnswers: (_) async => const AnswersSaveResult(),
      readingsApi: server,
      episodes: const [DataEpisode(id: '7', name: 'AKI')],
    );
    addTearDown(cubit.close);
    await cubit.load();
    await pumpDesktop(
      tester,
      SectionFormPage(
        cubit: cubit,
        episodeId: '7',
        sectionId: '6',
        title: 'Laboratory',
      ),
    );
    await tester.pumpAndSettle();
    // Saved readings are deleted one by one, never by "Not done".
    expect(_key('other-answer-71'), findsNothing);
    cubit.setAnswer('7', '71', const FormAnswer(value: <Object>['x']));
    await tester.pumpAndSettle();
    cubit.setAnswer(
      '7',
      '71',
      const FormAnswer(
        value: [
          {'timestamp': '2026-11-28T08:00:00.000', 'value': '2.1'},
        ],
      ),
    );
    await tester.pumpAndSettle();
    await _tap(tester, 'manage-readings-71');
    expect(find.text('Save this section first.'), findsOneWidget);
    expect(_key('readings-sheet'), findsNothing);

    cubit.discard('7', ['71']);
    await tester.pumpAndSettle();
    loads = 0;
    await _tap(tester, 'manage-readings-71');
    await _tap(tester, 'reading-delete-1');
    await _tap(tester, 'nl-question-yes');
    expect(server.deleted, ['1']);
    expect(loads, 1);
  }, variant: desktopWidths);
}
