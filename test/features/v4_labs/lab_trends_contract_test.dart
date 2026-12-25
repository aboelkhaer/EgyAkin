import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/features/v4_labs/domain/lab_trends.dart';
import 'package:flutter_test/flutter_test.dart';

/// Laravel P4-L5 part 1 contract fixtures (copied from EGYAKINAPP).
dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

void main() {
  test('eGFR: virtual series, G bands, slope, no reference range', () {
    final s = LabSeries.fromResponse(_c('patient-lab-egfr.json'), code: 'egfr');
    expect(s.code, 'egfr');
    expect(s.questionId, isNull);
    expect([s.refMin, s.refMax], [null, null]);
    expect(s.points, hasLength(3));
    expect(s.points.every((p) => p.outOfRange == null), isTrue);
    expect(s.bands.map((b) => b.label), ['G1', 'G2', 'G3a', 'G3b', 'G4', 'G5']);
    expect(s.bands.first.max, isNull);
    expect(s.bands.last.min, 0);
    expect(s.slope!.value, -8.1);
    expect(s.slope!.unit, 'mL/min/1.73 m²/year');
    expect(s.shaded, isEmpty);
  });

  test('creatinine: AKI episode shaded, open-ended', () {
    final s = LabSeries.fromResponse(
      _c('patient-lab-creatinine.json'),
      code: 'creatinine',
    );
    expect(s.code, '71');
    expect(s.questionId, '71');
    expect(s.shaded.single.label, 'AKI stage 2');
    expect(s.shaded.single.from, DateTime(2026, 11, 10));
    expect(s.shaded.single.to, isNull);
    expect(s.slope, isNull);
    expect(s.bands, isEmpty);
    // A reading whose day nobody wrote is in no point of the chart.
    expect(s.points.map((p) => p.value), [0.9, 2.1, 1.4]);
    expect(s.undated.single.value, 3.4);
    expect(s.undated.single.outOfRange, OutOfRange.high);
  });

  test('plain and empty series still parse', () {
    expect(
      LabSeries.fromResponse(_c('patient-lab.json'), code: '71').points,
      isNotEmpty,
    );
    expect(
      LabSeries.fromResponse(_c('patient-lab-empty.json'), code: '71').isEmpty,
      isTrue,
    );
  });

  test('out of range now', () {
    final out = OutOfRangeLab.listFromResponse(
      _c('patient-labs-out-of-range.json'),
    );
    expect(out.map((o) => o.code), ['71', '98']);
    expect(out.first.side, OutOfRange.high);
    expect(out.last.side, OutOfRange.low);
    expect(out.last.refMin, 3.5);
  });
}
