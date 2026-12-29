import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/material.dart';

/// Plays Home's entrance once each time [shown] turns true.
class HomeMotion extends StatefulWidget {
  const HomeMotion({super.key, required this.shown, required this.child});

  final bool shown;
  final Widget child;

  static Animation<double>? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_MotionScope>()?.animation;

  @override
  State<HomeMotion> createState() => _HomeMotionState();
}

class _HomeMotionState extends State<HomeMotion>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    if (widget.shown) _controller.forward();
  }

  @override
  void didUpdateWidget(HomeMotion old) {
    super.didUpdateWidget(old);
    if (widget.shown == old.shown) return;
    if (widget.shown) {
      _controller.forward(from: 0);
    } else {
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _MotionScope(
    animation: MediaQuery.disableAnimationsOf(context)
        ? kAlwaysCompleteAnimation
        : _controller,
    child: widget.child,
  );
}

class _MotionScope extends InheritedWidget {
  const _MotionScope({required this.animation, required super.child});

  final Animation<double> animation;

  @override
  bool updateShouldNotify(_MotionScope old) => old.animation != animation;
}

/// The part of Home's entrance that belongs to the [order]th section.
Animation<double> homeEntrance(Animation<double> parent, int order) {
  final start = (order.clamp(0, 7)) * .07;
  return parent.drive(
    CurveTween(curve: Interval(start, start + .5, curve: Curves.easeOutCubic)),
  );
}

/// Fades and lifts a section into place.
class HomeReveal extends StatelessWidget {
  const HomeReveal({super.key, required this.order, required this.child});

  final int order;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final motion = HomeMotion.of(context);
    if (motion == null) return child;
    final t = homeEntrance(motion, order);
    return AnimatedBuilder(
      animation: t,
      child: child,
      builder: (context, child) => Opacity(
        opacity: t.value,
        alwaysIncludeSemantics: true,
        child: Transform.translate(
          offset: Offset(0, (1 - t.value) * 18),
          child: child,
        ),
      ),
    );
  }
}

/// A value that eases from 0 to [value], in step with Home's entrance when
/// there is one.
class HomeEase extends StatelessWidget {
  const HomeEase({
    super.key,
    required this.value,
    required this.builder,
    this.order = 3,
  });

  final double value;
  final int order;
  final Widget Function(BuildContext context, double value) builder;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return builder(context, value);
    final motion = HomeMotion.of(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: motion == null ? 0 : value, end: value),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, eased, _) {
        if (motion == null) return builder(context, eased);
        final t = homeEntrance(motion, order);
        return AnimatedBuilder(
          animation: t,
          builder: (context, _) => builder(context, eased * t.value),
        );
      },
    );
  }
}

/// Gives a little under the finger.
class HomePress extends StatefulWidget {
  const HomePress({
    super.key,
    required this.child,
    this.enabled = true,
    this.scale = .96,
  });

  final Widget child;
  final bool enabled;
  final double scale;

  @override
  State<HomePress> createState() => _HomePressState();
}

class _HomePressState extends State<HomePress> {
  bool _down = false;
  Offset? _from;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }
    return Listener(
      onPointerDown: (e) {
        _from = e.position;
        _set(true);
      },
      onPointerMove: (e) {
        if (_from case final from? when (e.position - from).distance > 12) {
          _set(false);
        }
      },
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down ? widget.scale : 1,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// Soft lift under Home's cards.
List<BoxShadow>? homeShadow(NewLookColors c, {Color? tint}) => c.isDark
    ? null
    : [
        BoxShadow(
          color: (tint ?? c.primary).withValues(
            alpha: tint == null ? .05 : .22,
          ),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ];

/// Home's card surface, with ink for what is inside.
class HomeSurface extends StatelessWidget {
  const HomeSurface({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius = 20,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final shape = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: shape, boxShadow: homeShadow(c)),
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: shape,
          side: BorderSide(color: c.hairline.withValues(alpha: .8)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
