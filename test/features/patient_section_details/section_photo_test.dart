import 'dart:convert';
import 'dart:typed_data';

import 'package:egy_akin/features/patient_section_details/data/section_photo.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  test('a picture becomes a JPEG of the same size', () async {
    final source = img.Image(width: 60, height: 40);
    img.fill(source, color: img.ColorRgb8(200, 20, 20));

    final sent = base64Decode(await sectionPhotoBase64(img.encodePng(source)));

    expect(sent.sublist(0, 2), [0xFF, 0xD8]);
    final read = img.decodeJpg(sent)!;
    expect((read.width, read.height), (60, 40));
    // The same bytes as before the work moved off the drawing thread.
    expect(
      sent,
      img.encodeJpg(img.decodeImage(img.encodePng(source))!, quality: 40),
    );
  });

  test('a file that is not a picture is sent as it is', () async {
    final bytes = Uint8List.fromList(utf8.encode('%PDF-1.4 not a picture'));
    expect(base64Decode(await sectionPhotoBase64(bytes)), bytes);
  });
}
