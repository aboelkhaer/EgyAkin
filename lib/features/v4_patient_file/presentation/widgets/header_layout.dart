import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A bar that stays at the top of a scroll view without taking room in it:
/// what follows starts at the same place, and slides under the bar. Pinned
/// headers after it stop at its lower edge.
class SliverOverlayBar extends SingleChildRenderObjectWidget {
  const SliverOverlayBar({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSliverOverlayBar();
}

class _RenderSliverOverlayBar extends RenderSliverSingleBoxAdapter {
  @override
  double childMainAxisPosition(covariant RenderObject child) => 0;

  @override
  void performLayout() {
    final constraints = this.constraints;
    child!.layout(constraints.asBoxConstraints(), parentUsesSize: true);
    final height = child!.size.height;
    geometry = SliverGeometry(
      paintExtent: math.min(height, constraints.remainingPaintExtent),
      layoutExtent: 0,
      maxPaintExtent: height,
      maxScrollObstructionExtent: height,
      hasVisualOverflow: true,
    );
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config.addTagForChildren(RenderViewport.excludeFromScrolling);
  }
}

/// [gap] above [child] and [below] under it, only while the child shows
/// something. For banners
/// that are always in the tree and empty most of the time.
class GapAbove extends SingleChildRenderObjectWidget {
  const GapAbove({
    super.key,
    required this.gap,
    this.below = 0,
    required Widget super.child,
  });

  final double gap;
  final double below;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGapAbove(gap, below);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderGapAbove)
      ..gap = gap
      ..below = below;
  }
}

class _RenderGapAbove extends RenderShiftedBox {
  _RenderGapAbove(this._gap, this._below) : super(null);

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double _below;
  set below(double value) {
    if (value == _below) return;
    _below = value;
    markNeedsLayout();
  }

  double _with(double height) => height == 0 ? 0 : height + _gap + _below;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _with(super.computeMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _with(super.computeMaxIntrinsicHeight(width));

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final size = child!.getDryLayout(constraints);
    return constraints.constrain(Size(size.width, _with(size.height)));
  }

  @override
  void performLayout() {
    child!.layout(constraints, parentUsesSize: true);
    final inner = child!.size;
    size = constraints.constrain(Size(inner.width, _with(inner.height)));
    (child!.parentData! as BoxParentData).offset = Offset(
      0,
      inner.height == 0 ? 0 : _gap,
    );
  }
}
