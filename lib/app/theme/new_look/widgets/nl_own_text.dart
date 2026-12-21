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
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final page = Directionality.of(context);
    final own = directionOf(text) ?? page;
    return Text(
      text,
      style: style,
      maxLines: maxLines,
      overflow: overflow,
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

/// Dates on the v4 screens: one format in both languages, kept in its own
/// order inside Arabic text too.
extension NLDates on BuildContext {
  NLDateFormat nlDates([String pattern = 'd MMM yyyy']) => NLDateFormat._(
    intl.DateFormat(pattern, 'en_US'),
    Directionality.of(this) == TextDirection.rtl,
  );
}

class NLDateFormat {
  const NLDateFormat._(this._format, this._isolate);

  final intl.DateFormat _format;
  final bool _isolate;

  String format(DateTime date) {
    final text = _format.format(date);
    // Marks one left-to-right piece for the sentence around it.
    return _isolate ? '\u2066$text\u2069' : text;
  }
}
