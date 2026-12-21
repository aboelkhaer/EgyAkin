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
