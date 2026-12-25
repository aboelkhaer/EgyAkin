import 'dart:async';

import 'package:egy_akin/app/services/website_session/website_session.dart';
import 'package:flutter/widgets.dart';

/// Web only: when the browser tab comes back to the front, asks the website
/// whether the member signed out there meanwhile, and signs out here too.
/// The start of the app asks the same question (see [decideWebSessionSync]).
class WebsiteSignOutWatch {
  WebsiteSignOutWatch({
    required this.token,
    required this.signOut,
    this.status = fetchWebsiteStatus,
    this.resume = resumeWebsiteSession,
  });

  /// The app's own sign-in; null or empty when nobody is signed in.
  final Future<String?> Function() token;
  final Future<void> Function() signOut;
  final Future<WebsiteStatus?> Function() status;
  final Future<WebsiteResume> Function(String token) resume;

  AppLifecycleListener? _lifecycle;
  bool _checking = false;

  void start() {
    _lifecycle = AppLifecycleListener(onShow: () => unawaited(check()));
  }

  void dispose() => _lifecycle?.dispose();

  Future<void> check() async {
    if (_checking) return;
    _checking = true;
    try {
      final before = await token() ?? '';
      if (before.isEmpty) return;
      final site = await status();
      if (site == null || site.signedIn) return;
      // An expired website session comes back with the app's token; only one
      // that was ended there is refused.
      if (await resume(before) != WebsiteResume.refused) return;
      // Signed out, or in again, while the website was answering.
      if (await token() != before) return;
      await signOut();
    } catch (e) {
      debugPrint('website sign-out check failed: ${e.runtimeType}');
    } finally {
      _checking = false;
    }
  }
}
