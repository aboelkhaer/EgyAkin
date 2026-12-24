/// What a tool page's navigation does in the app's web view.
enum WebToolNavigation {
  /// Stays inside the view.
  stay,

  /// An `egyakin://` link: the app opens the screen it names.
  appLink,

  /// Leaves the app for the browser, mail or phone.
  external,

  /// Goes nowhere.
  block,
}

/// Only the tool's own `/tools` pages ([tool] is the page the app opened)
/// stay in the view, with what the page loads inside itself. On iOS a
/// Google Play link never opens, in the app or outside it.
WebToolNavigation webToolNavigation(
  Uri? target, {
  required Uri tool,
  required bool isMainFrame,
  required bool isIOS,
}) {
  if (target == null) return WebToolNavigation.block;
  if (target.scheme == 'egyakin') return WebToolNavigation.appLink;
  if (isIOS && _isGooglePlay(target)) return WebToolNavigation.block;
  if (!isMainFrame) return WebToolNavigation.stay;
  switch (target.scheme) {
    case 'http' || 'https':
      final path = target.path;
      final inTools =
          target.host == tool.host &&
          (path == '/tools' || path.startsWith('/tools/'));
      return inTools ? WebToolNavigation.stay : WebToolNavigation.external;
    case 'about' || 'blob' || 'data':
      return WebToolNavigation.stay;
    case 'mailto' || 'tel' || 'market':
      return WebToolNavigation.external;
    default:
      return WebToolNavigation.block;
  }
}

bool _isGooglePlay(Uri uri) =>
    uri.scheme == 'market' ||
    uri.scheme == 'intent' ||
    uri.host == 'play.google.com' ||
    uri.host == 'play.app.goo.gl';

/// The pages a tool showed in the web app's iframe, to know whether there
/// is one to go back to. The browser's own Back button moves in them too.
class WebToolTrail {
  final List<String> _pages = [];

  String? get current => _pages.lastOrNull;

  bool get canGoBack => _pages.length > 1;

  /// [url] has loaded: the page before the current one means a step back.
  void loaded(String url) {
    if (_pages.isNotEmpty && _pages.last == url) return;
    if (canGoBack && _pages[_pages.length - 2] == url) {
      _pages.removeLast();
    } else {
      _pages.add(url);
    }
  }
}

/// Whether going from [from] to [to] opens another page. A search or a
/// filter of the same page is not one, nor is a file (`compare.csv`).
bool isOtherToolPage(String? from, String to) {
  final before = from == null ? null : Uri.tryParse(from);
  final after = Uri.tryParse(to);
  return before != null &&
      after != null &&
      after.scheme.startsWith('http') &&
      !(after.pathSegments.lastOrNull ?? '').contains('.') &&
      before.path != after.path;
}
