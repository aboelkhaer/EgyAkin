import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/responsive/layout_width_media_query.dart';
import 'package:egy_akin/app/shared/widgets/desktop/app_overlays.dart';
import 'package:egy_akin/exports.dart';

/// How a page opens on desktop instead of being pushed.
enum DesktopRouteOverlay { sidePanel, dialog }

/// Opens the page [name] would push. On desktop (≥ 900px) the same page
/// opens in a side panel or dialog [width] wide over the current one;
/// elsewhere it is pushed as before. The page's own `Navigator.pop(result)`
/// closes the overlay with that result.
Future<T?> pushNamedOrOverlay<T>(
  BuildContext context,
  String name, {
  Object? arguments,
  required DesktopRouteOverlay overlay,
  double width = 420,
}) {
  final navigator = navigatorKey.currentState;
  if (!context.isDesktopLayout) {
    return navigator?.pushNamed<T>(name, arguments: arguments) ??
        Future<T?>.value();
  }
  final route = RouteGenerator.getRoute(
    RouteSettings(name: name, arguments: arguments),
  );
  if (route is! ModalRoute) {
    return navigator?.pushNamed<T>(name, arguments: arguments) ??
        Future<T?>.value();
  }
  // The route is only used to build its page; it is never pushed, so the
  // route observer never sees it.
  unawaited(AppAnalytics.screen(name));
  Widget build(BuildContext overlayContext) => LayoutWidthMediaQuery(
    child: route.buildPage(
      overlayContext,
      kAlwaysCompleteAnimation,
      kAlwaysDismissedAnimation,
    ),
  );
  return switch (overlay) {
    DesktopRouteOverlay.sidePanel => showAppSidePanel<T>(
      context: context,
      width: width,
      builder: build,
    ),
    DesktopRouteOverlay.dialog => showAppDialog<T>(
      context: context,
      width: width,
      builder: build,
    ),
  };
}

/// Like [pushNamedOrOverlay], for a page built in place rather than by
/// [RouteGenerator]: a dialog [width] wide on desktop, otherwise a page
/// route named [name]. Pass [barrierDismissible] false when a click
/// outside would throw away work, such as a recording.
Future<T?> pushPageOrDialog<T>(
  BuildContext context, {
  required String name,
  required WidgetBuilder builder,
  double width = 480,
  bool barrierDismissible = true,
}) {
  if (context.isDesktopLayout) {
    unawaited(AppAnalytics.screen(name));
    return showAppDialog<T>(
      context: context,
      width: width,
      barrierDismissible: barrierDismissible,
      builder: (dialogContext) =>
          LayoutWidthMediaQuery(child: builder(dialogContext)),
    );
  }
  return Navigator.of(context).push<T>(
    MaterialPageRoute(settings: RouteSettings(name: name), builder: builder),
  );
}
