import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;

/// Text written by the server or a doctor, laid out in the direction of its
/// own language: an English sentence on an Arabic screen keeps its full stop
/// and brackets in place, and a long name is cut at its end. It still sits
/// on the page's start side.
class NLOwnText extends StatelessWidget {
  const NLOwnText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
    this.semanticsLabel,
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final page = Directionality.of(context);
    final own = directionOf(text) ?? page;
    return Text(
      text,
      style: style,
      maxLines: maxLines,
      overflow: overflow,
      semanticsLabel: semanticsLabel,
      textDirection: own == page ? null : own,
      textAlign: own == page || (textAlign ?? TextAlign.start) != TextAlign.start
          ? textAlign
          : (page == TextDirection.rtl ? TextAlign.right : TextAlign.left),
    );
  }

  /// The direction of the first letter; null for numbers and signs only.
  static TextDirection? directionOf(String text) {
    if (intl.Bidi.startsWithRtl(text)) return TextDirection.rtl;
    if (intl.Bidi.startsWithLtr(text)) return TextDirection.ltr;
    return null;
  }
}

/// A person's name in a line of the other language.
extension NLNames on BuildContext {
  /// [name] kept in its own order: "Dr. منى سامي · 25 Dec" would otherwise
  /// show as "Dr. 25 · منى سامي Dec", and the stars of a hidden name would
  /// jump to its other end. As it is when it is in the page's language.
  String nameInLine(String name) {
    final own = NLOwnText.directionOf(name);
    return own == null || own == Directionality.of(this)
        ? name
        : '\u2068$name\u2069';
  }
}

/// Numbers with their unit, doses and ranges inside an Arabic sentence.
extension NLNumbers on BuildContext {
  /// "5 mg", "0.6–1.3" or "2.1 mg/dL" kept in its own order on an Arabic
  /// page, where it would read "mg 5" and "1.3–0.6". As it is in English.
  String ltr(String text) =>
      text.isEmpty || Directionality.of(this) != TextDirection.rtl
      ? text
      : '\u2066$text\u2069';
}

/// Dates on the v4 screens: day, month in letters, year, in both languages,
/// kept in their own order inside the sentence around them.
extension NLDates on BuildContext {
  NLDateFormat nlDates([String pattern = 'd MMM yyyy']) => NLDateFormat._(
    intl.DateFormat(pattern, 'en_US'),
    Directionality.of(this) == TextDirection.rtl,
  );
}

class NLDateFormat {
  const NLDateFormat._(this._format, this._arabic);

  final intl.DateFormat _format;
  final bool _arabic;

  static const _months = {
    'Jan': 'يناير',
    'Feb': 'فبراير',
    'Mar': 'مارس',
    'Apr': 'أبريل',
    'May': 'مايو',
    'Jun': 'يونيو',
    'Jul': 'يوليو',
    'Aug': 'أغسطس',
    'Sep': 'سبتمبر',
    'Oct': 'أكتوبر',
    'Nov': 'نوفمبر',
    'Dec': 'ديسمبر',
  };

  static const _days = {
    'Sat': 'السبت',
    'Sun': 'الأحد',
    'Mon': 'الاثنين',
    'Tue': 'الثلاثاء',
    'Wed': 'الأربعاء',
    'Thu': 'الخميس',
    'Fri': 'الجمعة',
  };

  String format(DateTime date) {
    final text = _format.format(date);
    if (!_arabic) return text;
    var letters = false;
    final arabic = text.replaceAllMapped(RegExp('[A-Za-z]+'), (m) {
      final word = m[0]!;
      if (word == 'AM') return 'ص';
      if (word == 'PM') return 'م';
      final short = word.length < 3 ? word : word.substring(0, 3);
      final own = _months[short] ?? _days[short];
      letters |= own != null;
      return own ?? word;
    });
    // One piece for the sentence around it: a date with a month's name reads
    // from right to left, one of numbers only from left to right.
    return '${letters ? '\u2067' : '\u2066'}${arabic.replaceAll(',', '،')}\u2069';
  }
}
