import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Centers [child] and caps its width at [maxWidth]; below that it fills the
/// available width, so phone layouts are unchanged.
class MaxWidthBox extends StatelessWidget {
  const MaxWidthBox({
    super.key,
    required this.maxWidth,
    required this.child,
    this.alignment = Alignment.topCenter,
  });

  final double maxWidth;
  final AlignmentGeometry alignment;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}

/// Sliver version of [MaxWidthBox]: pads [sliver] so its content is centered
/// and at most [maxWidth] wide, while the scroll view (and its scrollbar)
/// keeps the full width.
class SliverMaxWidth extends StatelessWidget {
  const SliverMaxWidth({
    super.key,
    required this.maxWidth,
    required this.sliver,
  });

  final double maxWidth;
  final Widget sliver;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) => SliverPadding(
        padding: EdgeInsets.symmetric(
          horizontal: centeredGutter(constraints.crossAxisExtent, maxWidth),
        ),
        sliver: sliver,
      ),
    );
  }
}

/// Side gutter that centers [maxWidth] of content in [availableWidth].
double centeredGutter(double availableWidth, double maxWidth) =>
    math.max(0, (availableWidth - maxWidth) / 2);

/// Builds a full-width scroll view whose padding centers the content at
/// [maxWidth], so the wheel scrolls it from anywhere in the window and the
/// scrollbar stays at the edge. [builder] receives the horizontal padding to
/// add to the scroll view's own padding.
///
/// Below the scroll view [MediaQuery.size] is the column's size, so items
/// that size from the screen width fit the column.
class CenteredScrollPadding extends StatelessWidget {
  const CenteredScrollPadding({
    super.key,
    required this.maxWidth,
    required this.builder,
  });

  final double maxWidth;
  final Widget Function(BuildContext context, double gutter) builder;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = centeredGutter(constraints.maxWidth, maxWidth);
        final media = MediaQuery.of(context);
        // Always wrapped, so crossing the breakpoint keeps the scroll state.
        return MediaQuery(
          data: gutter == 0
              ? media
              : media.copyWith(
                  size: Size(
                    constraints.maxWidth - 2 * gutter,
                    media.size.height,
                  ),
                ),
          child: Builder(builder: (context) => builder(context, gutter)),
        );
      },
    );
  }
}
