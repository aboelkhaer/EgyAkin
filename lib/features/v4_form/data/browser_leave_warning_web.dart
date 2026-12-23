import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Returns what stops the warning.
void Function() warnOnLeave(bool Function() ask) {
  final listener = ((web.BeforeUnloadEvent event) {
    if (!ask()) return;
    event.preventDefault();
    // Older Chrome and Safari ask only when this is set.
    event.returnValue = 'unsaved';
  }).toJS;
  web.window.addEventListener('beforeunload', listener);
  return () => web.window.removeEventListener('beforeunload', listener);
}
