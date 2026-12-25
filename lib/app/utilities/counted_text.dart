import 'package:flutter/widgets.dart';

import 'translation_extension.dart';

/// Which word a number takes. Arabic has one for 1, one for 2, one for 3 to 10
/// (and 103 to 110) and one for the rest; English has one for 1.
enum CountForm { one, two, few, other }

CountForm countForm(int count, {required bool arabic}) {
  if (count == 1) return CountForm.one;
  if (!arabic) return CountForm.other;
  if (count == 2) return CountForm.two;
  final rest = count % 100;
  return rest >= 3 && rest <= 10 ? CountForm.few : CountForm.other;
}

extension CountedText on BuildContext {
  /// The text of [key] with the right word for [count]: `{n} patients` shows
  /// "1 patient", "مريضان", "5 مرضى" or "20 مريضًا".
  ///
  /// The words for one, two and a few are the keys `{n} patients (one)`,
  /// `(two)` and `(few)` of the language files; a missing one falls back to
  /// [key] itself, which is the text for all other numbers. `{n}` and
  /// `{count}` become the number.
  String trCount(String key, int count) {
    final form = countForm(count, arabic: currentLocale?.languageCode == 'ar');
    var text = tr(key);
    if (form != CountForm.other) {
      final formKey = '$key (${form.name})';
      final special = tr(formKey);
      if (special != formKey) text = special;
    }
    return text.replaceAll('{n}', '$count').replaceAll('{count}', '$count');
  }
}
