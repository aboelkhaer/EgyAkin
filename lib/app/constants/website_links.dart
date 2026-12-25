import 'package:flutter/foundation.dart';

/// Pages on the EGYAKIN website (egyakin.com) that the app links to.
///
/// Links from the phone apps carry `utm_source=egyakin_app`: the site then
/// hides its store buttons and app promotion, so the iOS app never shows a
/// Google Play link (App Store guideline 2.3.10). Links from the web app
/// carry `utm_source=egyakin_web_app` and leave the site as it is.
class WebsiteLinks {
  WebsiteLinks._();

  static const String host = 'https://egyakin.com';

  static const String home = '/';
  static const String articles = '/blog';
  static const String guides = '/guides';
  static const String learn = '/learn';
  static const String events = '/events';
  static const String policy = '/policy';

  /// The full address of [path] in the site language that matches
  /// [languageCode] (Arabic pages live under /ar).
  static String url(String path, {String? languageCode, bool? onWeb}) {
    final arabic = languageCode == 'ar';
    final localized = switch ((arabic, path)) {
      (true, home) => '/ar',
      (true, _) => '/ar$path',
      (false, _) => path,
    };
    return Uri.parse('$host$localized')
        .replace(
          queryParameters: {
            'utm_source': (onWeb ?? kIsWeb) ? 'egyakin_web_app' : 'egyakin_app',
          },
        )
        .toString();
  }
}
