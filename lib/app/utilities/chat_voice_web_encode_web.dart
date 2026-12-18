import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

@JS('EgyAkinVoiceEncode')
external JSObject? get _egyAkinVoiceEncode;

@JS('EgyAkinVoiceEncode.wavToMp3')
external JSPromise<JSUint8Array>? _wavToMp3(JSUint8Array wavBytes);

/// Ensures the helper script is present (index.html normally loads it).
Future<void> ensureVoiceEncodeScript() async {
  if (_egyAkinVoiceEncode != null) return;
  final completer = Completer<void>();
  final script = web.HTMLScriptElement()
    ..src = 'egyakin_voice_encode.js'
    ..async = true;
  script.onload = (web.Event _) {
    completer.complete();
  }.toJS;
  script.onerror = (web.Event _) {
    completer.completeError(StateError('egyakin_voice_encode.js failed'));
  }.toJS;
  web.document.head!.append(script);
  await completer.future;
}

/// Transcodes a PCM WAV blob to MP3. The chat API accepts wav in validation
/// but returns HTTP 500 when processing it; mp3/m4a succeed.
Future<Uint8List?> wavToMp3ForUpload(Uint8List wavBytes) async {
  try {
    await ensureVoiceEncodeScript();
    if (_egyAkinVoiceEncode == null) {
      debugPrint('EgyAkinVoiceEncode JS helper missing');
      return null;
    }
    final promise = _wavToMp3(wavBytes.toJS);
    if (promise == null) return null;
    final typed = await promise.toDart;
    return typed.toDart;
  } catch (e, st) {
    debugPrint('wavToMp3ForUpload failed: $e\n$st');
    return null;
  }
}
