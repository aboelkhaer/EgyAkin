import 'package:flutter/material.dart';

/// Smooth fade + slight rise for Flutter web / desktop shells.
///
/// Mobile-style Cupertino slides and Material zooms fight the centered
/// [ResponsivePageFrame] and look broken in the browser.
class WebPageTransitionsBuilder extends PageTransitionsBuilder {
  const WebPageTransitionsBuilder();

  static const Duration _forward = Duration(milliseconds: 220);
  static const Duration _reverse = Duration(milliseconds: 180);

  @override
  Duration get transitionDuration => _forward;

  @override
  Duration get reverseTransitionDuration => _reverse;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    // Incoming page: fade in and rise slightly.
    final incoming = FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.018),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );

    // Outgoing page under a push: gentle fade so the framed panel doesn't
    // slide sideways under the backdrop.
    final outgoing = FadeTransition(
      opacity: Tween<double>(begin: 1, end: 0.92).animate(
        CurvedAnimation(
          parent: secondaryAnimation,
          curve: Curves.easeOut,
        ),
      ),
      child: incoming,
    );

    return outgoing;
  }
}
