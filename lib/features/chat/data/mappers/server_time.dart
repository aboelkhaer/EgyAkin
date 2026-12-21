/// The inbox lists send `last_activity_at` straight from the database, as
/// "2026-12-21 23:49:31": the server's clock (Egypt) with no offset. Read as
/// it stands it would be the device's own time, so a doctor or a browser
/// outside Egypt saw "Now" on old messages.
///
/// A bare value becomes the same moment with its offset; a value that already
/// has one, and anything that is not a date, comes back unchanged.
String? serverTimeWithOffset(String? value) {
  final text = value?.trim() ?? '';
  if (!_bare.hasMatch(text)) return value;
  final wall = DateTime.tryParse('${text.replaceFirst(' ', 'T')}Z');
  if (wall == null) return value;
  return wall
      .subtract(Duration(hours: _isEgyptSummerTime(wall) ? 3 : 2))
      .toIso8601String();
}

final _bare = RegExp(r'^\d{4}-\d{2}-\d{2}[ T]\d{2}:\d{2}(:\d{2}(\.\d+)?)?$');

/// Egypt since 2023: clocks go forward on the last Friday of April at
/// midnight and back at the end of the last Thursday of October.
bool _isEgyptSummerTime(DateTime wall) {
  if (wall.year < 2023) return false;
  final start = _lastWeekday(wall.year, DateTime.april, DateTime.friday);
  final end = _lastWeekday(
    wall.year,
    DateTime.october,
    DateTime.thursday,
  ).add(const Duration(days: 1));
  return !wall.isBefore(start) && wall.isBefore(end);
}

DateTime _lastWeekday(int year, int month, int weekday) {
  final last = DateTime.utc(year, month + 1, 0);
  return last.subtract(Duration(days: (last.weekday - weekday) % 7));
}
