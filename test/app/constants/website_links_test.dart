import 'package:egy_akin/app/constants/website_links.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('phone links ask the site to hide store buttons', () {
    expect(
      WebsiteLinks.url(WebsiteLinks.articles, languageCode: 'en', onWeb: false),
      'https://egyakin.com/blog?utm_source=egyakin_app',
    );
  });

  test('web app links leave the site as it is', () {
    expect(
      WebsiteLinks.url(WebsiteLinks.guides, languageCode: 'en', onWeb: true),
      'https://egyakin.com/guides?utm_source=egyakin_web_app',
    );
  });

  test('Arabic links open the Arabic pages', () {
    expect(
      WebsiteLinks.url(WebsiteLinks.learn, languageCode: 'ar', onWeb: false),
      'https://egyakin.com/ar/learn?utm_source=egyakin_app',
    );
    expect(
      WebsiteLinks.url(WebsiteLinks.home, languageCode: 'ar', onWeb: true),
      'https://egyakin.com/ar?utm_source=egyakin_web_app',
    );
  });
}
