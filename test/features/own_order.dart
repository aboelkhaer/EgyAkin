import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Finds [text] whether or not its dates carry the marks that keep their
/// order inside Arabic text.
Finder findDated(String text) => find.byWidgetPredicate(
  (w) =>
      w is Text &&
      w.data?.replaceAll(RegExp('[\u2066\u2069]'), '') == text,
  description: '"$text"',
);
