import 'package:egy_akin/app/constants/app_strings.dart';
import 'package:egy_akin/features/v4_form/domain/number_normalizer.dart';

/// The numbers the GFR calculator asks for, with the limits the website's
/// calculators use, in the unit the equations expect (creatinine in mg/dL).
enum GfrInput {
  age(18, 120, AppStrings.pleaseEnterAge),
  creatinine(0.1, 40, AppStrings.pleaseEnterCreatinineLevel),
  cystatin(0.1, 15, AppStrings.pleaseEnterCystatinLevel),
  height(30, 250, AppStrings.pleaseEnterHeight),
  weight(1, 400, AppStrings.pleaseEnterWeight);

  const GfrInput(this.min, this.max, this.emptyMessage);

  final double min;
  final double max;

  /// Translation key shown when the box is empty.
  final String emptyMessage;

  /// Why [text] cannot be used, as a translated message, or null when it can.
  /// [perUnit] turns the typed unit into the equation's (88.4 for µmol/L).
  String? problem(
    String? text,
    String Function(String key) tr, {
    double perUnit = 1,
  }) {
    if (text == null || text.trim().isEmpty) return tr(emptyMessage);
    if (accepts(text, perUnit: perUnit)) return null;
    if (this == GfrInput.age) return tr(AppStrings.gfrAdultsOnly);
    return tr(AppStrings.gfrValueRange)
        .replaceAll('{min}', _short(min * perUnit))
        .replaceAll('{max}', _short(max * perUnit));
  }

  /// Whether [text] is one number inside the limits.
  bool accepts(String text, {double perUnit = 1}) {
    final value = NumberNormalizer.parse(text);
    if (value == null) return false;
    // The tolerance is for the unit conversion (3536 µmol/L is 40 mg/dL).
    final converted = value / perUnit;
    return converted >= min - 1e-9 && converted <= max + 1e-9;
  }

  /// "0.1", "8.84" or "3536": no trailing zeros.
  static String _short(double value) => value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');
}
