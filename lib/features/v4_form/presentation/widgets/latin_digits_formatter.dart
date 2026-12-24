import 'package:flutter/services.dart';

import '../../domain/number_normalizer.dart';

/// ID and phone numbers: Arabic and Persian digits become 0–9 and anything
/// that is not a digit is dropped, with the cursor kept in its place.
class LatinDigitsFormatter extends TextInputFormatter {
  const LatinDigitsFormatter();

  static final _notDigit = RegExp('[^0-9]');

  static String digits(String text) =>
      NumberNormalizer.latinDigits(text).replaceAll(_notDigit, '');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = digits(newValue.text);
    if (text == newValue.text) return newValue;
    final cursor = newValue.selection.extentOffset;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: cursor < 0
            ? text.length
            : digits(newValue.text.substring(0, cursor)).length,
      ),
    );
  }
}
