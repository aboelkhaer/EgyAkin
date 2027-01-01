import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:cross_file/cross_file.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'browser_blob.dart';

/// Picked and recorded files travel through the app as `File(path)`. On web
/// that path is a browser blob URL (`blob:http://…`), which `dart:io` can't
/// read, so anything that touches a file's contents goes through here.
abstract final class LocalFiles {
  /// Original name, type and size of files picked on web (blob URLs have
  /// none of them).
  static final Map<String, ({String name, String? mimeType, int? size})>
      _webFiles = {};

  /// Durable copy of bytes for web blob URLs. MediaRecorder / XFile blobs can
  /// be revoked; pending voice resends must still be able to upload.
  static final Map<String, Uint8List> _webBytes = {};

  /// Wraps an image_picker / recorder result.
  static File fromXFile(XFile file, {int? size}) {
    if (kIsWeb) {
      remember(file.path, name: file.name, mimeType: file.mimeType, size: size);
    }
    return File(file.path);
  }

  /// Keeps what the browser said about a picked file behind [path].
  @visibleForTesting
  static void remember(
    String path, {
    required String name,
    String? mimeType,
    int? size,
  }) => _webFiles[path] = (
    // The photo picker puts its own word in front of a photo it made smaller.
    name: name.startsWith('scaled_') ? name.substring(7) : name,
    mimeType: mimeType,
    size: size,
  );

  /// Web only: keeps downloaded [bytes] in memory behind a blob URL.
  static File fromBytes(Uint8List bytes, {String? name, String? mimeType}) {
    final file = fromXFile(
      XFile.fromData(bytes, name: name, mimeType: mimeType),
      size: bytes.length,
    );
    if (kIsWeb) {
      _webBytes[file.path] = bytes;
    }
    return file;
  }

  /// Wraps a file_picker result (on web it has a blob URL but no path).
  static File? fromPlatformFile(PlatformFile file) {
    if (kIsWeb) return fromXFile(file.xFile, size: file.lengthSync());
    final path = file.path;
    return path == null ? null : File(path);
  }

  static Future<Uint8List> readBytes(File file) async {
    if (!kIsWeb) return file.readAsBytes();
    final cached = _webBytes[file.path];
    if (cached != null) return cached;
    final bytes = await XFile(file.path).readAsBytes();
    _webBytes[file.path] = bytes;
    return bytes;
  }

  /// Web only: drops the in-memory copy of [file]. Its blob URL still works.
  static void releaseBytes(File file) => _webBytes.remove(file.path);

  /// Web only: forgets [files] for good, once they were sent or given up. The
  /// bytes, the name and the blob URL go: they can't be read, shown or sent
  /// after this. On phones nothing happens (see `deleteTempCopies`, which
  /// calls this on web).
  static void free(Iterable<File?> files) {
    if (!kIsWeb) return;
    for (final file in files.nonNulls) {
      _webBytes.remove(file.path);
      _webFiles.remove(file.path);
      forgetBlob(file.path);
    }
  }

  /// Web only: forgets every file this tab still holds, on sign-out.
  static void freeAll() => free([
    for (final path in {..._webBytes.keys, ..._webFiles.keys}) File(path),
  ]);

  /// Web only: [free], once the browser has had the time to start saving
  /// [file] (a download reads the blob URL after the click).
  static void freeAfterDownload(File file) {
    if (!kIsWeb) return;
    releaseBytes(file);
    Timer(const Duration(minutes: 1), () => free([file]));
  }

  /// How many files this tab still holds.
  @visibleForTesting
  static int get heldCount => {..._webBytes.keys, ..._webFiles.keys}.length;

  static Future<int> length(File file) async {
    if (!kIsWeb) return file.length();
    final cached = _webBytes[file.path];
    if (cached != null) return cached.length;
    final known = _webFiles[file.path]?.size;
    if (known != null) return known;
    return XFile(file.path).length();
  }

  /// The size in bytes, when known without reading the file (on web: picked
  /// documents and downloads).
  static int? lengthSync(File file) =>
      kIsWeb ? (_webBytes[file.path]?.length ?? _webFiles[file.path]?.size) : file.lengthSync();

  /// The file's display name (the picked name on web).
  static String name(File file) =>
      _webFiles[file.path]?.name ?? file.path.split(RegExp(r'[/\\]')).last;

  /// The ending of the file's own name, in small letters ('pdf'); on web, when
  /// the name has none, the type the browser gave. Never read a type from
  /// [File.path]: on web that is an address without an ending.
  static String extension(File file) {
    final fileName = name(file).toLowerCase();
    final dot = fileName.lastIndexOf('.');
    if (dot >= 0 && dot < fileName.length - 1) return fileName.substring(dot + 1);
    return switch (_webFiles[file.path]?.mimeType) {
      'application/pdf' => 'pdf',
      'image/jpeg' => 'jpg',
      'image/png' => 'png',
      'image/webp' => 'webp',
      _ => '',
    };
  }

  static bool isPdf(File file) => extension(file) == 'pdf';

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
    final bytes = await readBytes(file);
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

  /// Voice uploads: always rebuild from bytes with an API-accepted audio type.
  /// Browser blobs are easy to revoke; path-only re-reads then fail before
  /// Dio even starts (no request in the log, bubble stuck on Resend).
  static Future<MultipartFile> toVoiceMultipart(File file) async {
    final bytes = await readBytes(file);
    if (bytes.isEmpty) {
      throw StateError('Voice file is empty');
    }
    final sniffed = _sniff(bytes);
    final picked = _webFiles[file.path];
    final preferred = (filename: picked?.name ?? name(file), mime: picked?.mimeType);
    final lowerName = preferred.filename.toLowerCase();

    late final String extension;
    late final String mime;
    // Prefer mp3/m4a — API returns HTTP 500 when processing wav.
    if (sniffed?.extension == 'mp3' ||
        lowerName.endsWith('.mp3') ||
        (preferred.mime?.contains('mpeg') ?? false)) {
      extension = 'mp3';
      mime = 'audio/mpeg';
    } else if (sniffed?.extension == 'm4a' ||
        sniffed?.mimeType == 'audio/mp4' ||
        lowerName.endsWith('.m4a') ||
        lowerName.endsWith('.aac')) {
      extension = 'm4a';
      mime = 'audio/mp4';
    } else if (sniffed?.extension == 'ogg' ||
        (preferred.mime?.contains('ogg') ?? false)) {
      extension = 'ogg';
      mime = 'audio/ogg';
    } else if (sniffed?.extension == 'wav' ||
        (preferred.mime?.contains('wav') ?? false) ||
        lowerName.endsWith('.wav')) {
      extension = 'wav';
      mime = 'audio/wav';
    } else if (sniffed?.extension == 'webm' ||
        (preferred.mime?.contains('webm') ?? false)) {
      extension = 'webm';
      mime = 'audio/webm';
    } else {
      extension = 'mp3';
      mime = 'audio/mpeg';
    }

    final base = preferred.filename.contains('.')
        ? preferred.filename.replaceAll(RegExp(r'\.[^.]+$'), '')
        : (preferred.filename.isEmpty ? 'voice' : preferred.filename);
    final uploadName = '$base.$extension';
    debugPrint(
      'LocalFiles.toVoiceMultipart: ${bytes.length} bytes → $uploadName ($mime)'
      '${sniffed == null ? '' : ', sniffed=${sniffed.extension}/${sniffed.mimeType}'}',
    );
    return MultipartFile.fromBytes(
      bytes,
      filename: uploadName,
      contentType: DioMediaType.parse(mime),
    );
  }

  static Future<List<MultipartFile>> toMultipartList(List<File> files) =>
      Future.wait(files.map((file) => toMultipart(file)));

  static Future<List<MultipartFile>> toVoiceMultipartList(List<File> files) =>
      Future.wait(files.map(toVoiceMultipart));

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
      // Audio in an MP4 container — never label as video/mp4 for chat voices.
      if (at(8, 'M4A '.codeUnits) ||
          at(8, 'mp4a'.codeUnits) ||
          at(8, 'isom'.codeUnits) ||
          at(8, 'mp41'.codeUnits) ||
          at(8, 'mp42'.codeUnits)) {
        return (extension: 'm4a', mimeType: 'audio/mp4');
      }
      return (extension: 'mp4', mimeType: 'video/mp4');
    }
    return null;
  }
}
