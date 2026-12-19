import 'package:egy_akin/features/v4_research/presentation/answer_history_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('plain text stays as it is', () {
    expect(formatRevisionValue('Others'), 'Others');
    expect(formatRevisionValue('228'), '228');
  });

  test('a reading shows value and day, not JSON', () {
    expect(
      formatRevisionValue(
        '{"timestamp":"2026-12-18T00:00:00.000","value":"2.9977"}',
      ),
      '3 · 2026-12-18',
    );
  });

  test('long decimals are shortened for display only', () {
    expect(
      formatRevisionValue('{"timestamp":"2026-12-18","value":"2.4531"}'),
      '2.45 · 2026-12-18',
    );
  });

  test('a list of readings is one per line', () {
    expect(
      formatRevisionValue(
        '[{"timestamp":"2026-12-18T00:00:00","value":"1"},{"value":"2"}]',
      ),
      '1 · 2026-12-18\n2',
    );
  });

  test('bad JSON is left alone', () {
    expect(formatRevisionValue('{oops'), '{oops');
  });
}
