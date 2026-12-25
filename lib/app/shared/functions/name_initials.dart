import 'package:flutter/widgets.dart';

final _title = RegExp(r'^(dr|د|prof|أ\.د)\.?$', caseSensitive: false);
final _arabic = RegExp(r'[\u0600-\u06FF]');

/// The letters of a person without a photo, the same on every screen: the
/// first letter of the first and of the last name. "Dr." and "د." don't count.
String nameInitials(String? name, {String fallback = '?'}) {
  final words = (name ?? '')
      .trim()
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty && !_title.hasMatch(word))
      .toList();
  if (words.isEmpty) return fallback;
  final first = words.first.characters.first.toUpperCase();
  if (words.length == 1) return first;
  final last = words.last.characters.first.toUpperCase();
  // Two Arabic letters would join into one shape.
  final joins = _arabic.hasMatch(first) && _arabic.hasMatch(last);
  return joins ? '$first\u200C$last' : '$first$last';
}
