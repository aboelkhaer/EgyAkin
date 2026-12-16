import 'website_session_stub.dart'
    if (dart.library.js_interop) 'website_session_web.dart' as impl;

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

/// Web only: signs the person out of the EGYAKIN website too, so signing
/// out of /app does not get undone by [fetchWebsiteSession] on the next load.
Future<void> endWebsiteSession() => impl.endWebsiteSession();
