import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/domain/reading_moment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the day is the one the server names, on every device clock', () {
    final m = ReadingMoment.fromJson({
      // Midnight in Cairo is still the day before in UTC.
      'observed_at': '2026-12-19T22:00:00.000000Z',
      'observed_on': '2026-12-20',
      'observed_time': null,
    })!;
    expect(m.day, DateTime(2026, 12, 20));
    expect(m.time, isNull);
    expect(m.stamp, '2026-12-20');
  });

  test('a known time goes with the day', () {
    final m = ReadingMoment.fromJson({
      'observed_at': '2026-12-20T12:30:00.000000Z',
      'observed_on': '2026-12-20',
      'observed_time': '14:30',
    })!;
    expect(m.stamp, '2026-12-20T14:30:00');
    expect(m.onDay(DateTime(2026, 12, 21)).stamp, '2026-12-21T14:30:00');
    expect(m.atTime(null).stamp, '2026-12-20');
  });

  test('a day a person chose, apart from the moment the server saved', () {
    // The same cases as the server's ReadingDate.
    const cases = {
      '2025-03-01': true,
      '2025-03-01T08:15:00.000': true,
      '2025-03-01 08:15': true,
      '2025-03-01T00:00:00+02:00': true,
      '2025-03-01T08:15:33+02:00': false,
      '2025-03-01T08:15:00+02:00': false,
      '2025-03-01T06:15:33.000Z': false,
      '': false,
      'last week': false,
    };
    cases.forEach((stamp, chosen) {
      expect(ReadingMoment.isChosen(stamp), chosen, reason: stamp);
    });
    expect(ReadingMoment.isChosen(null), isFalse);
  });

  test('the number of a list is its latest reading somebody dated', () {
    expect(
      FormValues.number(const [
        {'timestamp': '2025-03-02T08:00:00.000', 'value': '1.9'},
        {'timestamp': '2026-09-20T12:00:33+03:00', 'value': '3.4'},
      ]),
      1.9,
    );
    expect(
      FormValues.number(const [
        {'value': '3.4'},
      ]),
      3.4,
    );
  });

  test('an older server sends the moment only', () {
    final at = DateTime(2026, 12, 20, 9, 5);
    final m = ReadingMoment.fromJson({
      'observed_at': at.toUtc().toIso8601String(),
    })!;
    expect(m, ReadingMoment.at(at));
    expect(ReadingMoment.fromJson(const {}), isNull);
  });

  test('a stored answer keeps its own clock', () {
    expect(
      ReadingMoment.stored('2026-12-20 14:30:00')!.stamp,
      '2026-12-20T14:30:00',
    );
    expect(ReadingMoment.stored('2026-12-20')!.stamp, '2026-12-20');
    expect(ReadingMoment.stored('yesterday'), isNull);
  });

  test('a day without a time comes before its hours', () {
    final day = DateTime(2026, 12, 20);
    final all = [
      ReadingMoment(day, time: '14:30'),
      ReadingMoment(DateTime(2026, 12, 21)),
      ReadingMoment(day),
      ReadingMoment(day, time: '08:00'),
    ]..sort();
    expect(all.map((m) => m.stamp), [
      '2026-12-20',
      '2026-12-20T08:00:00',
      '2026-12-20T14:30:00',
      '2026-12-21',
    ]);
  });
}
