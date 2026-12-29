import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// A part of the Patients header that slides up out of view while the list
/// scrolls down, as the Community header does.
class PatientsCollapsingHeader extends StatelessWidget {
  const PatientsCollapsingHeader({
    super.key,
    required this.hidden,
    required this.child,
  });

  final ValueListenable<bool> hidden;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: hidden,
    child: SizedBox(width: double.infinity, child: child),
    builder: (context, isHidden, child) => TweenAnimationBuilder<double>(
      tween: Tween(end: isHidden ? 0 : 1),
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, t, child) => ClipRect(
        child: Align(
          alignment: Alignment.bottomCenter,
          heightFactor: t,
          child: IgnorePointer(
            ignoring: isHidden,
            child: ExcludeSemantics(
              excluding: isHidden,
              child: Opacity(opacity: t, child: child),
            ),
          ),
        ),
      ),
    ),
  );
}
