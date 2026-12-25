import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';

/// The seven days of a week card, up to today: "18–24 Dec", "28 Dec – 3 Jan".
/// The server counts back from this hour, so its own first day would make
/// eight. Null when it sent no dates.
String? weekRange(BuildContext context, WeekRecapModel week) {
  final to = DateTime.tryParse(week.to ?? '')?.toLocal();
  if (to == null) return null;
  final from = DateTime(to.year, to.month, to.day - 6);
  if (from.month == to.month) {
    return '${context.ltr('${from.day}–${to.day}')} '
        '${context.nlDates('MMM').format(to)}';
  }
  final day = context.nlDates('d MMM');
  return '${day.format(from)} – ${day.format(to)}';
}
