import 'package:egy_akin/app/routes/app_routes.dart';
import 'package:egy_akin/app/routes/route_layout.dart';
import 'package:egy_akin/app/routes/web_address.dart';
import 'package:flutter/widgets.dart';

/// Null when the page has nothing unsaved; else asks and answers whether
/// the doctor leaves.
typedef LeaveGuard = Future<bool>? Function();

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

  final List<LeaveGuard> _leaveGuards = [];

  /// Pages with unsaved work register here while they are mounted: the
  /// sidebar removes pages without asking them (`popUntil`).
  void addLeaveGuard(LeaveGuard guard) => _leaveGuards.add(guard);

  void removeLeaveGuard(LeaveGuard guard) {
    // The page may go (sign-out) while its question is open.
    if (_leaveGuards.remove(guard)) _asking = false;
  }

  bool _asking = false;

  /// Runs [leave] now when no page has unsaved work; else the topmost such
  /// page asks the doctor first. The sidebar stays usable beside the
  /// question, so more clicks meanwhile do nothing.
  void leavePages(VoidCallback leave) {
    if (_asking) return;
    for (final guard in _leaveGuards.reversed.toList()) {
      final answer = guard();
      if (answer == null) continue;
      _asking = true;
      answer.then((yes) {
        _asking = false;
        if (yes) leave();
      }, onError: (Object _) => _asking = false);
      return;
    }
    leave();
  }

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

  /// The open pages from the top down, each by its route name or, without
  /// one, by the start of its address ("/patient").
  Iterable<String> get openPages sync* {
    for (final route in _stack.reversed) {
      if (route is! PageRoute) continue;
      final name = RouteLayout.nameOf(route);
      if (name != null) {
        yield name;
        continue;
      }
      final path = Uri.tryParse(WebAddress.of(route) ?? '')?.pathSegments;
      if (path != null && path.isNotEmpty) yield '/${path.first}';
    }
  }

  /// The pages that a menu item closed, the latest last: Back opens them
  /// again. Each is a list of addresses, the lowest page first.
  final List<List<String>> _closed = [];
  static const _keepClosed = 20;

  Iterable<Route<dynamic>> get _overHome => _stack.where(
    (r) => r is PageRoute && RouteLayout.nameOf(r) != AppRoutes.home,
  );

  /// Before a menu item closes the pages over home.
  void rememberOpenPages() {
    final pages = [
      for (final route in _overHome) ?WebAddress.of(route),
    ];
    if (pages.isEmpty) return;
    _closed.add(pages);
    if (_closed.length > _keepClosed) _closed.removeAt(0);
  }

  /// Home was chosen: Back starts from there again.
  void forgetClosedPages() => _closed.clear();

  /// Makes Back on the lowest page over home open what the menu closed,
  /// with [open] for each address, instead of home.
  void holdBack(void Function(List<String> addresses) open) {
    if (_closed.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final lowest = _overHome.firstOrNull;
      if (_closed.isEmpty || lowest is! ModalRoute || _held[lowest] != null) {
        return;
      }
      final entry = _held[lowest] = _BackToClosed(() {
        if (_closed.isEmpty) {
          lowest.navigator?.pop();
          return;
        }
        final pages = _closed.removeLast();
        // Opening them must not count as another choice in the menu.
        final before = [..._closed];
        lowest.navigator?.popUntil(
          (r) => RouteLayout.nameOf(r) == AppRoutes.home || r.isFirst,
        );
        open(pages);
        _closed
          ..clear()
          ..addAll(before);
        holdBack(open);
      });
      lowest.registerPopEntry(entry);
    });
  }

  final Expando<_BackToClosed> _held = Expando('backToClosed');

  void _changed() {
    // Navigator callbacks can run during a build; notify after it.
    WidgetsBinding.instance.addPostFrameCallback((_) => notifyListeners());
  }
}

class _BackToClosed extends PopEntry<Object?> {
  _BackToClosed(this.onBack);

  final VoidCallback onBack;

  @override
  final ValueNotifier<bool> canPopNotifier = ValueNotifier(false);

  @override
  void onPopInvokedWithResult(bool didPop, Object? result) {
    if (!didPop) onBack();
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
