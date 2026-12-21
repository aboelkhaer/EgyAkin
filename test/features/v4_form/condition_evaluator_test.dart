import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/features/v4_form/domain/condition_evaluator.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/domain/form_status.dart';
import 'package:flutter_test/flutter_test.dart';

dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

FormQuestion _q(
  String id, {
  String type = 'select',
  List<Map<String, Object?>> conditions = const [],
  bool mandatory = false,
}) => FormQuestion.fromJson({
  'id': id,
  'question': 'Q$id',
  'type': type,
  'mandatory': mandatory,
  'conditions': conditions,
})!;

Map<String, Object?> _cond(
  String op, {
  String? on,
  Object? value,
  int group = 0,
}) => {
  'group': group,
  'operator': op,
  'depends_on_question_id': on,
  'value': value,
};

FormAnswer _a(Object? value, {String state = 'answered', bool confirmed = true}) =>
    FormAnswer(
      value: value,
      state: state,
      confirmed: confirmed,
      carriedFromEpisodeId: confirmed ? null : '9',
    );

/// Visibility of question 't' that depends on question 'd'.
bool _shown(
  List<Map<String, Object?>> conditions,
  FormAnswer? dAnswer, {
  Set<String> active = const {},
  String dType = 'select',
}) {
  final d = _q('d', type: dType);
  final t = _q('t', conditions: conditions);
  return ConditionEvaluator.forForm(
    [d, t],
    drafts: {'d': dAnswer},
    activeClassifications: active,
  ).isQuestionVisible('t');
}

void main() {
  group('operators (same cases as the server ConditionEvaluator)', () {
    test('no conditions: shown', () {
      expect(_shown(const [], null), isTrue);
    });

    test('equals', () {
      final c = [_cond('equals', on: 'd', value: 'Yes')];
      expect(_shown(c, _a('Yes')), isTrue);
      expect(_shown(c, _a('yes')), isTrue, reason: 'case-insensitive');
      expect(_shown(c, _a('No')), isFalse);
      expect(_shown(c, null), isFalse);
    });

    test('in / not_in, including a multiple answer', () {
      final inC = [
        _cond('in', on: 'd', value: ['Yes', 'Recently discovered']),
      ];
      expect(_shown(inC, _a('Recently discovered')), isTrue);
      expect(_shown(inC, _a('No')), isFalse);
      expect(_shown(inC, _a(['No', 'Yes']), dType: 'multiple'), isTrue);

      final notIn = [
        _cond('not_in', on: 'd', value: ['No']),
      ];
      expect(_shown(notIn, _a('Yes')), isTrue);
      expect(_shown(notIn, _a('No')), isFalse);
      expect(_shown(notIn, null), isTrue, reason: 'empty is not "No"');
    });

    test('gt / lt on numbers, comma decimals and the latest reading', () {
      final gt = [_cond('gt', on: 'd', value: 1.5)];
      expect(_shown(gt, _a('2')), isTrue);
      expect(_shown(gt, _a('1,4')), isFalse);
      expect(_shown(gt, _a('abc')), isFalse);
      expect(_shown(gt, null), isFalse);
      final readings = [
        {'timestamp': '2026-11-01T08:00:00.000', 'value': '3.0'},
        {'timestamp': '2026-11-28T08:00:00.000', 'value': '1.1'},
      ];
      expect(_shown(gt, _a(readings), dType: 'repeatable'), isFalse);
      final lt = [_cond('lt', on: 'd', value: '1.5')];
      expect(_shown(lt, _a(readings), dType: 'repeatable'), isTrue);
    });

    test('answered / not_answered', () {
      final answered = [_cond('answered', on: 'd')];
      expect(_shown(answered, _a('x')), isTrue);
      expect(_shown(answered, null), isFalse);
      expect(_shown(answered, _a(null, state: 'unknown')), isTrue);
      final notAnswered = [_cond('not_answered', on: 'd')];
      expect(_shown(notAnswered, null), isTrue);
      expect(_shown(notAnswered, _a('x')), isFalse);
    });

    test('a picked state has no value', () {
      final unknown = _a(null, state: 'unknown');
      expect(_shown([_cond('equals', on: 'd', value: 'Yes')], unknown), isFalse);
      expect(_shown([_cond('not_in', on: 'd', value: ['No'])], unknown), isTrue);
      expect(_shown([_cond('gt', on: 'd', value: 1)], unknown), isFalse);
    });

    test('has_classification reads the active classifications', () {
      final c = [_cond('has_classification', value: 'ckd')];
      expect(_shown(c, null, active: {'aki', 'ckd'}), isTrue);
      expect(_shown(c, null, active: {'aki'}), isFalse);
      final any = [
        _cond('has_classification', value: ['hd', 'pd']),
      ];
      expect(_shown(any, null, active: {'pd'}), isTrue);
    });

    test('an unknown operator shows the question', () {
      expect(_shown([_cond('matches_regex', on: 'd', value: '.*')], null), isTrue);
    });
  });

  group('groups', () {
    test('rows in a group are AND, groups are OR', () {
      final d = _q('d');
      final e = _q('e');
      final t = _q(
        't',
        conditions: [
          _cond('equals', on: 'd', value: 'Yes', group: 1),
          _cond('equals', on: 'e', value: 'Yes', group: 1),
          _cond('equals', on: 'd', value: 'Unsure', group: 2),
        ],
      );
      bool shown(String? dv, String? ev) => ConditionEvaluator.forForm(
        [d, e, t],
        drafts: {'d': dv == null ? null : _a(dv), 'e': ev == null ? null : _a(ev)},
      ).isQuestionVisible('t');

      expect(shown('Yes', 'Yes'), isTrue);
      expect(shown('Yes', 'No'), isFalse);
      expect(shown('Unsure', null), isTrue);
      expect(shown(null, null), isFalse);
    });

    test('a question that depends on a hidden one is hidden too', () {
      final a = _q('a');
      final b = _q('b', conditions: [_cond('equals', on: 'a', value: 'Yes')]);
      final c = _q('c', conditions: [_cond('answered', on: 'b')]);
      final ev = ConditionEvaluator.forForm(
        [a, b, c],
        drafts: {'a': _a('No'), 'b': _a('stale value')},
      );
      expect(ev.isQuestionVisible('b'), isFalse);
      expect(ev.isQuestionVisible('c'), isFalse);
    });

    test('a cycle in admin data does not loop', () {
      final a = _q('a', conditions: [_cond('answered', on: 'b')]);
      final b = _q('b', conditions: [_cond('answered', on: 'a')]);
      final ev = ConditionEvaluator.forForm([a, b]);
      expect(() => ev.isQuestionVisible('a'), returnsNormally);
    });

    test('has_classification ignores letter case, as the server does', () {
      expect(
        _shown(
          [_cond('has_classification', value: 'CKD')],
          null,
          active: {'ckd'},
        ),
        isTrue,
      );
      expect(
        _shown(
          [_cond('has_classification', value: ['aki', 'hd'])],
          null,
          active: {'HD'},
        ),
        isTrue,
      );
    });

    test('a hidden section (or parent section) hides its questions', () {
      final form = PatientForm.fromResponse({
        'data': {
          'patient_id': 1,
          'sections': [
            {
              'id': 1,
              'name': 'Dialysis',
              'conditions': [_cond('has_classification', value: 'hd')],
              'questions': [
                {'id': 10, 'question': 'Access', 'type': 'string'},
              ],
              'children': [
                {
                  'id': 2,
                  'name': 'Session',
                  'questions': [
                    {
                      'id': 20,
                      'question': 'Hours',
                      'type': 'string',
                      'answer': {'value': '4'},
                    },
                  ],
                },
              ],
            },
            {
              'id': 3,
              'name': 'Other',
              'questions': [
                {
                  'id': 30,
                  'question': 'Why',
                  'type': 'string',
                  'conditions': [_cond('answered', on: '20')],
                },
              ],
            },
          ],
        },
      });
      final byId = {for (final q in form.allQuestions) q.id: q};
      final off = FormReader(form);
      for (final id in ['10', '20', '30']) {
        expect(off.statusOf(byId[id]!), QuestionStatus.notApplicable);
      }
      final on = FormReader(form, activeClassifications: {'hd'});
      expect(on.statusOf(byId['20']!), QuestionStatus.answered);
      expect(on.evaluator.isQuestionVisible('30'), isTrue);
    });

    test('section conditions hide the whole section', () {
      final form = PatientForm.fromResponse({
        'value': true,
        'data': {
          'patient_id': 1,
          'sections': [
            {
              'id': 1,
              'name': 'Main',
              'questions': [
                {'id': 1, 'question': 'Dialysis?', 'type': 'select', 'values': ['Yes', 'No']},
              ],
            },
            {
              'id': 2,
              'name': 'Dialysis details',
              'conditions': [
                {'group': 0, 'operator': 'equals', 'depends_on_question_id': 1, 'value': 'Yes'},
              ],
              'questions': [
                {'id': 2, 'question': 'Sessions per week', 'type': 'string', 'mandatory': true},
              ],
            },
          ],
        },
      });
      final hidden = FormReader(form, drafts: {'1': _a('No')});
      final s2 = form.sections[1];
      expect(hidden.summaryOf(s2).visible, isFalse);
      expect(hidden.summaryOf(s2).missing, 0, reason: 'hidden is never missing');
      final shown = FormReader(form, drafts: {'1': _a('Yes')});
      expect(shown.summaryOf(s2).missing, 1);
    });
  });

  group('the contract form (patient-form.json)', () {
    final form = PatientForm.fromResponse(_c('patient-form.json'));

    test('parses sections, questions, answers and instances', () {
      expect(form.patientId, '45');
      expect(form.episodeId, '7');
      expect(form.sections.map((s) => s.key), [
        'history',
        'labs',
        'pd_peritonitis',
      ]);
      final history = form.sections.first;
      expect(history.isPatientLevel, isTrue);
      final dm = history.questions.first;
      expect(dm.scope, 'carried');
      expect(dm.answer!.isCarriedUnconfirmed, isTrue);
      expect(dm.allowedStates, ['unknown', 'not_assessed', 'declined']);
      final scr = form.sections[1].questions.first;
      expect(form.sections[1].questions.map((q) => q.type).skip(4), [
        'computed',
        'computed',
      ]);
      expect(scr.units.map((u) => u.unit), ['mg/dL', 'µmol/L']);
      expect(scr.range.hardMax, 40);
      expect(form.sections[2].instances.single.id, '3');
    });

    test('DM duration follows DM (a carried pre-fill drives conditions)', () {
      final reader = FormReader(form);
      final duration = form.sections.first.questions[1];
      expect(reader.evaluator.isQuestionVisible(duration.id), isTrue);
      final no = FormReader(form, drafts: {'16': _a('No')});
      expect(no.evaluator.isQuestionVisible(duration.id), isFalse);
      expect(no.statusOf(duration), QuestionStatus.notApplicable);
    });

    test('statuses: unconfirmed carried is to confirm, a picked state counts', () {
      final reader = FormReader(form);
      final history = form.sections.first;
      final sum = reader.summaryOf(history);
      expect(sum.toConfirm, 1);
      expect(sum.missing, 0);
      final picked = FormReader(
        form,
        drafts: {'16': _a(null, state: 'declined')},
      );
      expect(picked.statusOf(history.questions.first), QuestionStatus.answered);
      final cleared = FormReader(form, drafts: {'16': null});
      expect(cleared.statusOf(history.questions.first), QuestionStatus.missing);
    });

    test('an unknown question type never crashes and is not counted', () {
      final raw = _c('patient-form.json');
      final questions =
          (raw['data']['sections'] as List).first['questions'] as List;
      questions.add({
        'id': 999,
        'question': 'Body map',
        'type': 'body_map',
        'mandatory': true,
        'conditions': [],
        'answer': null,
      });
      final withUnknown = PatientForm.fromResponse(raw);
      final q = withUnknown.sections.first.questions.last;
      expect(q.isKnownType, isFalse);
      final sum = FormReader(withUnknown).summaryOf(withUnknown.sections.first);
      expect(sum.missing, 0);
    });

    test('a broken row is skipped, not thrown', () {
      final form = PatientForm.fromResponse({
        'value': true,
        'data': {
          'patient_id': 1,
          'sections': [
            {'id': 1, 'name': 'S', 'questions': [null, 'x', {'id': 2}, {'id': 3, 'question': 'Ok', 'type': 'string'}]},
            {'name': 'no id'},
          ],
        },
      });
      expect(form.sections.single.questions.single.id, '3');
    });
  });
}
