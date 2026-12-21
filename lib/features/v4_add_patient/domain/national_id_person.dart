import '../../v4_form/domain/number_normalizer.dart';

/// Age and sex read from an Egyptian national ID, `C YYMMDD GG SSSS X`, with
/// the server's rules (`EgyptianNationalId`). Read on the device, so the ID
/// is not sent anywhere for it.
class NationalIdPerson {
  const NationalIdPerson({required this.age, required this.gender});

  /// Full years.
  final int age;

  /// male | female
  final String gender;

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
    final hadBirthday =
        now.month > month || (now.month == month && now.day >= day);
    return NationalIdPerson(
      age: now.year - year - (hadBirthday ? 0 : 1),
      gender: int.parse(digits[12]).isOdd ? 'male' : 'female',
    );
  }
}
