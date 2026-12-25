import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/community/data/models/trending_fake_data.dart';

import '../../../../../exports.dart';

/// Desktop-only Trending tab chrome. Same topics / open / refresh as phone.
class DesktopTrendingPanel extends StatelessWidget {
  const DesktopTrendingPanel({
    super.key,
    required this.topics,
    required this.isSeeMore,
    required this.scrollController,
    required this.chromeInset,
    required this.onOpen,
    required this.onRefresh,
  });

  final List<TrendingTopicUi> topics;
  final bool isSeeMore;
  final ScrollController scrollController;
  final double chromeInset;
  final ValueChanged<String> onOpen;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ColoredBox(
      color: t.page,
      child: RefreshIndicator(
        onRefresh: onRefresh,
        color: t.primary,
        edgeOffset: chromeInset,
        child: ListView(
          controller: scrollController,
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: EdgeInsets.fromLTRB(0, chromeInset + 4, 0, 32),
          children: [
            Text(
              context.tr(AppStrings.trending),
              style: AppText.cardTitle.copyWith(color: t.ink, fontSize: 18),
            ),
            const SizedBox(height: 4),
            Text(
              context.tr(AppStrings.searchPostsPeopleHashtags),
              style: AppText.secondary.copyWith(color: t.muted),
            ),
            const SizedBox(height: AppSpace.lg),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < topics.length; i++) ...[
                    if (i > 0) Divider(height: 1, color: t.divider),
                    _TrendRow(
                      topic: topics[i],
                      featured: i == 0,
                      onTap: () => onOpen(topics[i].searchQuery),
                    ),
                  ],
                ],
              ),
            ),
            if (isSeeMore) ...[
              const SizedBox(height: AppSpace.lg),
              Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: t.primary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TrendRow extends StatefulWidget {
  const _TrendRow({
    required this.topic,
    required this.featured,
    required this.onTap,
  });

  final TrendingTopicUi topic;
  final bool featured;
  final VoidCallback onTap;

  @override
  State<_TrendRow> createState() => _TrendRowState();
}

class _TrendRowState extends State<_TrendRow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final topic = widget.topic;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Material(
        color: _hover ? t.rowHover : Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                SizedBox(
                  width: 28,
                  child: Text(
                    '${topic.rank}',
                    textAlign: TextAlign.center,
                    style: AppText.table.copyWith(
                      color: widget.featured ? t.primaryText : t.muted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: topic.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(topic.icon, size: 18, color: topic.accent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: NLOwnText(
                              topic.tag,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.table.copyWith(
                                color: t.ink,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (widget.featured) ...[
                            const SizedBox(width: 8),
                            AppStatusPill(
                              label: context.tr(AppStrings.trending).toUpperCase(),
                              tone: AppStatusTone.primary,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${topic.postsCount} ${context.tr(AppStrings.posts)}',
                        style: AppText.caption.copyWith(color: t.muted),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: t.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
