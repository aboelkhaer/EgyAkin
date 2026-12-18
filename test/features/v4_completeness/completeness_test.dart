import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/features/v4_completeness/domain/all_normal.dart';
import 'package:egy_akin/features/v4_completeness/domain/completeness.dart';
import 'package:egy_akin/features/home/data/models/home_model_response.dart';
import 'package:flutter_test/flutter_test.dart';

dynamic _fixture(String name) =>
    jsonDecode(File('test/fixtures/api/v4/$name').readAsStringSync());

void main() {
  group('CompletenessReport', () {
    test('reads the server completeness fixture', () {
      final r = CompletenessReport.fromResponse(_fixture('completeness.json'));
      expect(r.percent, 25);
      expect(r.minimumComplete, isFalse);
      expect(r.followUpDate, isNull);
      expect(r.followUpDue, isFalse);
      expect(r.sections.map((s) => s.sectionId), ['1', '6']);
      expect(r.missingCount, 3);
      expect(r.firstMissing?.questionId, '7');
      expect(r.warnings, isEmpty);
      expect(r.hasIssues, isTrue);
    });

    test('drops full sections; counts when the server sends no count', () {
      final r = CompletenessReport.fromResponse({
        'data': {
          'percent': 72,
          'follow_up_date': '2027-03-18',
          'follow_up_due': true,
          'sections': [
            {'section_id': 2, 'name': 'A', 'missing': []},
            {
              'section_id': 4,
              'name': 'B',
              'missing': [
                {'question_id': 71, 'question': 'K'},
                {'question_id': 72, 'question': 'Na'},
              ],
            },
          ],
        },
      });
      expect(r.sections.single.sectionId, '4');
      expect(r.missingCount, 2);
      expect(r.followUpDate, DateTime(2027, 3, 18));
      expect(r.followUpDue, isTrue);
    });

    test('review joins rule warnings and out-of-range values', () {
      final r = CompletenessReport.fromResponse(_fixture('review.json'));
      expect(r.warnings, hasLength(2));
      expect(r.warnings.first.questionIds, ['120', '45']);
      expect(r.warnings.last.questionIds, ['71']);
      expect(r.warnings.last.sectionId, '4');
    });

    test('live P1-L6 review: severity review, numeric ids', () {
      final r = CompletenessReport.fromResponse(_fixture('review-p1l6.json'));
      expect(r.percent, 100);
      expect(r.missingCount, 0);
      expect(r.warnings, hasLength(2));
      final rule = r.warnings.first;
      expect(rule.severity, 'review');
      expect(rule.isInfo, isFalse);
      expect(rule.questionIds, ['79', '82']);
      expect(rule.sectionId, '8');
      expect(r.warnings.last.severity, isNull);
      expect(r.warnings.last.questionIds, ['71']);
      // Warnings still count as issues: "Submit anyway" is offered.
      expect(r.hasIssues, isTrue);
    });

    test('bad bodies give an empty report, percent clamped', () {
      expect(CompletenessReport.fromResponse(null).percent, 0);
      expect(CompletenessReport.fromResponse('x').hasIssues, isFalse);
      final r = CompletenessReport.fromResponse({
        'data': {'percent': '140', 'sections': 'nope'},
      });
      expect(r.percent, 100);
      expect(r.sections, isEmpty);
    });
  });

  group('AllNormal', () {
    const qs = [
      NormalValueQuestion(questionId: '1', normalValue: 'No'),
      NormalValueQuestion(questionId: '2', normalValue: 'Normal'),
      NormalValueQuestion(questionId: '3', normalValue: 'None'),
      NormalValueQuestion(questionId: '4'),
    ];

    test('fills only empty questions with a normal value', () {
      final fills = AllNormal.fillsFor(qs, {
        '1': 'Yes',
        '2': '  ',
        '3': {'answers': <String>[]},
        '4': null,
      });
      expect(fills, {'2': 'Normal', '3': 'None'});
    });

    test('never overwrites an answered list or map', () {
      final fills = AllNormal.fillsFor(qs, {
        '1': ['a'],
        '2': {'answers': 'x'},
        '3': 0,
      });
      expect(fills, isEmpty);
    });
  });

  group('home v4 fields', () {
    test('v3 home leaves them null', () {
      final p = PatientHomeDataModel.fromJson({'id': 1, 'name': 'A'});
      expect(p.missingCount, isNull);
      expect(p.minimumComplete, isNull);
      expect(HomeDataModelResponse.fromJson({}).followUpDue, isNull);
    });

    test('v4 home reads them', () {
      final p = PatientHomeDataModel.fromJson({
        'id': 1,
        'missing_count': '3',
        'minimum_complete': 0,
        'percent': 64,
        'follow_up_date': '2027-01-05',
        'follow_up_due': true,
      });
      expect(p.missingCount, 3);
      expect(p.minimumComplete, isFalse);
      expect(p.completenessPercent, 64);
      expect(p.followUpDue, isTrue);
      final home = HomeDataModelResponse.fromJson({
        'follow_up_due_count': '5',
        'follow_up_due': [
          {'id': 9, 'follow_up_date': '2027-01-05'},
        ],
      });
      expect(home.followUpDue?.single.id, 9);
      expect(home.followUpDueCount, 5);
    });
  });
}
