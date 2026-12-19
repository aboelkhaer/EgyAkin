import 'dart:convert';
import 'dart:io';

import 'package:egy_akin/features/v4_events/domain/event_record.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:flutter_test/flutter_test.dart';

/// Laravel P3-L2 contract fixtures (copied from EGYAKINAPP 1bb752d4).
dynamic _c(String name) =>
    jsonDecode(File('test/fixtures/api/v4/contract/$name').readAsStringSync());

void main() {
  test('instances: answers as a list with question_id', () {
    final list = EventRecord.listFromResponse(_c('section-instances.json'));
    expect(list.map((r) => r.id), ['31', '36']);
    final first = list.first;
    expect(first.occurredAt, DateTime(2026, 11, 2));
    expect(first.sort, 1);
    expect(first.answers.keys, ['1201', '1202']);
    expect(first.answers['1202']!.value, 'Staphylococcus aureus');
    expect(list.last.answers, isEmpty);
  });

  test('instance created', () {
    final r = EventRecord.fromResponse(_c('section-instance-created.json'))!;
    expect([r.id, r.sort], ['36', 2]);
    expect(r.occurredAt, DateTime(2026, 12, 14));
  });

  test('record save answer', () {
    final s = AnswersSaveResult.fromResponse(
      _c('patient-answers-save-record.json'),
    );
    expect(s.percent, 80);
    expect(s.missingCount, 2);
    expect(s.warnings, isEmpty);
  });
}
