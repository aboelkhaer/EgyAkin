/// OAuth settings required for Google / Apple Sign-In on Flutter web.
///
/// Pass via `--dart-define`, or set [defaultValue]s once you create the
/// credentials in Google Cloud / Apple Developer.
///
/// Google: create an OAuth client of type **Web application**, then add
/// Authorized JavaScript origins (`http://localhost`, your prod origin).
///
/// Apple: create a **Services ID**, enable Sign in with Apple, and register
/// the same domains + return URL as [appleRedirectUri].
abstract final class OAuthWebConfig {
  static const googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
    defaultValue:
        '520481338319-vh5rml1r61avhlq5hg8mcdru4g2bihnl.apps.googleusercontent.com',
  );

  static const appleServiceId = String.fromEnvironment(
    'APPLE_SERVICE_ID',
    defaultValue: 'com.incodeco.EgyAkin.web',
  );

  /// Must match a Return URL registered on the Apple Services ID.
  static const appleRedirectUri = String.fromEnvironment(
    'APPLE_REDIRECT_URI',
    defaultValue: 'https://test.egyakin.com/callbacks/sign_in_with_apple',
  );

  static bool get hasGoogleWebClient => googleWebClientId.trim().isNotEmpty;

  static bool get hasAppleWebConfig => appleServiceId.trim().isNotEmpty;
}
