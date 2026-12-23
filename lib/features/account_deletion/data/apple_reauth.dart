import 'package:egy_akin/app/constants/oauth_web_config.dart';
import 'package:egy_akin/app/utilities/script_loader.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import 'account_deletion_api.dart';

/// The doctor closed Apple's window: nothing should be deleted.
class AppleReauthCancelled implements Exception {
  const AppleReauthCancelled();
}

/// Asks Apple to sign in again, for the code that lets the server tell Apple
/// the account is gone. Null where Apple can't be asked (Android) or did not
/// answer: the account is then deleted without telling Apple.
Future<AppleCode?> askAppleAgain() async {
  final onApple =
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;
  if (!kIsWeb && !onApple) return null;
  try {
    if (kIsWeb) await loadAppleSignInScript();
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: const [],
      webAuthenticationOptions: kIsWeb
          ? WebAuthenticationOptions(
              clientId: OAuthWebConfig.appleServiceId,
              redirectUri: Uri.parse(OAuthWebConfig.appleRedirectUri),
            )
          : null,
    );
    return AppleCode(
      code: credential.authorizationCode,
      clientId: kIsWeb
          ? OAuthWebConfig.appleServiceId
          : (await PackageInfo.fromPlatform()).packageName,
    );
  } on SignInWithAppleAuthorizationException catch (e) {
    if (e.code == AuthorizationErrorCode.canceled) {
      throw const AppleReauthCancelled();
    }
    return null;
  } catch (_) {
    return null;
  }
}
