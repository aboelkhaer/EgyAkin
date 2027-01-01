import 'package:egy_akin/app/utilities/counted_text.dart';

import '../../../exports.dart';
import '../domain/national_id_person.dart';

/// The age a date of birth gives, as it is said: "54 years", and under two
/// "6 months".
String ageFromBirthDate(BuildContext context, DateTime born) {
  final now = DateTime.now();
  final years = NationalIdPerson.fullYears(born, now);
  if (years >= 2) return context.trCount('{n} years', years);
  final months = NationalIdPerson.fullMonths(born, now);
  return months < 1
      ? context.tr('less than a month')
      : context.trCount('{n} months', months);
}
