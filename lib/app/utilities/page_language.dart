import 'page_language_stub.dart'
    if (dart.library.js_interop) 'page_language_web.dart' as impl;

/// Web only: tells the browser which language the page is in, so that a screen
/// reader picks the right voice and the browser does not offer to translate
/// the page. The direction stays the app's own business.
void setPageLanguage(String languageCode) => impl.setPageLanguage(languageCode);
