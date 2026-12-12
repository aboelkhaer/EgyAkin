import 'dart:io';

import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Picked and recorded files travel through the app as `File(path)`. On web
/// that path is a browser blob URL (`blob:http://…`), which `dart:io` can't
/// read, so anything that touches a file's contents goes through here.
abstract final class LocalFiles {
  /// Original name, type and size of files picked on web (blob URLs have
  /// none of them).
  static final Map<String, ({String name, String? mimeType, int? size})>
      _webFiles = {};

  /// Wraps an image_picker / recorder result.
  static File fromXFile(XFile file, {int? size}) {
    if (kIsWeb) {
      _webFiles[file.path] =
          (name: file.name, mimeType: file.mimeType, size: size);
    }
    return File(file.path);
  }

  /// Web only: keeps downloaded [bytes] in memory behind a blob URL.
  static File fromBytes(Uint8List bytes, {String? name, String? mimeType}) {
    return fromXFile(
      XFile.fromData(bytes, name: name, mimeType: mimeType),
      size: bytes.length,
    );
  }

  /// Wraps a file_picker result (on web it has a blob URL but no path).
  static File? fromPlatformFile(PlatformFile file) {
    if (kIsWeb) return fromXFile(file.xFile, size: file.lengthSync());
    final path = file.path;
    return path == null ? null : File(path);
  }

  static Future<Uint8List> readBytes(File file) =>
      kIsWeb ? XFile(file.path).readAsBytes() : file.readAsBytes();

  static Future<int> length(File file) =>
      kIsWeb ? XFile(file.path).length() : file.length();

  /// The size in bytes, when known without reading the file (on web: picked
  /// documents and downloads).
  static int? lengthSync(File file) =>
      kIsWeb ? _webFiles[file.path]?.size : file.lengthSync();

  /// The file's display name (the picked name on web).
  static String name(File file) =>
      _webFiles[file.path]?.name ?? file.path.split(RegExp(r'[/\\]')).last;

  static ImageProvider imageProvider(File file) =>
      kIsWeb ? NetworkImage(file.path) : FileImage(file);

  /// [Image.file] that also shows web blob URLs.
  static Widget image(
    File file, {
    BoxFit? fit,
    double? width,
    double? height,
    bool gaplessPlayback = false,
    FilterQuality filterQuality = FilterQuality.medium,
    int? cacheWidth,
    ImageErrorWidgetBuilder? errorBuilder,
  }) {
    if (kIsWeb) {
      return Image.network(
        file.path,
        fit: fit,
        width: width,
        height: height,
        gaplessPlayback: gaplessPlayback,
        filterQuality: filterQuality,
        cacheWidth: cacheWidth,
        errorBuilder: errorBuilder,
      );
    }
    return Image.file(
      file,
      fit: fit,
      width: width,
      height: height,
      gaplessPlayback: gaplessPlayback,
      filterQuality: filterQuality,
      cacheWidth: cacheWidth,
      errorBuilder: errorBuilder,
    );
  }

  /// Multipart part for uploading [file], named like the native client does.
  static Future<MultipartFile> toMultipart(File file, {String? filename}) async {
    if (!kIsWeb) {
      return MultipartFile.fromFile(file.path, filename: filename ?? name(file));
    }
    final bytes = await XFile(file.path).readAsBytes();
    final sniffed = _sniff(bytes);
    final picked = _webFiles[file.path];
    final mimeType = picked?.mimeType ?? sniffed?.mimeType;
    var uploadName = filename ?? picked?.name ?? '';
    if (!uploadName.contains('.')) {
      final base = uploadName.isEmpty ? 'upload' : uploadName;
      uploadName = sniffed == null ? base : '$base.${sniffed.extension}';
    }
    return MultipartFile.fromBytes(
      bytes,
      filename: uploadName,
      contentType: mimeType == null ? null : DioMediaType.parse(mimeType),
    );
  }

  static Future<List<MultipartFile>> toMultipartList(List<File> files) =>
      Future.wait(files.map((file) => toMultipart(file)));

  static ({String extension, String mimeType})? _sniff(Uint8List bytes) {
    bool at(int offset, List<int> signature) {
      if (bytes.length < offset + signature.length) return false;
      for (var i = 0; i < signature.length; i++) {
        if (bytes[offset + i] != signature[i]) return false;
      }
      return true;
    }

    const riff = [0x52, 0x49, 0x46, 0x46];
    const ftyp = [0x66, 0x74, 0x79, 0x70];
    if (at(0, [0xFF, 0xD8, 0xFF])) return (extension: 'jpg', mimeType: 'image/jpeg');
    if (at(0, [0x89, 0x50, 0x4E, 0x47])) return (extension: 'png', mimeType: 'image/png');
    if (at(0, [0x47, 0x49, 0x46, 0x38])) return (extension: 'gif', mimeType: 'image/gif');
    if (at(0, riff) && at(8, [0x57, 0x45, 0x42, 0x50])) return (extension: 'webp', mimeType: 'image/webp');
    if (at(0, riff) && at(8, [0x57, 0x41, 0x56, 0x45])) return (extension: 'wav', mimeType: 'audio/wav');
    if (at(0, [0x25, 0x50, 0x44, 0x46])) return (extension: 'pdf', mimeType: 'application/pdf');
    if (at(0, [0x1A, 0x45, 0xDF, 0xA3])) return (extension: 'webm', mimeType: 'audio/webm');
    if (at(0, [0x4F, 0x67, 0x67, 0x53])) return (extension: 'ogg', mimeType: 'audio/ogg');
    if (at(4, ftyp)) {
      if (at(8, 'heic'.codeUnits) || at(8, 'heix'.codeUnits) || at(8, 'mif1'.codeUnits)) {
        return (extension: 'heic', mimeType: 'image/heic');
      }
      if (at(8, 'M4A '.codeUnits)) return (extension: 'm4a', mimeType: 'audio/mp4');
      return (extension: 'mp4', mimeType: 'video/mp4');
    }
    return null;
  }
}
