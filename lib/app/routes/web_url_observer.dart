import 'package:egy_akin/app/routes/route_layout.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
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
    final name = RouteLayout.nameOf(route);
    if (name == null || !name.startsWith('/')) return;
    SystemNavigator.routeInformationUpdated(uri: Uri.parse(name));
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
