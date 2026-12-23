/// Same rules as the server's `NumberNormalizer` (v4): Arabic-Indic ٠–٩ and
/// Persian ۰–۹ become 0–9, `٫` and `,` become `.`, spaces are removed.
abstract final class NumberNormalizer {
  static const _arabicZero = 0x0660;
  static const _persianZero = 0x06F0;

  /// Normalises what the doctor typed, keeping anything else as typed.
  static String normalize(String input) {
    final out = StringBuffer();
    for (final rune in input.runes) {
      if (rune >= _arabicZero && rune <= _arabicZero + 9) {
        out.writeCharCode(0x30 + rune - _arabicZero);
      } else if (rune >= _persianZero && rune <= _persianZero + 9) {
        out.writeCharCode(0x30 + rune - _persianZero);
      } else if (rune == 0x066B || rune == 0x2C) {
        // ٫ (Arabic decimal separator) and ,
        out.write('.');
      } else if (rune == 0x20 || rune == 0xA0 || rune == 0x09) {
        continue;
      } else {
        out.writeCharCode(rune);
      }
    }
    return out.toString();
  }

  /// Arabic and Persian digits as 0–9, everything else as typed: for ID and
  /// phone numbers, where a comma or a space is not a decimal point.
  static String latinDigits(String input) => String.fromCharCodes([
    for (final rune in input.runes)
      if (rune >= _arabicZero && rune <= _arabicZero + 9)
        0x30 + rune - _arabicZero
      else if (rune >= _persianZero && rune <= _persianZero + 9)
        0x30 + rune - _persianZero
      else
        rune,
  ]);

  /// Whether a lab takes the text: a number, or one below or above what the
  /// device measures ("<0.1", ">1000").
  static bool isReading(String input) {
    final text = normalize(input);
    return parse(RegExp('^[<>]').hasMatch(text) ? text.substring(1) : text) !=
        null;
  }

  /// The start of a number still being typed: "-", ".", "<".
  static bool isUnfinished(String input) =>
      RegExp(r'^[<>]?[-+]?\.?$').hasMatch(normalize(input));

  /// The number, or null when the text is not one after normalising.
  static double? parse(String input) {
    final normalized = normalize(input);
    if (normalized.isEmpty) return null;
    if (!RegExp(r'^[-+]?(\d+\.?\d*|\.\d+)$').hasMatch(normalized)) {
      return null;
    }
    return double.tryParse(normalized);
  }
}
