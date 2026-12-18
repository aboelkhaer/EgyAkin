import 'dart:typed_data';

import 'chat_voice_web_encode_stub.dart'
    if (dart.library.js_interop) 'chat_voice_web_encode_web.dart' as impl;

/// Web: convert recorded WAV → MP3 for the chat upload API.
/// Other platforms return null (native already records m4a).
Future<Uint8List?> wavToMp3ForUpload(Uint8List wavBytes) =>
    impl.wavToMp3ForUpload(wavBytes);
