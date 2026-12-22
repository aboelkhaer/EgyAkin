import 'dart:typed_data';

import 'browser_jpeg_stub.dart'
    if (dart.library.js_interop) 'browser_jpeg_web.dart' as impl;

/// Web: the picture in [bytes] as a JPEG, encoded by the browser itself.
///
/// The `image` package cannot read JPEG or PNG in the WebAssembly build (its
/// decoders are only wired for dart:io and dart:html), so that build uses this.
/// Null when the browser cannot read the picture, and on other platforms.
Future<Uint8List?> browserJpeg(Uint8List bytes, {required int quality}) =>
    impl.browserJpeg(bytes, quality: quality);
