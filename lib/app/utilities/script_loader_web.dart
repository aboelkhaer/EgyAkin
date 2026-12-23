import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

final _running = <String, Future<void>>{};

/// Adds the script [src] to the page unless [global], the name it defines, is
/// already there. Calls that overlap share one download; a failed one is
/// tried again by the next call.
Future<void> loadScript(String src, {required String global}) {
  if (globalContext.has(global)) return Future.value();
  return _running[src] ??= _load(src).whenComplete(() {
    _running.remove(src);
  });
}

Future<void> _load(String src) async {
  final done = Completer<void>();
  final script = web.HTMLScriptElement()
    ..src = src
    ..async = true;
  script
    ..onload = ((web.Event _) => done.complete()).toJS
    ..onerror = ((JSAny? _) {
      script.remove();
      done.completeError(StateError('Could not load $src'));
    }).toJS;
  web.document.head!.append(script);
  await done.future;
}
