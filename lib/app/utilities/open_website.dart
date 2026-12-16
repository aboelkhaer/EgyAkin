import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import 'browser_download.dart';

/// Opens a page of the EGYAKIN website without losing the app: a new tab on
/// web, the in-app browser (Safari View Controller / Custom Tabs) on phones.
Future<void> openWebsite(String url) async {
  if (kIsWeb) {
    openInNewTab(url);
    return;
  }
  final uri = Uri.parse(url);
  try {
    if (await launchUrl(uri, mode: LaunchMode.inAppBrowserView)) return;
  } catch (_) {
    // Fall through to the default browser.
  }
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

/// Web only: leaves the web app for the EGYAKIN website in the same tab.
Future<void> goToWebsite(String url) =>
    launchUrl(Uri.parse(url), webOnlyWindowName: '_self');
