import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart' hide Center;
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/domain/number_range.dart';
import 'package:egy_akin/features/v4_labs/domain/lab_table.dart';
import 'package:egy_akin/features/v4_labs/presentation/day_readings_sheet.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart';
import 'package:flutter_test/flutter_test.dart';

import '../desktop_harness.dart';

const _creatinine = LabRow(
  key: 'q71',
  name: 'Creatinine',
  questionId: '71',
  unit: 'mg/dL',
  units: [
    UnitOption(unit: 'mg/dL', isMain: true),
    UnitOption(unit: 'µmol/L', factor: 0.0113),
  ],
  range: NumberRange(unit: 'mg/dL', refMin: 0.6, refMax: 1.3, hardMax: 50),
  episodeIds: {'7', '9'},
);
const _potassium = LabRow(
  key: 'q80',
  name: 'Potassium',
  questionId: '80',
  unit: 'mmol/L',
  range: NumberRange(unit: 'mmol/L', refMin: 3.5, refMax: 5.1),
  episodeIds: {'7'},
);
const _sodium = LabRow(
  key: 'q81',
  name: 'Sodium',
  questionId: '81',
  unit: 'mmol/L',
  range: NumberRange(unit: 'mmol/L'),
);

Finder _key(String k) => find.byKey(ValueKey(k));

Future<void> _type(WidgetTester tester, String lab, String text) async {
  await tester.enterText(
    find.descendant(
      of: _key('day-value-$lab'),
      matching: find.byType(EditableText),
    ),
    text,
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(_key(key));
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

void main() {
  late List<Map<String, dynamic>> sent;
  Object? refuse;

  setUp(() {
    sent = [];
    refuse = null;
  });

  Future<void> open(
    WidgetTester tester, {
    List<({String id, String name})> episodes = const [],
  }) async {
    await pumpDesktop(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showDayReadingsSheet(
              context,
              title: "Add a day's labs",
              patientName: 'أحمد علي',
              labs: const [_creatinine, _potassium],
              more: const [_sodium],
              episodes: episodes,
              save: (body) async {
                sent.add(body);
                if (refuse case final e?) throw e;
                return const [
                  Observation(id: '1', questionId: '71', warning: 'This value is unusual.'),
                  Observation(id: '2', questionId: '81'),
                ];
              },
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  NLPrimaryButton save(WidgetTester tester) =>
      tester.widget<NLPrimaryButton>(_key('day-save'));

  testWidgets('one day, one save: only the filled boxes are sent', (
    tester,
  ) async {
    await open(tester);
    expect(find.text('أحمد علي'), findsOneWidget);
    expect(save(tester).onPressed, isNull);
    await _type(tester, 'q71', '٢٫٣');
    await _tap(tester, 'day-more');
    await _tap(tester, 'day-add-q81');
    await _type(tester, 'q81', '138');
    expect(save(tester).label, 'Save (2)');
    await _tap(tester, 'day-save');

    final now = DateTime.now();
    expect(sent.single, {
      'observed_at': DayFirstDate.stored(now),
      'readings': [
        {'question_id': '71', 'value': '2.3', 'unit': 'mg/dL'},
        {'question_id': '81', 'value': '138', 'unit': 'mmol/L'},
      ],
    });
    expect(_key('day-readings-sheet'), findsNothing);
    expect(find.text('Saved. This value is unusual.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: desktopWidths);

  testWidgets('words are not saved as a number', (tester) async {
    await open(tester);
    await _type(tester, 'q71', 'high');
    expect(find.text('Enter a number, for example 1.5'), findsOneWidget);
    expect(save(tester).onPressed, isNull);
  }, variant: desktopWidths);

  testWidgets('a refused value is marked in its own box; the rest stays', (
    tester,
  ) async {
    refuse = const PatientApiException(
      PatientApiFailure.invalid,
      errors: {
        'readings.1.value': ['This value is not possible.'],
      },
    );
    await open(tester);
    await _type(tester, 'q71', '2.3');
    await _type(tester, 'q80', '900');
    await _tap(tester, 'day-save');
    expect(_key('day-error'), findsOneWidget);
    expect(
      find.descendant(
        of: _key('day-value-q80'),
        matching: find.text('This value is not possible.'),
      ),
      findsOneWidget,
    );
    expect(find.text('2.3'), findsOneWidget);

    refuse = null;
    await _type(tester, 'q80', '4.2');
    expect(find.text('This value is not possible.'), findsNothing);
    await _tap(tester, 'day-save');
    expect(sent, hasLength(2));
    expect(_key('day-readings-sheet'), findsNothing);
  }, variant: desktopWidths);

  testWidgets('two registries: each shows its own labs', (tester) async {
    await open(
      tester,
      episodes: const [(id: '7', name: 'AKI'), (id: '9', name: 'CKD')],
    );
    expect(_key('day-value-q80'), findsOneWidget);
    await _type(tester, 'q80', '4.2');
    await _tap(tester, 'day-episode-9');
    // CKD does not ask for potassium: it is neither shown nor sent.
    expect(_key('day-value-q80'), findsNothing);
    await _type(tester, 'q71', '2');
    await _tap(tester, 'day-save');
    expect(sent.single['episode_id'], '9');
    expect(sent.single['readings'], [
      {'question_id': '71', 'value': '2', 'unit': 'mg/dL'},
    ]);
  }, variant: desktopWidths);

  testWidgets('leaving with typed values asks first', (tester) async {
    await open(tester);
    await _type(tester, 'q71', '2.3');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_key('day-readings-sheet'), findsOneWidget);
    expect(find.text('The values you typed are not saved.'), findsOneWidget);
  }, variant: desktopWidths);
}
