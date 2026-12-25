import 'dart:convert';

import 'package:egy_akin/app/utilities/text_fingerprint.dart';

import 'form_models.dart';

/// The same mark for two answers that say the same, whatever form the server
/// gives them back in (5 or "5"). Empty for no answer.
String answerMark(FormAnswer? a) {
  Object? plain(Object? v) => switch (v) {
    null => null,
    final Map m => {
      // A reading; the rest of it is the server's own.
      for (final k in const ['timestamp', 'value'])
        if (m[k] != null) k: '${m[k]}',
    },
    final List l => [for (final x in l) plain(x)],
    _ => '$v',
  };
  if (a == null || (!a.hasValue && !a.isPickedState)) return '';
  return textFingerprint(
    jsonEncode([
      a.isPickedState ? null : plain(a.value),
      a.isPickedState ? null : a.other,
      a.state,
      a.isCarriedUnconfirmed,
    ]),
  );
}
