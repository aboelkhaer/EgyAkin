import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/domain/form_status.dart';
import 'package:egy_akin/features/v4_form/domain/national_id.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab_cubit.dart';
import 'package:egy_akin/features/v4_labs/domain/lab_table.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every question whose place in the code was its id, by the ids of today and
/// by what the server says it is.
FormQuestion _q(int id, {String type = 'string', Map<String, Object?> marks = const {}}) =>
    FormQuestion.fromJson({
      'id': id,
      'question': 'Q$id',
      'type': type,
      ...marks,
    })!;

PatientForm _form(List<FormQuestion> questions, {bool locked = false}) =>
    PatientForm(
      patientId: '12',
      episodeId: '7',
      sections: [
        FormSection(id: '1', name: 'One', locked: locked, questions: questions),
      ],
    );

void main() {
  test('a server without marks: the ids of today', () {
    expect([for (final id in [1, 4, 5, 6, 7]) _q(id).isIdentity], [
      true,
      true,
      true,
      true,
      false,
    ]);
    for (final id in [48, 49, 50, 51, 52, 53, 54, 159]) {
      expect(_q(id).isVitalSign, isTrue, reason: '$id');
    }
    expect(_q(71).isVitalSign, isFalse);
    expect(LabRow.of(_q(71, type: 'repeatable')).isCreatinine, isTrue);
    expect(LabRow.of(_q(48, type: 'repeatable')).isVital, isTrue);
    expect(_q(4).role, QuestionRole.nationalId);
    expect(_q(71).locked, isFalse);
    final targets = NationalIdTargets.of([_q(7), _q(8), _q(11)]);
    expect((targets.age, targets.gender, targets.governorate), ('7', '8', '11'));
  });

  test('the marks count, whatever the ids are', () {
    final id = _q(904, marks: {
      'role': 'national_id',
      'is_identity': true,
      'is_vital_sign': false,
    });
    expect((id.role, id.isIdentity), (QuestionRole.nationalId, true));
    // An id of today that is something else now.
    final other = _q(4, marks: {
      'role': null,
      'is_identity': false,
      'is_vital_sign': false,
    });
    expect((other.role, other.isIdentity), (null, false));
    final creatinine = LabRow.of(
      _q(971, type: 'repeatable', marks: {'role': 'creatinine'}),
    );
    expect(creatinine.isCreatinine, isTrue);
    expect(
      LabRow.of(
        _q(948, type: 'repeatable', marks: {'is_vital_sign': true}),
      ).isVital,
      isTrue,
    );
    final targets = NationalIdTargets.of([
      _q(907, marks: {'role': 'age'}),
      _q(908, marks: {'role': 'gender'}),
      _q(911, marks: {'role': 'governorate'}),
    ]);
    expect(
      (targets.age, targets.gender, targets.governorate),
      ('907', '908', '911'),
    );
  });

  test('one locked question in an open section', () async {
    final form = _form([
      _q(20, marks: {'locked': true, 'mandatory': true}),
      _q(21, marks: {'mandatory': true}),
    ]);
    expect(form.openQuestionIds, {'21'});
    expect(FormReader(form).summaryOf(form.sections.single).missing, 1);
    final c = DataTabCubit(
      loadForm: (_) async => form,
      episodes: const [DataEpisode(id: '7', name: 'AKI')],
      saveAnswers: (_) async => throw Exception('not reached'),
    );
    await c.load();
    c.setAnswer('7', '20', const FormAnswer(value: 'x', source: 'manual'));
    c.setAnswer('7', '21', const FormAnswer(value: 'y', source: 'manual'));
    expect(
      [for (final i in c.pendingItems('7', '1')) '${i['question_id']}'],
      ['21'],
    );
    await c.close();
  });

  test('a locked section still says what it lacks', () {
    final form = _form([
      _q(20, marks: {'locked': true, 'mandatory': true}),
    ], locked: true);
    expect(FormReader(form).summaryOf(form.sections.single).missing, 1);
  });

  test('a corrected national ID corrects what the first one filled', () {
    final second = NationalIdResult.fromResponse({
      'value': true,
      'data': {
        'valid': true,
        'birth_date': '1980-01-01',
        'age': 46,
        'gender': 'Female',
        'governorate': 'Giza',
      },
    });
    const filled = {'7': '36', '8': 'Male', '11': 'Cairo'};
    expect(
      NationalIdFill.fillsFor(second, const {
        '7': '36',
        '8': 'Male',
        // Changed by hand since.
        '11': 'Aswan',
      }, filled: filled),
      {'7': '46', '8': 'Female'},
    );
  });

  test('the answers of a closed episode move with what they were typed '
      'over', () async {
    final at = DateTime.utc(2026, 12, 1);
    FormQuestion answered() => FormQuestion(
      id: '30',
      question: 'Job',
      type: 'string',
      answer: FormAnswer(value: 'Nurse', updatedAt: at),
    );
    final c = DataTabCubit(
      loadForm: (episode) async => PatientForm(
        patientId: '12',
        episodeId: episode,
        sections: [
          FormSection(
            id: '1',
            name: 'Person',
            scopeDefault: 'patient',
            questions: [answered()],
          ),
        ],
      ),
      episodes: const [
        DataEpisode(id: '7', name: 'AKI'),
        DataEpisode(id: '8', name: 'CKD'),
      ],
      saveAnswers: (_) async => throw Exception('not reached'),
    );
    await c.load();
    expect(c.state.patientLevelEpisodeId, '7');
    c.setAnswer('7', '30', const FormAnswer(value: 'Doctor'));
    expect(c.seenOf('7', '30')?.at, at);
    await c.updateEpisodes(const [
      DataEpisode(id: '8', name: 'CKD'),
    ], activeClassifications: const {});
    expect(c.state.drafts['8']?['30']?.value, 'Doctor');
    expect(c.seenOf('8', '30')?.at, at);
    expect(c.seenOf('7', '30'), isNull);
    await c.close();
  });
}
