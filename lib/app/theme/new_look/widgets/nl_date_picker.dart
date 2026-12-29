import 'package:flutter/material.dart';

import '../../../../features/v4_form/domain/number_normalizer.dart';
import '../../../utilities/translation_extension.dart';
import '../new_look_theme.dart';
import 'nl_own_text.dart';
import 'nl_text_field.dart';

/// A date as it is typed in the app: day, month, year.
abstract final class DayFirstDate {
  /// Shown in an empty date box.
  static const pattern = 'DD/MM/YYYY';

  /// `24/12/2026`, `24-12-2026`, `24.12.2026` and `2026-12-24`, also in
  /// Arabic digits. Null when it is not a day that exists: `12/24/2026` is
  /// refused, never read as 24 December.
  static DateTime? parse(String? input) {
    final text = NumberNormalizer.latinDigits(
      input ?? '',
    ).replaceAll(RegExp('[\u200e\u200f\u2066-\u2069 ]'), '');
    final yearFirst = RegExp(
      r'^(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})$',
    ).firstMatch(text);
    final dayFirst = RegExp(
      r'^(\d{1,2})[-/.](\d{1,2})[-/.](\d{4})$',
    ).firstMatch(text);
    final m = yearFirst ?? dayFirst;
    if (m == null) return null;
    int part(int i) => int.parse(m[i]!);
    final (year, month, day) = yearFirst != null
        ? (part(1), part(2), part(3))
        : (part(3), part(2), part(1));
    final date = DateTime(year, month, day);
    return date.year == year && date.month == month && date.day == day
        ? date
        : null;
  }

  static String format(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';

  /// `2026-12-24`, as the server stores a day.
  static String stored(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

/// The calendar of the platform, with typed dates read day first in both
/// languages.
class DayFirstCalendar extends GregorianCalendarDelegate {
  const DayFirstCalendar();

  @override
  String formatCompactDate(DateTime date, MaterialLocalizations _) =>
      DayFirstDate.format(date);

  @override
  DateTime? parseCompactDate(String? inputString, MaterialLocalizations _) =>
      DayFirstDate.parse(inputString);

  @override
  String dateHelpText(MaterialLocalizations _) => DayFirstDate.pattern;
}

/// The one date picker of the app. A date can't be after today unless
/// [lastDate] says so. [birthDate] opens on the years first: a birth date is
/// many months away.
Future<DateTime?> showNLDatePicker({
  required BuildContext context,
  required DateTime firstDate,
  DateTime? initialDate,
  DateTime? lastDate,
  bool birthDate = false,
  TransitionBuilder? builder,
}) {
  final last = lastDate ?? DateTime.now();
  final start = initialDate ?? DateTime.now();
  return showDatePicker(
    context: context,
    // A stored day outside the range would stop the picker from opening.
    initialDate: start.isAfter(last)
        ? last
        : start.isBefore(firstDate)
        ? firstDate
        : start,
    firstDate: firstDate,
    lastDate: last,
    initialDatePickerMode: birthDate ? DatePickerMode.year : DatePickerMode.day,
    calendarDelegate: const DayFirstCalendar(),
    errorFormatText: context.tr(
      'Write the day, the month, then the year: 24/12/2026.',
    ),
    errorInvalidText: context.tr("This date can't be used here."),
    builder: builder,
  );
}

/// A labelled date box: the pattern while it is empty, the month in letters
/// once a day is chosen.
class NLDateField extends StatelessWidget {
  const NLDateField({
    super.key,
    required this.label,
    required this.value,
    required this.onPicked,
    this.required = false,
    this.enabled = true,
    this.firstDate,
    this.lastDate,
    this.birthDate = false,
    this.trailing,
  });

  final String label;
  final DateTime? value;
  final ValueChanged<DateTime> onPicked;
  final bool required;
  final bool enabled;

  /// 1900 when null.
  final DateTime? firstDate;

  /// Today when null.
  final DateTime? lastDate;
  final bool birthDate;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final date = value;
    final shown = date == null ? null : context.nlDates().format(date);
    return NLTextField(
      // The box keeps its first text: a new day is a new box.
      key: ValueKey(shown),
      label: label,
      required: required,
      hint: DayFirstDate.pattern,
      initialValue: shown,
      readOnly: true,
      enabled: enabled,
      trailing: trailing,
      suffixIcon: Icon(
        Icons.calendar_today_rounded,
        size: 18,
        color: NLSoftFields.of(context) ? context.nl.accent : null,
      ),
      onTap: () async {
        final picked = await showNLDatePicker(
          context: context,
          initialDate: date,
          firstDate: firstDate ?? DateTime(1900),
          lastDate: lastDate,
          birthDate: birthDate,
        );
        if (picked != null) onPicked(picked);
      },
    );
  }
}

/// A labelled box for the time of day, `14:30`, or nothing: only a day is
/// known.
class NLTimeField extends StatelessWidget {
  const NLTimeField({
    super.key,
    required this.label,
    required this.value,
    required this.onPicked,
    this.enabled = true,
  });

  final String label;

  /// `14:30`.
  final String? value;

  /// Null when the time was taken away.
  final ValueChanged<String?> onPicked;
  final bool enabled;

  static String _two(int n) => n.toString().padLeft(2, '0');

  Future<void> _pick(BuildContext context) async {
    final parts = value?.split(':').map(int.tryParse).toList();
    final picked = await showTimePicker(
      context: context,
      initialTime: parts == null || parts.length < 2 || parts.contains(null)
          ? TimeOfDay.now()
          : TimeOfDay(hour: parts[0]!, minute: parts[1]!),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) {
      onPicked('${_two(picked.hour)}:${_two(picked.minute)}');
    }
  }

  @override
  Widget build(BuildContext context) => NLTextField(
    key: ValueKey(value),
    label: label,
    hint: '14:30',
    initialValue: value,
    readOnly: true,
    enabled: enabled,
    ltr: true,
    suffixIcon: value == null || !enabled
        ? Icon(
            Icons.schedule_rounded,
            size: 18,
            color: NLSoftFields.of(context) ? context.nl.accent : null,
          )
        : IconButton(
            tooltip: context.tr('Remove'),
            onPressed: () => onPicked(null),
            icon: const Icon(Icons.close_rounded, size: 18),
          ),
    onTap: () => _pick(context),
  );
}
