import 'dart:async';

import 'package:egy_akin/app/routes/app_routes.dart';
import 'package:egy_akin/app/routes/route_layout.dart';
import 'package:egy_akin/app/routes/web_address.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Keeps the browser's address bar on the page that is showing.
///
/// The navigator only reports a route to the browser when the route carries
/// its own [RouteSettings] name, and most generated routes don't (see
/// [RouteLayout.tag]). Without this, the web app could show the welcome
/// screen while the address bar still says `/app/home`, and a copied link
/// would open the wrong page. Dialogs and sheets are skipped.
class WebUrlRouteObserver extends NavigatorObserver {
  WebUrlRouteObserver({this.enabled = kIsWeb});

  final bool enabled;

  void _report(Route<dynamic>? route) {
    if (!enabled || route is! PageRoute) return;
    // After the navigator: it reports a route's own name itself, right after
    // the observers, and "/patientSection" would replace "/patient/19".
    scheduleMicrotask(() {
      final address = WebAddress.of(route);
      if (address == null || !address.startsWith('/')) return;
      // Still starting: keep the address the browser asked for, so another
      // refresh now doesn't lose it.
      final starting = const {
        AppRoutes.splash,
        AppRoutes.home,
      }.contains(address);
      WebAddress.report(starting ? WebStartPage.address ?? address : address);
    });
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _report(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _report(newRoute);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _report(previousRoute);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route.isCurrent) _report(previousRoute);
  }
}
