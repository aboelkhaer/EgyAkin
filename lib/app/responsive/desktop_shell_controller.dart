import 'dart:convert';

import 'package:egy_akin/app/routes/app_routes.dart';
import 'package:egy_akin/app/routes/route_layout.dart';
import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/app/services/browser_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Null when the page has nothing unsaved; else asks and answers whether
/// the doctor leaves.
typedef LeaveGuard = Future<bool>? Function();

/// One page on the way to the page the doctor is on: an open page, or the
/// address of one that Back opens again.
class PageStep {
  const PageStep.page(Route<dynamic> this.route) : closedAddress = null;
  const PageStep.closed(String this.closedAddress) : route = null;

  final Route<dynamic>? route;
  final String? closedAddress;

  String? get address => closedAddress ?? WebAddress.of(route);
}

/// State the desktop shell needs from outside it: which pages are on the
/// navigator stack, and how to switch home tabs.
///
/// Add [observer] to `MaterialApp.navigatorObservers`.
class DesktopShellController extends ChangeNotifier {
  DesktopShellController._();

  static final DesktopShellController instance = DesktopShellController._();

  late final NavigatorObserver observer = _ShellRouteObserver(this);

  final List<Route<dynamic>> _stack = [];

  /// Tests share the one controller, each with pages of its own.
  @visibleForTesting
  void reset() {
    _stack.clear();
    _closed.clear();
    _whenOpened = null;
  }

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
  bool get showSidebar => hasHome && !authRouteNames.contains(topPageName);

  /// Name of the topmost full page (dialogs and sheets are skipped).
  String? get topPageName {
    for (final route in _stack.reversed) {
      if (route is PageRoute) return RouteLayout.nameOf(route);
    }
    return null;
  }

  /// The page, dialog, sheet or menu on top.
  Route<dynamic>? get topRoute => _stack.lastOrNull;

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
    final pages = [for (final route in _overHome) ?WebAddress.of(route)];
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
      void reopen() {
        final pages = _closed.removeLast();
        // Opening them must not count as another choice in the menu.
        final before = [..._closed];
        lowest.navigator?.popUntil(
          (r) => RouteLayout.nameOf(r) == AppRoutes.home || r.isFirst,
        );
        isMenuAddress(pages.first)
            ? openFromMenu(() => open(pages))
            : open(pages);
        _closed
          ..clear()
          ..addAll(before);
        holdBack(open);
      }

      // How many choices of the menu there were when the page itself stopped
      // Back, with a question or a step of its own.
      int? stoppedAt;
      late final _BackToClosed entry;
      entry = _held[lowest] = _BackToClosed((didPop) {
        if (didPop) {
          final answered = stoppedAt == _closed.length && _closed.isNotEmpty;
          if (!answered) return;
          // The doctor chose to leave, and the page closed itself.
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_overHome.isEmpty && stoppedAt == _closed.length) reopen();
          });
          return;
        }
        if (entry.stopsWithout(lowest)) {
          stoppedAt = _closed.length;
          return;
        }
        _closed.isEmpty ? lowest.navigator?.pop() : reopen();
      });
      lowest.registerPopEntry(entry);
      // The page now has a step before it to show.
      _keep();
      notifyListeners();
    });
  }

  bool _fromMenu = false;
  final Expando<bool> _menuPages = Expando('openedFromMenu');

  /// The page that [open] opens was chosen in the menu, so it is a start and
  /// not a step after home.
  void openFromMenu(VoidCallback open) {
    _fromMenu = true;
    try {
      open();
    } finally {
      _fromMenu = false;
    }
  }

  /// The pages the menu opens.
  static const Set<String> _menuAddresses = {
    AppRoutes.home,
    AppRoutes.patients,
    AppRoutes.community,
    AppRoutes.inbox,
    AppRoutes.notification,
    AppRoutes.profile,
    AppRoutes.consultation,
    AppRoutes.gfrCalculator,
    WebAddress.calculators,
  };

  static bool isMenuAddress(String address) =>
      _menuAddresses.contains(Uri.tryParse(address)?.path);

  /// The way the doctor came to [route], which is the last step; empty when
  /// there is no step before it: a page chosen in the menu while on home. The step before the last one is where Back
  /// goes: the button of the page, the browser's Back, Escape and the phone's
  /// own gesture all pop the same route.
  List<PageStep> stepsTo(Route<dynamic> route) {
    if (route is! PageRoute || !hasHome) return const [];
    final pages = _stack.whereType<PageRoute<dynamic>>().toList();
    final home = pages.indexWhere(
      (r) => RouteLayout.nameOf(r) == AppRoutes.home,
    );
    if (home < 0) return const [];
    final at = pages.indexOf(route);
    if (at < 0) {
      // Opened inside a tab of home, which has a navigator of its own.
      return route.isFirst || route.navigator == null
          ? const []
          : [PageStep.page(pages[home]), PageStep.page(route)];
    }
    if (at <= home) return const [];
    final first = pages[home + 1];
    final closed = _held[first] == null ? null : _closed.lastOrNull?.lastOrNull;
    final PageStep? before = closed != null
        ? PageStep.closed(closed)
        : (_menuPages[first] == true ? null : PageStep.page(pages[home]));
    final steps = [
      ?before,
      for (final page in pages.sublist(home + 1, at + 1)) PageStep.page(page),
    ];
    return steps.length < 2 ? const [] : steps;
  }

  /// Home, when [route] is open inside one of its tabs; else null.
  Route<dynamic>? homeAround(Route<dynamic> route) =>
      route.isFirst || route.navigator == null || _stack.contains(route)
          ? null
          : _stack
              .where((r) => RouteLayout.nameOf(r) == AppRoutes.home)
              .lastOrNull;

  /// Goes back to [step], one of the [stepsTo] the page on top. The page right
  /// before goes the way of every Back, so a page with unsaved work asks.
  void backTo(PageStep step, {required NavigatorState navigator}) {
    final top = _stack.whereType<PageRoute<dynamic>>().lastOrNull;
    final steps = top == null ? const <PageStep>[] : stepsTo(top);
    final direct = steps.length < 2 || _same(steps[steps.length - 2], step);
    if (direct) {
      navigator.maybePop();
      return;
    }
    leavePages(() {
      final target = step.route;
      if (target != null) {
        if (RouteLayout.nameOf(target) == AppRoutes.home) forgetClosedPages();
        navigator.popUntil((r) => r == target || r.isFirst);
        return;
      }
      final first = _overHome.firstOrNull;
      navigator.popUntil((r) => r == first || r.isFirst);
      navigator.maybePop();
    });
  }

  static bool _same(PageStep a, PageStep b) =>
      a.route == b.route && a.closedAddress == b.closedAddress;

  /// Web: the open pages of this browser tab, so that Back still knows where
  /// the doctor came from after a refresh.
  static const _kept = 'pageSteps';
  late List<String> _keptAtStart = _readKept();

  static List<String> _readKept() {
    if (!kIsWeb) return const [];
    try {
      return (jsonDecode(readTab(_kept)[_kept] ?? '[]') as List).cast<String>();
    } catch (_) {
      return const [];
    }
  }

  void _keep() {
    if (!kIsWeb) return;
    // Read before the first page of this load is written over it.
    _keptAtStart;
    try {
      if (!hasHome) {
        // Signed out: the next doctor on this computer starts afresh.
        if (authRouteNames.contains(topPageName) &&
            topPageName != AppRoutes.splash) {
          _keptAtStart = const [];
          removeTab(_kept);
        }
        return;
      }
      final first = _overHome.firstOrNull;
      final before = first == null || _held[first] == null
          ? const <String>[]
          : _closed.lastOrNull ?? const <String>[];
      final pages = [
        ...before,
        for (final route in _overHome) ?WebAddress.of(route),
      ];
      writeTab(_kept, jsonEncode(pages));
    } catch (_) {
      // Storage is blocked or full: Back goes to the page's usual parent.
    }
  }

  /// The pages before [address] when the browser was refreshed on it, the
  /// lowest first; empty when it was opened another way.
  List<String> takeStepsBefore(String address, {List<String>? kept}) {
    final pages = kept ?? _keptAtStart;
    _keptAtStart = const [];
    String plain(String page) => page.split('?').first;
    if (pages.length < 2 || plain(pages.last) != plain(address)) {
      return const [];
    }
    return pages.sublist(0, pages.length - 1);
  }

  /// [address] was opened over home by itself, not from a page of the app:
  /// Back opens [before], with [open], instead of home.
  void comeFrom(
    List<String> before,
    void Function(List<String> addresses) open, {
    required String address,
  }) {
    if (before.isEmpty) return;
    void hold() {
      _closed.add(before);
      holdBack(open);
    }

    if (_overHome.isNotEmpty) {
      hold();
      return;
    }
    // Some pages first read what they show.
    _whenOpened = (opened) {
      if (_kindOf(WebAddress.of(opened)) == _kindOf(address)) hold();
    };
  }

  static String? _kindOf(String? address) =>
      Uri.tryParse(address ?? '')?.pathSegments.firstOrNull;

  void Function(Route<dynamic> opened)? _whenOpened;

  final Expando<_BackToClosed> _held = Expando('backToClosed');

  void _changed() {
    if (kIsWeb) _keptAtStart;
    // Navigator callbacks can run during a build; notify after it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _keep();
      notifyListeners();
    });
  }
}

class _BackToClosed extends PopEntry<Object?> {
  _BackToClosed(this.onBack);

  final ValueChanged<bool> onBack;

  @override
  final ValueNotifier<bool> canPopNotifier = ValueNotifier(false);

  @override
  void onPopInvokedWithResult(bool didPop, Object? result) => onBack(didPop);

  /// Whether [route] would stop Back without this entry too: it has unsaved
  /// work, or a page of its own to go back to.
  bool stopsWithout(ModalRoute<dynamic> route) {
    canPopNotifier.value = true;
    final stops = route.popDisposition == RoutePopDisposition.doNotPop;
    canPopNotifier.value = false;
    return stops;
  }
}

class _ShellRouteObserver extends NavigatorObserver {
  _ShellRouteObserver(this.controller);

  final DesktopShellController controller;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    controller._stack.add(route);
    if (route is PageRoute) {
      if (controller._fromMenu) controller._menuPages[route] = true;
      final opened = controller._whenOpened;
      if (opened != null && controller._overHome.isNotEmpty) {
        controller._whenOpened = null;
        opened(route);
      }
    }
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
