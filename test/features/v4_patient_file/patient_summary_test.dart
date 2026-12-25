import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/features/v4_completeness/domain/completeness.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_overview.dart';
import 'package:egy_akin/features/v4_patient_file/domain/patient_summary.dart';
import 'package:flutter_test/flutter_test.dart';

dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

void main() {
  test('summary fixture: kidney function, trends, to do, discussion', () {
    final s = PatientSummary.fromResponse(_c('patient-summary.json'));
    expect(s.hasKidneyFunction, isTrue);
    expect(s.kidneyFunction.first.key, 'egfr_ckd_epi_current');
    expect(s.valueOf('egfr_ckd_epi_current')!.valueText, '38.2');
    expect(s.valueOf('egfr_ckd_epi_discharge')!.computable, isFalse);
    expect(s.valueOf('egfr_ckd_epi_discharge')!.hasValue, isFalse);
    expect(s.trends.single.label, 'Creatinine');
    expect(s.trends.single.direction, -1);
    expect(s.trends.single.latest!.value, 2.1);
    expect(s.todo.map((t) => t.key), ['missing_core', 'follow_up']);
    expect(s.todo.first.sectionId, '6');
    expect(s.discussion!.count, 2);
    expect(s.discussion!.author, 'Dr. Karim Fouad');
    expect(s.hasDiscussion, isTrue);
  });

  test('a text value (bp_percentile, P6-L2) is kept as text', () {
    final v = CalculatedValue.fromJson('bp_percentile', {
      'value': 'Stage 1 hypertension',
      'status': 'computed',
    })!;
    expect(v.hasValue, isTrue);
    expect(v.valueText, 'Stage 1 hypertension');
  });

  test('every value not computable hides the kidney card', () {
    final s = PatientSummary.fromResponse({
      'value': true,
      'data': {
        'kidney_function': {
          'bmi': {
            'value': null,
            'status': 'not_computable',
            'missing': ['Weight'],
          },
        },
        'trends': [],
        'todo': [],
        'discussion': {'count': 0, 'latest': null},
      },
    });
    expect(s.hasKidneyFunction, isFalse);
    expect(s.kidneyFunction.single.missing, ['Weight']);
    expect(s.hasTrends, isFalse);
    expect(s.hasDiscussion, isFalse);
  });

  test('trend out of range from the range or the point flag', () {
    final t = LabTrend.fromJson({
      'label': 'Potassium',
      'high': 5.0,
      'points': [
        {'date': '2026-11-28', 'value': 5.9},
        {'date': '2026-10-01', 'value': 4.1},
      ],
    })!;
    expect(t.latest!.value, 5.9);
    expect(t.direction, 1);
    expect(t.latestOutOfRange, isTrue);
    final flagged = LabTrend.fromJson({
      'label': 'Hb',
      'points': [
        {'date': '2026-11-28', 'value': 9, 'out_of_range': true},
      ],
    })!;
    expect(flagged.latestOutOfRange, isTrue);
  });

  test('files fixture', () {
    final files = PatientFileItem.listFromResponse(_c('patient-files.json'));
    expect(files.map((f) => f.id), ['upload-88-0', 'report-12']);
    expect(files.first.kind, PatientFileKind.upload);
    expect(files.first.isPdf, isTrue);
    expect(files.first.createdBy, 'Dr. Mona Saleh');
    expect(files.last.size, isNull);
  });

  test('overview features.ai_entry, absent is false', () {
    final owner = PatientOverview.fromResponse(
      _c('patient-overview-owner.json'),
    );
    expect(owner.aiEntry, isFalse);
    final on = PatientOverview.fromResponse({
      'value': true,
      'data': {
        'id': 1,
        'features': {'ai_entry': true},
      },
    });
    expect(on.aiEntry, isTrue);
  });

  test('review insights are points to look at, never missing answers', () {
    final r = CompletenessReport.fromResponse({
      'value': true,
      'data': {
        'percent': 100,
        'sections': [],
        'insights': [
          {'rule_key': 'k_high', 'message': 'Potassium is high.'},
        ],
      },
    });
    expect(r.insights.single.message, 'Potassium is high.');
    expect(r.missingCount, 0);
    expect(r.pointsCount, 1);
  });
}
