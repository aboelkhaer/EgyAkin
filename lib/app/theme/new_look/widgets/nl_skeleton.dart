import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

import '../new_look_theme.dart';

/// What a [NLSkeleton] stands in for.
enum NLSkeletonKind {
  /// Rows with a round photo and two lines.
  people,

  /// Rows with a square icon and two lines.
  rows,

  /// Taller cards: posts, cases, studies.
  cards,

  /// Labelled fields.
  form,

  /// A few plain lines inside a card.
  lines,
}

/// Shimmering placeholders in the shape of the content on its way. Works in
/// a page body, a sheet or a list.
class NLSkeleton extends StatelessWidget {
  const NLSkeleton({
    super.key,
    this.kind = NLSkeletonKind.rows,
    this.count,
    this.padding = const EdgeInsets.fromLTRB(16, 16, 16, 16),
    this.framed = true,
    this.isDark,
  });

  final NLSkeletonKind kind;
  final int? count;
  final EdgeInsetsGeometry padding;

  /// Draws the card behind the placeholders.
  final bool framed;
  final bool? isDark;

  @override
  Widget build(BuildContext context) {
    final c = switch (isDark) {
      true => NewLookColors.dark,
      false => NewLookColors.light,
      null => context.nl,
    };
    final base = c.isDark ? const Color(0xFF463E42) : c.segmentTrack;
    final light = c.isDark ? const Color(0xFF564C51) : c.surface;

    Widget bone(double? width, double height, {double radius = 6}) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    Widget line(double factor, double height) => FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: factor,
      child: bone(null, height),
    );
    Widget shine(Widget child) => NewLookMetrics.reduceMotion(context)
        ? child
        : Shimmer.fromColors(
            baseColor: base,
            highlightColor: light,
            child: child,
          );
    Widget card(Widget child, {EdgeInsetsGeometry? inset}) => !framed
        ? shine(child)
        : Container(
            padding: inset ?? const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: c.hairline.withValues(alpha: .8)),
              boxShadow: c.isDark
                  ? null
                  : [
                      BoxShadow(
                        color: c.primary.withValues(alpha: .05),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
            ),
            child: shine(child),
          );

    final n =
        count ??
        switch (kind) {
          NLSkeletonKind.people || NLSkeletonKind.rows => 6,
          NLSkeletonKind.cards => 3,
          NLSkeletonKind.form => 4,
          NLSkeletonKind.lines => 3,
        };

    Widget row(int i) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          bone(44, 44, radius: kind == NLSkeletonKind.people ? 22 : 14),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                line(i.isEven ? .62 : .48, 12),
                const SizedBox(height: 9),
                line(i.isEven ? .86 : .74, 10),
              ],
            ),
          ),
        ],
      ),
    );

    final List<Widget> parts = switch (kind) {
      NLSkeletonKind.people || NLSkeletonKind.rows => [
        card(
          Column(children: [for (var i = 0; i < n; i++) row(i)]),
          inset: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        ),
      ],
      NLSkeletonKind.cards => [
        for (var i = 0; i < n; i++)
          card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    bone(40, 40, radius: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          line(.5, 12),
                          const SizedBox(height: 8),
                          line(.3, 9),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                line(1, 10),
                const SizedBox(height: 9),
                line(.92, 10),
                const SizedBox(height: 9),
                line(.6, 10),
                const SizedBox(height: 16),
                Row(
                  children: [
                    bone(72, 26, radius: 10),
                    const SizedBox(width: 8),
                    bone(72, 26, radius: 10),
                  ],
                ),
              ],
            ),
          ),
      ],
      NLSkeletonKind.form => [
        card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < n; i++) ...[
                if (i > 0) const SizedBox(height: 16),
                line(.32, 11),
                const SizedBox(height: 9),
                bone(double.infinity, 48, radius: 12),
              ],
            ],
          ),
        ),
      ],
      NLSkeletonKind.lines => [
        card(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < n; i++) ...[
                if (i > 0) const SizedBox(height: 11),
                line(i == n - 1 ? .55 : (i.isEven ? 1 : .85), 11),
              ],
            ],
          ),
        ),
      ],
    };

    final body = Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, part) in parts.indexed) ...[
            if (i > 0) const SizedBox(height: 12),
            part,
          ],
        ],
      ),
    );

    return Semantics(
      label: Directionality.of(context) == TextDirection.rtl
          ? 'جارٍ التحميل'
          : 'Loading',
      excludeSemantics: true,
      child: SingleChildScrollView(
        primary: false,
        physics: const NeverScrollableScrollPhysics(),
        child: body,
      ),
    );
  }
}

/// A quiet loader for the next page at the end of a list.
class NLMoreLoading extends StatelessWidget {
  const NLMoreLoading({super.key, this.padding = 16});

  final double padding;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: padding),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: c.surface,
            shape: BoxShape.circle,
            border: Border.all(color: c.hairline),
          ),
          child: SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              strokeCap: StrokeCap.round,
              color: c.accent,
              backgroundColor: c.accent.withValues(alpha: .12),
            ),
          ),
        ),
      ),
    );
  }
}

/// One placeholder of a given [height]: a shimmering bar when short, a card
/// with shimmering lines when taller.
class NLSkeletonBlock extends StatelessWidget {
  const NLSkeletonBlock(this.height, {super.key});

  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final base = c.isDark ? const Color(0xFF463E42) : c.segmentTrack;
    final light = c.isDark ? const Color(0xFF564C51) : c.surface;
    Widget bone(double? width, double h, {double radius = 6}) => Container(
      width: width,
      height: h,
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    Widget line(double factor, double h) => FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: factor,
      child: bone(null, h),
    );
    Widget shine(Widget child) => NewLookMetrics.reduceMotion(context)
        ? child
        : Shimmer.fromColors(
            baseColor: base,
            highlightColor: light,
            child: child,
          );
    if (height < 60) {
      return ExcludeSemantics(
        child: shine(bone(double.infinity, height, radius: 12)),
      );
    }
    final extra = ((height - 76) / 22).floor().clamp(0, 10);
    return ExcludeSemantics(
      child: Container(
        height: height,
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: 14,
          vertical: height < 80 ? 10 : 14,
        ),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.hairline.withValues(alpha: .8)),
        ),
        child: shine(
          Column(
            mainAxisAlignment: extra == 0
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  bone(36, 36, radius: 12),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        line(.55, 11),
                        const SizedBox(height: 8),
                        line(.8, 9),
                      ],
                    ),
                  ),
                ],
              ),
              for (var i = 0; i < extra; i++) ...[
                const SizedBox(height: 12),
                line(i == extra - 1 ? .6 : (i.isEven ? 1 : .9), 10),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Placeholders of the given [heights], one under the other.
class NLSkeletonBlocks extends StatelessWidget {
  const NLSkeletonBlocks(this.heights, {super.key, this.gap = 12});

  final List<double> heights;
  final double gap;

  @override
  Widget build(BuildContext context) => Semantics(
    label: Directionality.of(context) == TextDirection.rtl
        ? 'جارٍ التحميل'
        : 'Loading',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final h in heights)
          Padding(
            padding: EdgeInsets.only(bottom: gap),
            child: NLSkeletonBlock(h),
          ),
      ],
    ),
  );
}
