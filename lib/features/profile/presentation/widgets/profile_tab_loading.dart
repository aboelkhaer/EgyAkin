import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// Fades a card of the Profile tab in over its outline once it has loaded.
class ProfileTabSwap extends StatelessWidget {
  const ProfileTabSwap({
    super.key,
    required this.padding,
    required this.loading,
    required this.skeleton,
    required this.child,
  });

  final EdgeInsetsGeometry padding;
  final bool loading;
  final Widget skeleton;

  /// Null once loaded: the card is not there.
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final still = NewLookMetrics.reduceMotion(context);
    final shown = loading ? skeleton : child;
    return AnimatedSize(
      duration: still ? Duration.zero : NewLookMetrics.page,
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      clipBehavior: Clip.none,
      child: AnimatedSwitcher(
        duration: still ? Duration.zero : NewLookMetrics.page,
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topCenter,
          clipBehavior: Clip.none,
          children: [
            for (final old in previous)
              Positioned(top: 0, left: 0, right: 0, child: old),
            ?current,
          ],
        ),
        child: shown == null
            ? const SizedBox(key: ValueKey('none'), width: double.infinity)
            : Padding(
                key: ValueKey(loading ? 'loading' : 'loaded'),
                padding: padding,
                child: SizedBox(width: double.infinity, child: shown),
              ),
      ),
    );
  }
}

class _Shine extends StatelessWidget {
  const _Shine({required this.child, this.onWine = false});

  final Widget child;
  final bool onWine;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final base = onWine
        ? c.onPrimary.withValues(alpha: .14)
        : c.isDark
        ? c.text.withValues(alpha: .08)
        : Color.lerp(c.segmentTrack, c.muted, .1)!;
    final light = onWine
        ? c.onPrimary.withValues(alpha: .3)
        : c.isDark
        ? c.text.withValues(alpha: .16)
        : Color.lerp(c.segmentTrack, c.surface, .45)!;
    return Semantics(
      label: context.tr('Loading'),
      child: ExcludeSemantics(
        child: Shimmer.fromColors(
          baseColor: base,
          highlightColor: light,
          period: const Duration(milliseconds: 1400),
          enabled: !NewLookMetrics.reduceMotion(context),
          direction: Directionality.of(context) == TextDirection.rtl
              ? ShimmerDirection.rtl
              : ShimmerDirection.ltr,
          child: child,
        ),
      ),
    );
  }
}

Widget _bone(double? width, double height, {double radius = 6}) => Container(
  width: width,
  height: height,
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(radius),
  ),
);

Widget _line(double share, double height) => FractionallySizedBox(
  alignment: AlignmentDirectional.centerStart,
  widthFactor: share,
  child: _bone(null, height),
);

Widget _dot(double size) => _bone(size, size, radius: size);

/// The outline of "My professional profile".
class MyProfileSkeleton extends StatelessWidget {
  const MyProfileSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return HomeSurface(
      key: const ValueKey('my-profile-loading'),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Shine(
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 5),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _line(.7, 13),
                      const SizedBox(height: 9),
                      _line(.9, 10),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _dot(32),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 56,
            decoration: BoxDecoration(
              color: c.isDark ? c.text.withValues(alpha: .06) : c.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: _Shine(
              child: Row(
                children: [
                  for (var i = 0; i < 2; i++)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _bone(22, 14),
                          const SizedBox(height: 7),
                          _bone(58, 9),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The outline of "Invite a colleague".
class InviteSkeleton extends StatelessWidget {
  const InviteSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      key: const ValueKey('invite-loading'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: c.primaryGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: homeShadow(c, tint: c.primary),
      ),
      child: _Shine(
        onWine: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _bone(42, 42, radius: 13),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _line(.55, 13),
                      const SizedBox(height: 9),
                      _line(.85, 10),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _bone(null, 66, radius: 12),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: _bone(null, 44, radius: 13)),
                const SizedBox(width: 10),
                Expanded(child: _bone(null, 44, radius: 13)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
