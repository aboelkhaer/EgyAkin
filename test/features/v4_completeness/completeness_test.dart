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
    test('reads the completeness fixture and drops full sections', () {
      final r = CompletenessReport.fromResponse(_fixture('completeness.json'));
      expect(r.percent, 72);
      expect(r.minimumComplete, isFalse);
      expect(r.followUpDate, DateTime(2027, 3, 18));
      expect(r.sections.map((s) => s.sectionId), ['4', '6']);
      expect(r.missingCount, 3);
      expect(r.firstMissing?.questionId, '71');
      expect(r.warnings, isEmpty);
      expect(r.hasIssues, isTrue);
    });

    test('review joins rule warnings and out-of-range values', () {
      final r = CompletenessReport.fromResponse(_fixture('review.json'));
      expect(r.warnings, hasLength(2));
      expect(r.warnings.first.questionIds, ['120', '45']);
      expect(r.warnings.last.questionIds, ['71']);
      expect(r.warnings.last.sectionId, '4');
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
      });
      expect(p.missingCount, 3);
      expect(p.minimumComplete, isFalse);
      expect(p.completenessPercent, 64);
      final home = HomeDataModelResponse.fromJson({
        'follow_up_due': [
          {'id': 9, 'follow_up_date': '2027-01-05'},
        ],
      });
      expect(home.followUpDue?.single.id, 9);
    });
  });
}
