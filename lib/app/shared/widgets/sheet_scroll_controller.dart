import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// For a list that fills a bottom sheet: pulling down at its top moves the
/// sheet with the finger, and letting go far or fast enough closes it.
/// Outside a draggable [BottomSheet] it is a plain [ScrollController].
///
/// [SheetPull] gives it to the lists of a sheet. Only a list that needs its
/// own controller has to make one.
class SheetScrollController extends ScrollController {
  SheetScrollController({super.initialScrollOffset});

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _SheetScrollPosition(
    physics: physics,
    context: context,
    initialPixels: initialScrollOffset,
    keepScrollOffset: keepScrollOffset,
    oldPosition: oldPosition,
    debugLabel: debugLabel,
  );
}

/// Around the content of every bottom sheet: pulling its list down at the top
/// closes the sheet, without the list having to ask for it.
class SheetPull extends StatefulWidget {
  const SheetPull({super.key, required this.child});

  final Widget child;

  @override
  State<SheetPull> createState() => _SheetPullState();
}

class _SheetPullState extends State<SheetPull> {
  final _scroll = SheetScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      PrimaryScrollController(controller: _scroll, child: widget.child);
}

class _SheetScrollPosition extends ScrollPositionWithSingleContext {
  _SheetScrollPosition({
    required super.physics,
    required super.context,
    super.initialPixels,
    super.keepScrollOffset,
    super.oldPosition,
    super.debugLabel,
  });

  /// How far the sheet is pulled down, in logical pixels.
  double _pulled = 0;
  BottomSheet? _sheet;
  double _height = 1;

  BottomSheet? _findSheet() {
    final host = context.storageContext;
    final sheet = host.findAncestorWidgetOfExactType<BottomSheet>();
    if (sheet == null ||
        !sheet.enableDrag ||
        sheet.animationController == null) {
      return null;
    }
    final box = host
        .findAncestorStateOfType<State<BottomSheet>>()
        ?.context
        .findRenderObject();
    if (box is! RenderBox || !box.hasSize || box.size.height <= 0) {
      return null;
    }
    _height = box.size.height;
    return sheet;
  }

  void _move(double by) {
    final sheet = _sheet!;
    _pulled = math.max(0, _pulled + by);
    sheet.animationController!.value = 1 - _pulled / _height;
  }

  @override
  void applyUserOffset(double delta) {
    if (_sheet != null) {
      final rest = _pulled + delta;
      if (rest > 0) {
        _move(delta);
        return;
      }
      // Back up: the sheet is in its place and the list scrolls again.
      _move(-_pulled);
      _release(0);
      if (rest < 0) super.applyUserOffset(rest);
      return;
    }
    if (delta > 0 &&
        axisDirection == AxisDirection.down &&
        pixels - delta < minScrollExtent) {
      final sheet = _findSheet();
      final animation = sheet?.animationController;
      if (sheet != null && animation!.status == AnimationStatus.completed) {
        final toTop = math.max(0.0, pixels - minScrollExtent);
        if (toTop > 0) super.applyUserOffset(toTop);
        _sheet = sheet;
        sheet.onDragStart?.call(DragStartDetails());
        _move(delta - toTop);
        return;
      }
    }
    super.applyUserOffset(delta);
  }

  void _release(double down) {
    final sheet = _sheet;
    if (sheet == null) return;
    final animation = sheet.animationController!;
    final pulled = _pulled;
    _sheet = null;
    _pulled = 0;
    final far = pulled > math.min(120, _height * .2);
    final closing = pulled > 0 && (down > 500 || (far && down > -300));
    if (closing) {
      if (animation.value > 0) {
        animation.fling(velocity: -math.max(1.0, down / _height));
      }
    } else {
      animation.forward();
    }
    sheet.onDragEnd?.call(
      DragEndDetails(
        velocity: Velocity(pixelsPerSecond: Offset(0, down)),
        primaryVelocity: down,
      ),
      isClosing: closing,
    );
    if (closing) sheet.onClosing();
  }

  @override
  void goBallistic(double velocity) {
    if (_sheet != null) {
      _release(-velocity);
      super.goBallistic(0);
      return;
    }
    super.goBallistic(velocity);
  }

  @override
  void beginActivity(ScrollActivity? newActivity) {
    if (_sheet != null && newActivity is! DragScrollActivity) _release(0);
    super.beginActivity(newActivity);
  }

  @override
  Drag drag(DragStartDetails details, VoidCallback dragCancelCallback) {
    if (_sheet != null) _release(0);
    return super.drag(details, dragCancelCallback);
  }
}
