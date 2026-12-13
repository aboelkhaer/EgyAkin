import 'package:flutter/widgets.dart';

/// Fixed scroll inset matching the overlay community header body height.
class CommunityChromeScope extends InheritedWidget {
  final double scrollTopInset;

  /// Extra end padding inside the feed list, so the scrollbar sits beside
  /// the post cards instead of over them (desktop only; 0 on phones).
  final double scrollEndInset;

  const CommunityChromeScope({
    super.key,
    required this.scrollTopInset,
    this.scrollEndInset = 0,
    required super.child,
  });

  static double endInsetOf(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<CommunityChromeScope>()
            ?.scrollEndInset ??
        0;
  }

  static double of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<CommunityChromeScope>()
            ?.scrollTopInset ??
        0;
  }

  @override
  bool updateShouldNotify(CommunityChromeScope oldWidget) {
    return oldWidget.scrollTopInset != scrollTopInset ||
        oldWidget.scrollEndInset != scrollEndInset;
  }
}
