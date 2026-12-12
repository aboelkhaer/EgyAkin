import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Lets a mouse or trackpad drag carousels and horizontal lists, which only
/// respond to touch by default (they have no visible scrollbar on desktop).
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
    PointerDeviceKind.touch,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.mouse,
    PointerDeviceKind.unknown,
  };
}
