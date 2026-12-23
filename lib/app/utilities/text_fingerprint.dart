import 'dart:convert';

/// A short mark that tells one text from another without keeping the text on
/// the phone: a push, or an answer. Two FNV-1a runs of 32 bits; the same in every build, which
/// `hashCode` does not promise.
String textFingerprint(String text) {
  var a = 0x811c9dc5;
  var b = 0x050c5d1f;
  for (final byte in utf8.encode(text)) {
    a = ((a ^ byte) * 0x01000193) & 0xffffffff;
    b = ((b ^ (byte + 1)) * 0x01000193) & 0xffffffff;
  }
  String hex(int n) => n.toRadixString(16).padLeft(8, '0');
  return 'f1:${hex(a)}${hex(b)}';
}
