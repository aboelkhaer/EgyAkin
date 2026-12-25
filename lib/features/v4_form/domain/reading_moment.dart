import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/widgets.dart';

/// When a reading was taken, as the doctor chose it: the day is never moved
/// by the time zone of this device, and the time is there only when one is
/// known.
class ReadingMoment implements Comparable<ReadingMoment> {
  const ReadingMoment(this.day, {this.time});

  final DateTime day;

  /// `14:30`; null when only a day was chosen.
  final String? time;

  /// From `observed_on` and `observed_time`; an older server sends
  /// `observed_at` only, read in this device's time as before.
  static ReadingMoment? fromJson(Map<dynamic, dynamic> raw) {
    final on = DateTime.tryParse('${raw['observed_on'] ?? ''}');
    if (on != null) {
      final time = '${raw['observed_time'] ?? ''}';
      return ReadingMoment(
        DateTime(on.year, on.month, on.day),
        time: time.isEmpty ? null : time,
      );
    }
    final at = DateTime.tryParse('${raw['observed_at'] ?? ''}')?.toLocal();
    return at == null ? null : ReadingMoment.at(at);
  }

  /// A moment of the clock; midnight is a day without a time.
  factory ReadingMoment.at(DateTime at) => ReadingMoment(
    DateTime(at.year, at.month, at.day),
    time: at.hour == 0 && at.minute == 0 ? null : _clock(at),
  );

  /// The `timestamp` inside a stored answer, already the doctor's own clock.
  static ReadingMoment? stored(String timestamp) {
    final m = RegExp(
      r'^(\d{4})-(\d{2})-(\d{2})(?:[T ](\d{2}):(\d{2}))?',
    ).firstMatch(timestamp);
    if (m == null) return null;
    int part(int i) => int.parse(m[i] ?? '0');
    return ReadingMoment.at(
      DateTime(part(1), part(2), part(3), part(4), part(5)),
    );
  }

  /// Whether a person chose the `timestamp` of a stored reading. Older files
  /// hold values without one, or with the moment the server saved them (it has
  /// seconds, or an offset): neither says when the test was. The same rule as
  /// the server's `ReadingDate`.
  static bool isChosen(Object? timestamp) {
    final m = RegExp(
      r'^\d{4}-\d{2}-\d{2}(?:[T ](\d{2}:\d{2})(?::(\d{2}))?(?:\.\d+)?(Z|[+-]\d{2}:?\d{2})?)?$',
      caseSensitive: false,
    ).firstMatch('${timestamp ?? ''}'.trim());
    if (m == null || !const {null, '00'}.contains(m[2])) return false;
    return (m[1] ?? '00:00') == '00:00' ||
        const {null, 'Z'}.contains(m[3]?.toUpperCase());
  }

  /// Today, without a time.
  factory ReadingMoment.today() {
    final now = DateTime.now();
    return ReadingMoment(DateTime(now.year, now.month, now.day));
  }

  ReadingMoment onDay(DateTime day) =>
      ReadingMoment(DateTime(day.year, day.month, day.day), time: time);

  ReadingMoment atTime(String? time) => ReadingMoment(day, time: time);

  /// As it is sent: `2026-12-24`, or `2026-12-24T14:30:00`. The server reads
  /// it on the clock of the hospital.
  String get stamp {
    final date = DayFirstDate.stored(day);
    return time == null ? date : '${date}T$time:00';
  }

  static String _clock(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:'
      '${d.minute.toString().padLeft(2, '0')}';

  /// "24 Dec 2026" or "24 Dec 2026, 14:30".
  String label(BuildContext context, {bool withTime = true}) => [
    context.nlDates().format(day),
    if (withTime && time != null) time!,
  ].join(context.isArabicPage ? '، ' : ', ');

  @override
  int compareTo(ReadingMoment other) {
    final byDay = day.compareTo(other.day);
    return byDay != 0 ? byDay : (time ?? '').compareTo(other.time ?? '');
  }

  @override
  bool operator ==(Object other) =>
      other is ReadingMoment && other.day == day && other.time == time;

  @override
  int get hashCode => Object.hash(day, time);
}

extension on BuildContext {
  bool get isArabicPage => Directionality.of(this) == TextDirection.rtl;
}
