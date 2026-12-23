import 'dart:convert';

import 'package:egy_akin/app/utilities/browser_jpeg.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// The picture of a file question as the server takes it: a lighter JPEG of
/// the same size, in base64. A picture that cannot be read here is sent as it
/// is.
///
/// Reading and writing a camera photo takes seconds, so phones do it off the
/// drawing thread and browsers do it with their own encoder.
Future<String> sectionPhotoBase64(Uint8List bytes) async {
  if (kIsWeb) {
    return base64Encode(await browserJpeg(bytes, quality: 40) ?? bytes);
  }
  return compute(_encode, bytes);
}

String _encode(Uint8List bytes) {
  img.Image? image;
  try {
    image = img.decodeImage(bytes);
  } catch (_) {
    // Not a picture after all, or a damaged one.
  }
  return base64Encode(
    image == null ? bytes : img.encodeJpg(image, quality: 40),
  );
}
