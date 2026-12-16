import 'website_session_stub.dart'
    if (dart.library.js_interop) 'website_session_web.dart'
    as impl;
import 'website_session_sync.dart';

export 'website_session_sync.dart';

/// How the website answered a request to bring its session back.
enum WebsiteResume {
  /// The website is signed in again with the app's account.
  resumed,

  /// The member signed out on the website, or the token is no longer valid:
  /// the app signs out too.
  refused,

  /// No answer (network, server error, not served from the site): nothing
  /// changes.
  failed,
}

/// Web only: when the person is already signed in on the EGYAKIN website
/// (egyakin.com/account), asks the site for an API token for the same
/// account, so /app does not ask them to sign in again.
///
/// Returns the sign-in body (same shape as Google/Apple sign-in:
/// `{data: {user, token, provider, permissions}}`), or null when nobody is
/// signed in on the site, the app is not served from the site's host, or on
/// mobile.
Future<Map<String, dynamic>?> fetchWebsiteSession() =>
    impl.fetchWebsiteSession();

/// Web only: who is signed in on the website; null when it cannot be asked
/// (and always on mobile).
Future<WebsiteStatus?> fetchWebsiteStatus() => impl.fetchWebsiteStatus();

/// Web only: brings back an expired website session with the app's token.
Future<WebsiteResume> resumeWebsiteSession(String token) =>
    impl.resumeWebsiteSession(token);

String? _linkedToken;

/// Web only: the member just signed in inside /app, so the website signs in
/// with the same account (replacing whoever was signed in there).
Future<void> linkWebsiteSession(String token) async {
  if (token.isEmpty || token == _linkedToken) return;
  _linkedToken = token;
  await impl.linkWebsiteSession(token);
}

/// The token came from the website itself, which has linked it already.
void markWebsiteSessionLinked(String token) => _linkedToken = token;

/// Web only: signs the person out of the EGYAKIN website too, so signing
/// out of /app does not get undone on the next load. [userId] is the account
/// the app was signed in as: a website signed in as somebody else since is
/// left alone.
Future<void> endWebsiteSession({int? userId}) {
  _linkedToken = null;
  return impl.endWebsiteSession(userId: userId);
}
