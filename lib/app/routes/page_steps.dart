import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/routes/app_routes.dart';
import 'package:egy_akin/app/routes/route_layout.dart';
import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/app/routes/web_page_title.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/widgets.dart';

/// What each open page calls itself, for the way back to it: "Back · Profile
/// › Consultations". The headers report their own title here, so a patient's
/// file is named after the patient and a group after the group. A name stays
/// on the screen; the browser's tab and address never get it.
class PageNames extends ChangeNotifier {
  PageNames._();

  static final PageNames instance = PageNames._();

  final Expando<String> _names = Expando('pageName');

  /// The pages open inside home's tabs, such as Settings & more under Profile,
  /// each with the address of its tab. A page opened from one goes back to it.
  final Map<ModalRoute<dynamic>, String?> _inTabs = {};

  /// The page around [context] is called [name], as shown to the doctor.
  static void report(BuildContext context, String name) {
    final route = ModalRoute.of(context);
    if (route is! PageRoute || name.trim().isEmpty) return;
    // Home greets the doctor; it is called by its tab.
    if (RouteLayout.nameOf(route) == AppRoutes.home) return;
    final home = DesktopShellController.instance.homeAround(route);
    if (home != null) {
      instance._inTabs
        ..removeWhere((open, _) => !open.isActive)
        ..putIfAbsent(route, () => WebAddress.of(home));
    }
    if (instance._names[route] == name) return;
    instance._names[route] = name;
    // Headers report while they build.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => instance.notifyListeners(),
    );
  }

  /// The name of [step] in the app's language; null when it has none.
  static String? of(BuildContext context, PageStep step, {Route? from}) {
    final route = step.route;
    final own = route == null ? null : instance._names[route];
    if (own != null) return own;
    if (route != null && RouteLayout.nameOf(route) == AppRoutes.home) {
      final inTab = openInTab(route, except: from);
      if (inTab != null) return instance._names[inTab];
    }
    final name = WebPageTitle.nameOf(step.address);
    return name == null ? null : context.tr(name);
  }

  /// The page open inside the tab of [home] on screen; null when the tab shows
  /// itself.
  static ModalRoute<dynamic>? openInTab(Route home, {Route? except}) {
    final tab = WebAddress.of(home);
    return instance._inTabs.entries
        .where((open) =>
            open.key != except && open.key.isActive && open.value == tab)
        .lastOrNull
        ?.key;
  }

  /// Phones: the page that Back from the page around [context] goes to; null
  /// when there is none, or in a dialog or a sheet.
  static String? before(BuildContext context) {
    final route = ModalRoute.of(context);
    if (route is! PageRoute) return null;
    final steps = DesktopShellController.instance.stepsTo(route);
    return steps.length < 2 ? null : of(context, steps[steps.length - 2], from: route);
  }

  /// Rebuilds when a page opens, closes or gets another name.
  static final Listenable changes = Listenable.merge([
    DesktopShellController.instance,
    instance,
  ]);
}

/// Reports the [name] of the page around it; [child] as it is.
class PageName extends StatelessWidget {
  const PageName(this.name, {super.key, required this.child});

  final String name;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    PageNames.report(context, name);
    return child;
  }
}
