import 'package:flutter/foundation.dart';
import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/routes/route_layout.dart';
import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:flutter/material.dart';

/// On wide windows, shows a pushed page as a centered column [maxWidth] wide
/// over a neutral backdrop. Phones (and windows barely wider than the column)
/// get the page unchanged.
///
/// Inside the column [MediaQuery.size] is the column's size, so pages that
/// size things from the screen width keep their phone proportions.
class ResponsivePageFrame extends StatelessWidget {
  const ResponsivePageFrame({
    super.key,
    required this.maxWidth,
    required this.child,
    this.fillsDesktop = false,
    this.desktopMaxWidth,
  });

  /// Used instead of [maxWidth] on desktop (≥ 900px), when set.
  final double? desktopMaxWidth;

  /// The page has its own desktop layout: no column on desktop (≥ 900px).
  final bool fillsDesktop;

  /// `null` leaves the page full-window (it lays out its own wide UI).
  final double? maxWidth;
  final Widget child;

  /// Narrower margins than this look like a rendering glitch, not a layout.
  static const double _minGutters = 64;

  @override
  Widget build(BuildContext context) {
    final desktop = context.isDesktopLayout;
    final maxWidth = (desktop ? desktopMaxWidth : null) ?? this.maxWidth;
    final media = MediaQuery.of(context);
    if (maxWidth == null ||
        media.size.width < maxWidth + _minGutters ||
        (fillsDesktop && desktop)) {
      return child;
    }
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ColoredBox(
      color: dark ? const Color(0xFF2A2527) : const Color(0xFFEFE9DE),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: dark ? const Color(0xFF211B1E) : Colors.white,
              borderRadius: BorderRadius.circular(kIsWeb ? 12 : 0),
              border: kIsWeb
                  ? Border.all(
                      color: dark
                          ? const Color(0xFF3A3337)
                          : const Color(0xFFEFE9DE),
                    )
                  : null,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: dark ? 0.45 : 0.08),
                  blurRadius: 28,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(kIsWeb ? 12 : 0),
              child: SizedBox(
                width: maxWidth,
                height: double.infinity,
                child: MediaQuery(
                  data: media.copyWith(size: Size(maxWidth, media.size.height)),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Wraps every [MaterialPageRoute] page in a [ResponsivePageFrame] (width per
/// route from [maxWidthFor]) under its [PageTrail], then runs the [inner] platform transition.
class FramedPageTransitionsBuilder extends PageTransitionsBuilder {
  const FramedPageTransitionsBuilder(this.inner, this.maxWidthFor);

  final PageTransitionsBuilder inner;
  final double? Function(Route<dynamic> route) maxWidthFor;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      inner.delegatedTransition;

  @override
  Duration get transitionDuration => inner.transitionDuration;

  @override
  Duration get reverseTransitionDuration => inner.reverseTransitionDuration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return inner.buildTransitions<T>(
      route,
      context,
      animation,
      secondaryAnimation,
      PageTrail(
        route: route,
        child: ResponsivePageFrame(
          maxWidth: maxWidthFor(route),
          desktopMaxWidth: RouteLayout.desktopMaxWidthForRoute(route),
          fillsDesktop: RouteLayout.fillsDesktop(route),
          child: child,
        ),
      ),
    );
  }
}
