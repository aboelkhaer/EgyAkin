import '../../v4_form/domain/number_normalizer.dart';

/// Birth date, age and sex read from an Egyptian national ID, `C YYMMDD GG SSSS X`, with
/// the server's rules (`EgyptianNationalId`). Read on the device, so the ID
/// is not sent anywhere for it.
class NationalIdPerson {
  const NationalIdPerson({
    required this.born,
    required this.age,
    required this.gender,
  });

  final DateTime born;

  /// Full years.
  final int age;

  /// male | female
  final String gender;

  /// Governorate of birth, digits 8 and 9; 88 is "born outside Egypt".
  static const governorates = {
    ...['01', '02', '03', '04', '11', '12', '13', '14', '15', '16', '17'],
    ...['18', '19', '21', '22', '23', '24', '25', '26', '27', '28', '29'],
    ...['31', '32', '33', '34', '35', '88'],
  };

  /// Null when the ID cannot be an Egyptian one.
  static NationalIdPerson? parse(String value, {DateTime? today}) {
    final digits = NumberNormalizer.normalize(value);
    if (!RegExp(r'^[23]\d{13}$').hasMatch(digits)) return null;
    final year =
        (digits[0] == '2' ? 1900 : 2000) + int.parse(digits.substring(1, 3));
    final month = int.parse(digits.substring(3, 5));
    final day = int.parse(digits.substring(5, 7));
    final born = DateTime(year, month, day);
    // DateTime rolls 31 February over instead of refusing it.
    if (born.month != month || born.day != day) return null;
    final now = today ?? DateTime.now();
    if (born.isAfter(now)) return null;
    if (!governorates.contains(digits.substring(7, 9))) return null;
    return NationalIdPerson(
      born: born,
      age: fullYears(born, now),
      gender: int.parse(digits[12]).isOdd ? 'male' : 'female',
    );
  }

  /// Completed months, for an age under two years.
  static int fullMonths(DateTime born, DateTime on) =>
      (on.year - born.year) * 12 +
      on.month -
      born.month -
      (on.day < born.day ? 1 : 0);

  static int fullYears(DateTime born, DateTime on) {
    final hadBirthday =
        on.month > born.month || (on.month == born.month && on.day >= born.day);
    return on.year - born.year - (hadBirthday ? 0 : 1);
  }
}
