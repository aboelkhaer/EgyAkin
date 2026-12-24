import 'package:flutter/widgets.dart';

/// Material 3 window size classes, by available width.
enum WindowSize {
  /// Phones (< 600).
  compact,

  /// Small tablets, narrow browser windows (600–839).
  medium,

  /// Tablets in landscape, laptops (840–1199).
  expanded,

  /// Desktops (≥ 1200).
  large;

  bool atLeast(WindowSize other) => index >= other.index;
}

abstract final class Breakpoints {
  static const double medium = 600;
  static const double expanded = 840;
  static const double large = 1200;

  /// From this width (web, desktop and landscape tablets) screens switch to
  /// the desktop layout: sidebar shell and the `widgets/desktop` kit.
  static const double desktop = 900;

  static WindowSize sizeOf(double width) {
    if (width >= large) return WindowSize.large;
    if (width >= expanded) return WindowSize.expanded;
    if (width >= medium) return WindowSize.medium;
    return WindowSize.compact;
  }
}

/// Max widths for centered content on wide windows.
abstract final class ContentWidth {
  /// Sign-in, short forms, confirmation pages.
  static const double form = 520;

  /// Account forms (change password, email verification, contact us).
  static const double account = 600;

  /// Feeds and single-column lists (posts, notifications, comments).
  static const double feed = 680;

  /// Composers and profile forms (create post or group, edit profile).
  static const double compose = 720;

  /// Detail and settings pages.
  static const double reading = 800;

  /// Dashboards and multi-column grids.
  static const double wide = 1200;

  /// Pages inside the desktop shell (next to the sidebar).
  static const double dashboard = 1440;
}

extension ResponsiveContext on BuildContext {
  WindowSize get windowSize =>
      Breakpoints.sizeOf(MediaQuery.sizeOf(this).width);

  /// Phone-width window (< 600). Layouts here must match the phone design.
  bool get isCompactWindow => windowSize == WindowSize.compact;

  /// Tablet or desktop window (≥ 600).
  bool get isWideWindow => windowSize.atLeast(WindowSize.medium);

  /// Landscape tablet or desktop window (≥ 840).
  bool get isExpandedWindow => windowSize.atLeast(WindowSize.expanded);

  /// Desktop layout (≥ 900): sidebar shell and desktop widgets. Below this
  /// width every screen keeps its phone layout.
  ///
  /// Pages next to the desktop sidebar are narrower than the window, so they
  /// ask [DesktopShellScope] rather than their own width.
  bool get isDesktopLayout =>
      DesktopShellScope.isActive(this) ||
      MediaQuery.sizeOf(this).width >= Breakpoints.desktop;

  /// Where a full page opened from a home tab goes. Phones: over the home's
  /// floating bottom bar, which would cover the page's end. Wider windows
  /// have a rail or a sidebar instead, and the page stays beside it.
  NavigatorState get pageNavigator {
    final root = Navigator.of(this, rootNavigator: true);
    // The root sees the whole window; a tab only sees its part of it.
    return root.context.isWideWindow ? Navigator.of(this) : root;
  }
}

/// Marks pages shown inside the desktop shell (window ≥ 900px with the
/// sidebar), whose own width can be under 900px.
class DesktopShellScope extends InheritedWidget {
  const DesktopShellScope({
    super.key,
    required this.active,
    required super.child,
  });

  final bool active;

  static bool isActive(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DesktopShellScope>()?.active ??
      false;

  @override
  bool updateShouldNotify(DesktopShellScope oldWidget) =>
      active != oldWidget.active;
}
