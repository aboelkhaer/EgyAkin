import 'script_loader_stub.dart'
    if (dart.library.js_interop) 'script_loader_web.dart'
    as impl;

/// Web: the chat library. Needed by a signed-in doctor only, so the page does
/// not wait for it. Nothing to load on phones.
Future<void> loadAblyScript() =>
    impl.loadScript('vendor/ably.min-2.30.0.js', global: 'Ably');

/// Web: Sign in with Apple. Apple changes this file, so it cannot be hosted
/// with the app; only the sign-in screens load it.
Future<void> loadAppleSignInScript() => impl.loadScript(
  'https://appleid.cdn-apple.com/appleauth/static/jsapi/appleid/1/en_US/appleid.auth.js',
  global: 'AppleID',
);
