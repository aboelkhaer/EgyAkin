import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

Future<Uint8List?> browserJpeg(Uint8List bytes, {required int quality}) async {
  web.ImageBitmap? bitmap;
  try {
    final source = web.Blob([bytes.toJS].toJS);
    bitmap = await web.window.createImageBitmap(source).toDart;
    final canvas = web.HTMLCanvasElement()
      ..width = bitmap.width
      ..height = bitmap.height;
    final context = canvas.getContext('2d')! as web.CanvasRenderingContext2D;
    // JPEG has no transparency: without this, clear areas turn black.
    context
      ..fillStyle = 'white'.toJS
      ..fillRect(0, 0, bitmap.width, bitmap.height)
      ..drawImage(bitmap, 0, 0);

    final encoded = Completer<web.Blob?>();
    canvas.toBlob(
      ((web.Blob? blob) => encoded.complete(blob)).toJS,
      'image/jpeg',
      (quality / 100).toJS,
    );
    final blob = await encoded.future;
    if (blob == null) return null;
    return (await blob.arrayBuffer().toDart).toDart.asUint8List();
  } catch (e) {
    debugPrint('browserJpeg failed: $e');
    return null;
  } finally {
    bitmap?.close();
  }
}
