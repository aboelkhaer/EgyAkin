/// The two boxes of an old decimal question: the whole number and what
/// follows the point.
class DecimalBoxes {
  const DecimalBoxes(this.whole, this.decimal);

  /// The boxes of a stored answer; both empty when there is none.
  factory DecimalBoxes.of(dynamic answer) {
    final number = answer is num
        ? answer.toDouble()
        : double.tryParse('${answer ?? ''}'.trim());
    if (number == null) return const DecimalBoxes('', '');
    final parts = number.toString().split('.');
    final decimal = parts.length > 1 ? parts[1] : '';
    return DecimalBoxes(
      parts[0],
      decimal.length > maxDecimals
          ? decimal.substring(0, maxDecimals)
          : decimal.padRight(2, '0'),
    );
  }

  static const maxWhole = 4;
  static const maxDecimals = 3;

  final String whole;
  final String decimal;

  /// The number in the boxes; null when the doctor left them empty, so that
  /// "not measured" is never saved as 0.
  double? get value {
    final wholeText = whole.trim();
    final decimalText = decimal.trim();
    if (wholeText.isEmpty && RegExp(r'^0*$').hasMatch(decimalText)) return null;
    return double.tryParse(
      '${wholeText.isEmpty ? '0' : wholeText}'
      '.${decimalText.isEmpty ? '0' : decimalText}',
    );
  }
}
