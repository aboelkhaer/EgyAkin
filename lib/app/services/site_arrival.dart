import 'package:flutter/foundation.dart';

/// Web only: what the EGYAKIN website says when it opens the app
/// (`/app/?lang=ar&from=site`), read once before the first page.
abstract final class SiteArrival {
  /// The visitor pressed a link on the website, so the welcome slides are
  /// skipped: the site has already told them what EGYAKIN is.
  static bool fromSite = false;

  /// The language of the page they came from; null when it was not said.
  static String? language;

  static void read(Uri address, {bool web = kIsWeb}) {
    final query = web ? address.queryParameters : const <String, String>{};
    fromSite = query['from'] == 'site';
    final lang = query['lang'];
    language = fromSite && const ['ar', 'en'].contains(lang) ? lang : null;
  }
}
