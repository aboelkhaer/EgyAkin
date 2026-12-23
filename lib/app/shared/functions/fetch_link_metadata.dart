import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:html/parser.dart' as html;
import 'package:http/http.dart' as http;
import 'package:metadata_fetch/metadata_fetch.dart';

/// Title, description and picture address of the page at [url], for a link
/// preview; null when it is not a web address.
///
/// Gives the same answer as `MetadataFetch.extract`, without its cost on a
/// phone: it does not download files that are not pages, stops as soon as the
/// page has named all three (or at [maxBytes]), gives up on a slow site after
/// [timeout], and reads the page off the drawing thread.
Future<Metadata?> fetchLinkMetadata(
  String url, {
  http.Client? client,
  Duration timeout = const Duration(seconds: 5),
  int maxBytes = 1024 * 1024,
}) async {
  final uri = Uri.tryParse(url);
  if (uri == null ||
      uri.host.isEmpty ||
      (uri.scheme != 'http' && uri.scheme != 'https')) {
    return null;
  }
  final fallback = Metadata()
    ..title = uri.host.split('.').first
    ..description = url;

  final connection = client ?? http.Client();
  try {
    final response = await connection
        .send(http.Request('GET', uri))
        .timeout(timeout);
    final type = response.headers['content-type']?.toLowerCase() ?? '';
    if (type.startsWith('image/')) {
      return Metadata()
        ..title = ''
        ..description = ''
        ..image = url;
    }
    final isPage =
        type.isEmpty || type.contains('html') || type.contains('xml');
    if (response.statusCode != 200 || !isPage) return fallback;

    final page = await _readPage(response.stream, timeout, maxBytes);
    final found = await compute(_parse, page);
    return found == null ? fallback : Metadata.fromJson(found);
  } finally {
    // Also stops a download that is still running.
    connection.close();
  }
}

/// The page, or as much of it as is needed or came in time.
Future<Uint8List> _readPage(
  Stream<List<int>> stream,
  Duration timeout,
  int maxBytes,
) async {
  final bytes = BytesBuilder(copy: false);
  final watch = Stopwatch()..start();
  var nextLook = 32 * 1024;
  var cut = false;
  await for (final chunk in stream.timeout(
    timeout,
    onTimeout: (sink) {
      cut = true;
      sink.close();
    },
  )) {
    bytes.add(chunk);
    if (bytes.length >= maxBytes || watch.elapsed >= timeout) {
      cut = true;
      break;
    }
    // Looking through the page on every small chunk would cost more than the
    // download it saves.
    if (bytes.length >= nextLook) {
      nextLook = bytes.length * 2;
      if (_namesEverything(bytes.toBytes())) {
        cut = true;
        break;
      }
    }
  }
  final page = bytes.takeBytes();
  // End at a whole tag: a cut inside an Arabic letter could not be read.
  return cut
      ? Uint8List.sublistView(page, 0, page.lastIndexOf(0x3E) + 1)
      : page;
}

bool _namesEverything(Uint8List page) {
  final text = latin1.decode(page);
  return text.contains('og:title') &&
      text.contains('og:description') &&
      text.contains('og:image') &&
      text.contains('og:url') &&
      text.contains('</head>');
}

Map<String, dynamic>? _parse(Uint8List page) {
  try {
    return MetadataParser.parse(html.parse(utf8.decode(page))).toJson();
  } catch (_) {
    return null;
  }
}
