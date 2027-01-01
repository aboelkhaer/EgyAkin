import 'package:web/web.dart' as web;

void setPageLanguage(String languageCode) =>
    web.document.documentElement?.setAttribute('lang', languageCode);
