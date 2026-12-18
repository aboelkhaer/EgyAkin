import 'package:egy_akin/app/routes/app_routes.dart';
import 'package:egy_akin/app/routes/route_layout.dart';
import 'package:flutter/widgets.dart';

/// State the desktop shell needs from outside it: which pages are on the
/// navigator stack, and how to switch home tabs.
///
/// Add [observer] to `MaterialApp.navigatorObservers`.
class DesktopShellController extends ChangeNotifier {
  DesktopShellController._();

  static final DesktopShellController instance = DesktopShellController._();

  late final NavigatorObserver observer = _ShellRouteObserver(this);

  final List<Route<dynamic>> _stack = [];

  /// Set by the home screen while it is mounted, so the sidebar runs the
  /// same tab-switch side effects as the phone bottom bar.
  ValueChanged<int>? homeTabHandler;

  /// Set by the desktop search page while it is mounted, so Ctrl/Cmd+K
  /// focuses its field instead of opening a second search page.
  VoidCallback? searchFocusHandler;

  /// Auth / pre-login routes — sidebar must never show over these, even if
  /// a stale `/home` is still under them after a bad sign-out replace.
  static const Set<String> authRouteNames = {
    AppRoutes.splash,
    AppRoutes.onboarding,
    AppRoutes.welcome,
    AppRoutes.signIn,
    AppRoutes.register,
    AppRoutes.resetPassword,
  };

  /// True once the signed-in home is on the stack. Sign-in, register,
  /// onboarding and splash never have it under them.
  bool get hasHome =>
      _stack.any((route) => RouteLayout.nameOf(route) == AppRoutes.home);

  /// Whether the desktop shell should draw the sidebar.
  bool get showSidebar =>
      hasHome && !authRouteNames.contains(topPageName);

  /// Name of the topmost full page (dialogs and sheets are skipped).
  String? get topPageName {
    for (final route in _stack.reversed) {
      if (route is PageRoute) return RouteLayout.nameOf(route);
    }
    return null;
  }

  /// False while a dialog, sheet or side panel is open over the pages.
  bool get topIsPage => _stack.isNotEmpty && _stack.last is PageRoute;

  bool get homeIsTopPage => topPageName == AppRoutes.home;

  void _changed() {
    // Navigator callbacks can run during a build; notify after it.
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }
}

class _ShellRouteObserver extends NavigatorObserver {
  _ShellRouteObserver(this.controller);

  final DesktopShellController controller;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    controller._stack.add(route);
    controller._changed();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    controller._stack.remove(route);
    controller._changed();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    controller._stack.remove(route);
    controller._changed();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final index = oldRoute == null ? -1 : controller._stack.indexOf(oldRoute);
    if (newRoute != null) {
      if (index >= 0) {
        controller._stack[index] = newRoute;
      } else {
        controller._stack.add(newRoute);
      }
    } else if (index >= 0) {
      controller._stack.removeAt(index);
    }
    controller._changed();
  }
}
