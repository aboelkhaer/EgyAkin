import 'dart:math' as math;

import 'package:egy_akin/app/shared/functions/count_line.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/data/models/trending_topic_ui.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

/// The phone's Trending: the first topic large, the next two beside each
/// other, and the rest in a list.
class TrendingList extends StatelessWidget {
  const TrendingList({
    super.key,
    required this.topics,
    required this.onOpen,
    required this.controller,
    required this.padding,
    this.loadingMore = false,
  });

  final List<TrendingTopicUi> topics;
  final ValueChanged<String> onOpen;
  final ScrollController controller;
  final EdgeInsets padding;
  final bool loadingMore;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final most = topics.fold(1, (m, t) => math.max(m, t.postsCount));
    final podium = topics.skip(1).take(2).toList();
    final rest = topics.skip(3).toList();
    final head = <Widget>[
      HomeReveal(
        order: 0,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(4, 0, 4, 10),
          child: Text(
            context.tr('What doctors talk about this week'),
            style: context.nlType.label.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: c.muted,
            ),
          ),
        ),
      ),
      HomeReveal(
        order: 0,
        child: _TopTopic(
          topic: topics.first,
          onTap: () => onOpen(topics.first.tag),
        ),
      ),
      if (podium.isNotEmpty) ...[
        const SizedBox(height: 12),
        HomeReveal(
          order: 1,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                for (final topic in podium)
                  Expanded(
                    child: _PodiumTopic(
                      topic: topic,
                      share: topic.postsCount / most,
                      onTap: () => onOpen(topic.tag),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
      if (rest.isNotEmpty)
        HomeReveal(
          order: 2,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(4, 20, 4, 10),
            child: Row(
              children: [
                Icon(
                  Icons.trending_up_rounded,
                  // Up in Arabic too: turned round it points down.
                  textDirection: TextDirection.ltr,
                  size: 18,
                  color: c.accent,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.tr('More topics'),
                    style: context.nlType.label.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
    ];
    return HomeMotion(
      shown: true,
      child: ListView.builder(
        controller: controller,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: padding,
        itemCount: 1 + rest.length + (loadingMore ? 1 : 0),
        itemBuilder: (context, i) {
          if (i == 0) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: head,
            );
          }
          if (i > rest.length) {
            return const NLMoreLoading();
          }
          final topic = rest[i - 1];
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: HomeReveal(
              order: 2 + i,
              child: _TopicRow(
                topic: topic,
                share: topic.postsCount / most,
                onTap: () => onOpen(topic.tag),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TopTopic extends StatelessWidget {
  const _TopTopic({required this.topic, required this.onTap});

  final TrendingTopicUi topic;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final ink = c.onPrimary;
    final radius = BorderRadius.circular(22);
    Widget ring(double size) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ink.withValues(alpha: .1), width: 1.2),
      ),
    );
    return HomePress(
      scale: .98,
      child: DecoratedBox(
        key: ValueKey('trend-${topic.rank}'),
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: homeShadow(c, tint: c.primary),
        ),
        child: Semantics(
          button: true,
          child: Material(
            color: c.primary,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: Ink(
              decoration: BoxDecoration(gradient: c.primaryGradient),
              child: InkWell(
                onTap: onTap,
                child: Stack(
                  children: [
                    PositionedDirectional(end: -60, top: -70, child: ring(200)),
                    PositionedDirectional(end: -20, top: -30, child: ring(120)),
                    Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Align(
                                  alignment: AlignmentDirectional.centerStart,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: ink.withValues(alpha: .14),
                                      borderRadius: BorderRadius.circular(99),
                                      border: Border.all(
                                        color: ink.withValues(alpha: .18),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.local_fire_department_rounded,
                                          size: 15,
                                          color: ink,
                                        ),
                                        const SizedBox(width: 5),
                                        Flexible(
                                          child: Text(
                                            context.tr('Top topic'),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: type.label.copyWith(
                                              fontSize: 12,
                                              color: ink,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                width: 32,
                                height: 32,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: ink,
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '${topic.rank}',
                                  style: type.label.copyWith(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: c.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          NLOwnText(
                            topic.tag,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: type.heading2.copyWith(
                              fontSize: 24,
                              height: 1.2,
                              color: ink,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Icon(
                                Icons.forum_outlined,
                                size: 16,
                                color: ink.withValues(alpha: .85),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  postsCountLine(context, topic.postsCount),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: type.label.copyWith(
                                    fontSize: 13,
                                    color: ink,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                constraints: const BoxConstraints(
                                  maxWidth: 170,
                                ),
                                padding: const EdgeInsetsDirectional.fromSTEB(
                                  12,
                                  7,
                                  10,
                                  7,
                                ),
                                decoration: BoxDecoration(
                                  color: ink,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        context.tr('View posts'),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: type.label.copyWith(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: c.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 15,
                                      color: c.primary,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PodiumTopic extends StatelessWidget {
  const _PodiumTopic({
    required this.topic,
    required this.share,
    required this.onTap,
  });

  final TrendingTopicUi topic;
  final double share;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return _Card(
      rank: topic.rank,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _Rank(topic.rank, strong: true),
                const Spacer(),
                Icon(Icons.arrow_outward_rounded, size: 17, color: c.muted),
              ],
            ),
            const SizedBox(height: 12),
            NLOwnText(
              topic.tag,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: type.label.copyWith(
                fontSize: 15,
                height: 1.25,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
            const Spacer(),
            const SizedBox(height: 10),
            Text(
              postsCountLine(context, topic.postsCount),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: type.small.copyWith(fontSize: 12, color: c.muted),
            ),
            const SizedBox(height: 7),
            _Share(share),
          ],
        ),
      ),
    );
  }
}

class _TopicRow extends StatelessWidget {
  const _TopicRow({
    required this.topic,
    required this.share,
    required this.onTap,
  });

  final TrendingTopicUi topic;
  final double share;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return _Card(
      rank: topic.rank,
      radius: 16,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 12, 10, 12),
        child: Row(
          children: [
            _Rank(topic.rank),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: NLOwnText(
                          topic.tag,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.label.copyWith(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                            color: c.text,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 110),
                        child: Text(
                          postsCountLine(context, topic.postsCount),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.small.copyWith(
                            fontSize: 12,
                            color: c.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _Share(share),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right_rounded, size: 20, color: c.muted),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.rank,
    required this.onTap,
    required this.child,
    this.radius = 18,
  });

  final int rank;
  final VoidCallback onTap;
  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) => HomePress(
    key: ValueKey('trend-$rank'),
    scale: .97,
    child: Semantics(
      button: true,
      child: HomeSurface(
        radius: radius,
        child: InkWell(onTap: onTap, child: child),
      ),
    ),
  );
}

class _Rank extends StatelessWidget {
  const _Rank(this.rank, {this.strong = false});

  final int rank;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: strong
            ? c.accent.withValues(alpha: c.isDark ? .16 : .08)
            : _track(c),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Text(
        '$rank',
        style: context.nlType.label.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
          color: strong ? c.accent : (c.isDark ? c.text : c.primary),
        ),
      ),
    );
  }
}

Color _track(NewLookColors c) =>
    c.isDark ? c.text.withValues(alpha: .08) : c.segmentTrack;

/// How busy a topic is beside the busiest one.
class _Share extends StatelessWidget {
  const _Share(this.share);

  final double share;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return ExcludeSemantics(
      child: Container(
        height: 4,
        alignment: AlignmentDirectional.centerStart,
        decoration: BoxDecoration(
          color: _track(c),
          borderRadius: BorderRadius.circular(99),
        ),
        child: HomeEase(
          value: share.clamp(.06, 1).toDouble(),
          builder: (context, shown) => FractionallySizedBox(
            widthFactor: shown,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.isDark ? c.accent : null,
                gradient: c.isDark ? null : c.primaryGradient,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The shape of [TrendingList] while it loads.
class TrendingLoading extends StatelessWidget {
  const TrendingLoading({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: [
      NLSkeletonBlock(160),
      Row(
        spacing: 12,
        children: [
          Expanded(child: NLSkeletonBlock(130)),
          Expanded(child: NLSkeletonBlock(130)),
        ],
      ),
      SizedBox(height: 20),
      NLSkeleton(
        kind: NLSkeletonKind.rows,
        count: 6,
        padding: EdgeInsets.zero,
      ),
    ],
  );
}
