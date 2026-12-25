import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _months = {
  'يناير': 'Jan',
  'فبراير': 'Feb',
  'مارس': 'Mar',
  'أبريل': 'Apr',
  'مايو': 'May',
  'يونيو': 'Jun',
  'يوليو': 'Jul',
  'أغسطس': 'Aug',
  'سبتمبر': 'Sep',
  'أكتوبر': 'Oct',
  'نوفمبر': 'Nov',
  'ديسمبر': 'Dec',
};

/// [text] as an English page writes it: without the marks that keep a number
/// or a date in its own order, and with the months in English.
String _plain(String text) => text
    .replaceAll(RegExp('[\u2066-\u2069]'), '')
    .replaceAllMapped(
      RegExp(_months.keys.join('|')),
      (m) => _months[m[0]]!,
    );

/// Finds [text] on an English page and on an Arabic one, where its dates and
/// numbers carry order marks and the months are in Arabic.
Finder findDated(String text) => find.byWidgetPredicate(
  (w) => w is Text && w.data != null && _plain(w.data!) == text,
  description: '"$text"',
);
