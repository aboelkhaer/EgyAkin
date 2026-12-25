import 'package:egy_akin/app/responsive/responsive_page_frame.dart';
import 'package:egy_akin/app/routes/route_layout.dart';
import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:flutter/material.dart';

/// [builder]'s page, framed for wide windows like [MaterialPageRoute] pages.
Widget framedRoutePage(BuildContext context, WidgetBuilder builder) {
  final route = ModalRoute.of(context);
  return PageTrail(
    route: route,
    child: ResponsivePageFrame(
      maxWidth: RouteLayout.maxWidthForRoute(route),
      desktopMaxWidth: RouteLayout.desktopMaxWidthForRoute(route),
      fillsDesktop: RouteLayout.fillsDesktop(route),
      child: EdgeSwipeBack(child: builder(context)),
    ),
  );
}

/// Fades the page in/out, and supports the iOS-style swipe from the edge to pop.
///
/// Avoids [CupertinoPageRoute] slide internals (which caused a frozen /
/// black split screen when combined with fade).
class FadeSwipeBackPageRoute<T> extends PageRouteBuilder<T> {
  FadeSwipeBackPageRoute({
    required WidgetBuilder builder,
    super.settings,
    Duration fadeDuration = const Duration(milliseconds: 260),
  }) : super(
         opaque: true,
         barrierDismissible: false,
         transitionDuration: fadeDuration,
         reverseTransitionDuration: fadeDuration,
         pageBuilder: (context, animation, secondaryAnimation) {
           return framedRoutePage(context, builder);
         },
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           return FadeTransition(
             opacity: CurvedAnimation(
               parent: animation,
               curve: Curves.easeOut,
               reverseCurve: Curves.easeIn,
             ),
             child: child,
           );
         },
       );
}

/// Thin drag from the edge where pages come from the back (left in English,
/// right in Arabic) → [Navigator.maybePop].
///
/// During the drag we only preview a light slide. On commit we clear that
/// offset immediately and let the route's reverse transition own the pop —
/// animating both was what made chat-info look broken / "panicky".
class EdgeSwipeBack extends StatefulWidget {
  final Widget child;

  const EdgeSwipeBack({super.key, required this.child});

  @override
  State<EdgeSwipeBack> createState() => _EdgeSwipeBackState();
}

class _EdgeSwipeBackState extends State<EdgeSwipeBack>
    with SingleTickerProviderStateMixin {
  static const double _edgeWidth = 24;
  static const double _popDistance = 64;

  /// How far the preview tracks the finger (fraction of screen width).
  static const double _previewFactor = 0.22;

  late final AnimationController _drag;
  bool _dragging = false;

  @override
  void initState() {
    super.initState();
    _drag = AnimationController(vsync: this, value: 0);
  }

  @override
  void dispose() {
    _drag.dispose();
    super.dispose();
  }

  bool get _canAttemptPop {
    final route = ModalRoute.of(context);
    if (route == null || !route.isCurrent) return false;
    // Use navigator history, not route.canPop — PopScope(canPop: false)
    // still wants maybePop so onPopInvoked can run custom pop logic.
    return Navigator.of(context).canPop();
  }

  /// 1 when Back is a drag to the right, -1 (Arabic) to the left.
  double get _sign => Directionality.of(context) == TextDirection.rtl ? -1 : 1;

  void _onDragStart(DragStartDetails details) {
    if (!_canAttemptPop) return;
    _dragging = true;
  }

  void _onDragUpdate(DragUpdateDetails details) {
    if (!_dragging) return;
    final width = MediaQuery.sizeOf(context).width;
    if (width <= 0) return;
    final delta = (details.primaryDelta ?? 0) * _sign;
    _drag.value = (_drag.value + delta / width).clamp(0.0, 1.0);
  }

  Future<void> _onDragEnd(DragEndDetails details) async {
    if (!_dragging) return;
    _dragging = false;
    final width = MediaQuery.sizeOf(context).width;
    final vx = details.velocity.pixelsPerSecond.dx * _sign;
    final shouldPop =
        _drag.value > 0.28 ||
        (vx > 650 && _drag.value > 0.06) ||
        (_drag.value * width > _popDistance);

    if (shouldPop) {
      // Drop the preview offset so it doesn't fight the route slide-out.
      _drag.value = 0;
      if (mounted) await Navigator.of(context).maybePop();
      return;
    }

    await _drag.animateTo(
      0,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
    );
  }

  void _onDragCancel() {
    if (!_dragging) return;
    _dragging = false;
    _drag.animateTo(
      0,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _drag,
      builder: (context, child) {
        final width = MediaQuery.sizeOf(context).width;
        final dx = _drag.value * width * _previewFactor * _sign;
        return Stack(
          fit: StackFit.expand,
          children: [
            Transform.translate(offset: Offset(dx, 0), child: child),
            // Only the start edge captures the back-swipe.
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: _edgeWidth,
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onHorizontalDragStart: _onDragStart,
                onHorizontalDragUpdate: _onDragUpdate,
                onHorizontalDragEnd: _onDragEnd,
                onHorizontalDragCancel: _onDragCancel,
              ),
            ),
          ],
        );
      },
      child: widget.child,
    );
  }
}
