import 'dart:async';
import 'dart:convert';

import 'package:egy_akin/app/shared/functions/fetch_link_metadata.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:html/parser.dart' as html;
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:metadata_fetch/metadata_fetch.dart';

const _head = '''
<html><head><title>Plain</title>
<meta property="og:title" content="القصور الكلوي">
<meta property="og:description" content="A guide">
<meta property="og:image" content="/pic.png">
<meta property="og:url" content="https://site.org/a">
</head><body>''';

/// A site that sends [chunks] and counts how many were taken.
({http.Client client, int Function() sent}) _site(
  Iterable<List<int>> chunks, {
  String type = 'text/html; charset=utf-8',
  Duration gap = Duration.zero,
}) {
  var sent = 0;
  final client = MockClient.streaming((_, _) async {
    Stream<List<int>> body() async* {
      for (final chunk in chunks) {
        sent++;
        yield chunk;
        await Future<void>.delayed(gap);
      }
    }

    return http.StreamedResponse(body(), 200, headers: {'content-type': type});
  });
  return (client: client, sent: () => sent);
}

void main() {
  test('gives what the package gives', () async {
    const page = '$_head<p>text</p></body></html>';
    final expected = MetadataParser.parse(
      html.parse(utf8.encode(page), encoding: 'utf-8'),
    );
    final site = _site([utf8.encode(page)]);
    final found = await fetchLinkMetadata(
      'https://site.org/a',
      client: site.client,
    );
    expect(found!.toJson(), expected.toJson());
    expect(found.title, 'القصور الكلوي');
  });

  test('stops once the page has said everything', () async {
    final filler = utf8.encode('<p>${'x' * 16000}</p>');
    final site = _site([
      utf8.encode(_head),
      for (var i = 0; i < 200; i++) filler,
    ]);
    final found = await fetchLinkMetadata(
      'https://site.org/a',
      client: site.client,
    );
    expect(found!.title, 'القصور الكلوي');
    expect(site.sent(), lessThan(8));
  });

  test('reads no more than the limit', () async {
    final site = _site([
      utf8.encode('<html><head><title>Long</title>'),
      for (var i = 0; i < 100; i++) utf8.encode('<p>${'ع' * 5000}</p>'),
    ]);
    final found = await fetchLinkMetadata(
      'https://site.org/a',
      client: site.client,
      maxBytes: 100 * 1000,
    );
    expect(found!.title, 'Long');
    expect(site.sent(), lessThan(15));
  });

  test('a slow page is used as far as it came', () async {
    final site = _site([
      utf8.encode(_head),
      for (var i = 0; i < 100; i++) utf8.encode('<p>x</p>'),
    ], gap: const Duration(milliseconds: 100));
    final watch = Stopwatch()..start();
    final found = await fetchLinkMetadata(
      'https://site.org/a',
      client: site.client,
      timeout: const Duration(milliseconds: 400),
    );
    expect(found!.title, 'القصور الكلوي');
    expect(watch.elapsed, lessThan(const Duration(seconds: 3)));
  });

  test('does not download a file that is not a page', () async {
    final site = _site([
      for (var i = 0; i < 100; i++) List.filled(1000, 1),
    ], type: 'application/pdf');
    final found = await fetchLinkMetadata(
      'https://site.org/a.pdf',
      client: site.client,
    );
    expect(found!.title, 'site');
    expect(found.description, 'https://site.org/a.pdf');
    expect(site.sent(), 0);
  });

  test('a picture is its own preview', () async {
    final site = _site([List.filled(1000, 1)], type: 'image/png');
    final found = await fetchLinkMetadata(
      'https://site.org/a.png',
      client: site.client,
    );
    expect(found!.image, 'https://site.org/a.png');
  });

  test('not a web address: nothing', () async {
    expect(await fetchLinkMetadata('hello'), isNull);
    expect(await fetchLinkMetadata('mailto:a@b.c'), isNull);
  });
}
