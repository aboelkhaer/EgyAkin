import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';

enum FollowUpWhen { coming, today, overdue }

/// When a follow-up is due, in the same words everywhere: "Due on 29 Dec"
/// before the day, "Due today", then "Overdue by 3 days".
({String text, FollowUpWhen when})? followUpWords(
  BuildContext context,
  DateTime? date, {
  DateTime? now,
}) {
  if (date == null) return null;
  final today = now ?? DateTime.now();
  final late = DateTime.utc(today.year, today.month, today.day)
      .difference(DateTime.utc(date.year, date.month, date.day))
      .inDays;
  if (late < 0) {
    return (
      text: context
          .tr('Due on {date}')
          .replaceAll('{date}', context.nlDates('d MMM').format(date)),
      when: FollowUpWhen.coming,
    );
  }
  if (late == 0) {
    return (text: context.tr('Due today'), when: FollowUpWhen.today);
  }
  final key = switch (late) {
    1 => 'Overdue by 1 day',
    2 => 'Overdue by 2 days',
    < 11 => 'Overdue by {n} days',
    // Arabic counts more than ten with another form of the word.
    _ => 'Overdue by more than ten: {n} days',
  };
  return (
    text: context.tr(key).replaceAll('{n}', '$late'),
    when: FollowUpWhen.overdue,
  );
}
