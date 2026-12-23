import 'package:egy_akin/exports.dart';
import 'package:url_launcher/url_launcher.dart';

/// Tells the doctor that the phone refuses the microphone or the photos.
/// An iPhone asks only once, so there the message opens the app's settings;
/// on Android and in a browser the text says where to allow it.
void showPermissionRefused(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (!AppPlatform.isIOS || messenger == null) {
    customSnackBar(context: context, message: message);
    return;
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(context.tr(message)),
        duration: const Duration(seconds: 8),
        persist: false,
        action: SnackBarAction(
          label: context.tr('Open settings'),
          onPressed: () => launchUrl(Uri.parse('app-settings:')),
        ),
      ),
    );
}
