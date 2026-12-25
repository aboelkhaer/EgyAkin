import 'package:egy_akin/app/shared/functions/count_line.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';

import '../../../../../exports.dart';

/// Desktop-only Groups tab chrome. Same open / join / see-all as phone.
class DesktopGroupsPanel extends StatelessWidget {
  const DesktopGroupsPanel({
    super.key,
    required this.chromeInset,
    required this.isRefreshing,
    required this.onRefresh,
    required this.onCreate,
    required this.onSeeYourGroups,
    required this.onSeeDiscover,
    required this.onOpenGroup,
    required this.canJoin,
    required this.onJoin,
    required this.accentFor,
    required this.myGroupsBuilder,
    required this.discoverBuilder,
  });

  final double chromeInset;
  final bool isRefreshing;
  final Future<void> Function() onRefresh;
  final VoidCallback onCreate;
  final VoidCallback onSeeYourGroups;
  final VoidCallback onSeeDiscover;
  final ValueChanged<GroupModel> onOpenGroup;
  final bool Function(GroupModel) canJoin;
  final ValueChanged<GroupModel> onJoin;
  final Color Function(GroupModel) accentFor;
  final Widget Function(BuildContext context) myGroupsBuilder;
  final Widget Function(BuildContext context) discoverBuilder;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ColoredBox(
      color: t.page,
      child: RefreshIndicator(
        color: t.primary,
        edgeOffset: chromeInset,
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: EdgeInsets.fromLTRB(0, chromeInset + 4, 0, 32),
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AppButton(
                key: const ValueKey('groups-tab-create'),
                label: context.tr(AppStrings.createGroup),
                icon: Icons.add_rounded,
                size: AppButtonSize.small,
                onPressed: onCreate,
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            _SectionTitle(
              title: context.tr(AppStrings.yourGroups),
              action: context.tr(AppStrings.seeAllLower),
              onAction: onSeeYourGroups,
            ),
            const SizedBox(height: AppSpace.md),
            if (isRefreshing)
              const _LoadingBlock()
            else
              myGroupsBuilder(context),
            const SizedBox(height: AppSpace.xl),
            _SectionTitle(
              title: context.tr(AppStrings.discoverGroups),
              action: context.tr(AppStrings.seeAllLower),
              onAction: onSeeDiscover,
            ),
            const SizedBox(height: AppSpace.md),
            if (isRefreshing)
              const _LoadingBlock()
            else
              discoverBuilder(context),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({
    required this.title,
    required this.action,
    required this.onAction,
  });

  final String title;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: AppText.cardTitle.copyWith(color: t.ink, fontSize: 16),
          ),
        ),
        AppLink(
          label: action,
          icon: Icons.arrow_forward_rounded,
          onTap: onAction,
        ),
      ],
    );
  }
}

class _LoadingBlock extends StatelessWidget {
  const _LoadingBlock();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 28),
      child: Center(
        child: SizedBox.square(
          dimension: 22,
          child: CircularProgressIndicator(strokeWidth: 2.4),
        ),
      ),
    );
  }
}

/// Empty state for “Your groups” on desktop.
class DesktopYourGroupsEmpty extends StatelessWidget {
  const DesktopYourGroupsEmpty({super.key, required this.onBrowse});

  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      child: Column(
        children: [
          Icon(Icons.groups_outlined, size: 28, color: t.muted),
          const SizedBox(height: 10),
          Text(
            context.tr(AppStrings.joinGroupToSeeHere),
            textAlign: TextAlign.center,
            style: AppText.secondary.copyWith(color: t.muted),
          ),
          const SizedBox(height: 12),
          AppButton.secondary(
            label: context.tr(AppStrings.browse),
            icon: Icons.travel_explore_rounded,
            onPressed: onBrowse,
          ),
        ],
      ),
    );
  }
}

/// Horizontal / wrap grid of the user’s groups.
class DesktopYourGroupsGrid extends StatelessWidget {
  const DesktopYourGroupsGrid({
    super.key,
    required this.groups,
    required this.onOpen,
  });

  final List<GroupModel> groups;
  final ValueChanged<GroupModel> onOpen;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cols = width >= 560 ? 3 : 2;
        final gap = AppSpace.md;
        final cardW = (width - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final group in groups)
              SizedBox(
                width: cardW,
                child: _YourGroupCard(
                  group: group,
                  onTap: () => onOpen(group),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _YourGroupCard extends StatefulWidget {
  const _YourGroupCard({required this.group, required this.onTap});

  final GroupModel group;
  final VoidCallback onTap;

  @override
  State<_YourGroupCard> createState() => _YourGroupCardState();
}

class _YourGroupCardState extends State<_YourGroupCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final group = widget.group;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AppCard(
        onTap: widget.onTap,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            _Avatar(group: group, accent: t.primary, size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    group.name ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.table.copyWith(
                      color: t.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    membersCountLine(context, group.memberCount),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(
                      color: _hover ? t.inkSoft : t.muted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Discover list for desktop.
class DesktopDiscoverGroupsList extends StatelessWidget {
  const DesktopDiscoverGroupsList({
    super.key,
    required this.groups,
    required this.accentFor,
    required this.canJoin,
    required this.onOpen,
    required this.onJoin,
  });

  final List<GroupModel> groups;
  final Color Function(GroupModel) accentFor;
  final bool Function(GroupModel) canJoin;
  final ValueChanged<GroupModel> onOpen;
  final ValueChanged<GroupModel> onJoin;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    if (groups.isEmpty) {
      return AppEmptyState(
        message: context.tr('No groups to discover yet'),
      );
    }
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < groups.length; i++) ...[
            if (i > 0) Divider(height: 1, color: t.divider),
            _DiscoverRow(
              group: groups[i],
              accent: accentFor(groups[i]),
              canJoin: canJoin(groups[i]),
              onOpen: () => onOpen(groups[i]),
              onJoin: () => onJoin(groups[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _DiscoverRow extends StatefulWidget {
  const _DiscoverRow({
    required this.group,
    required this.accent,
    required this.canJoin,
    required this.onOpen,
    required this.onJoin,
  });

  final GroupModel group;
  final Color accent;
  final bool canJoin;
  final VoidCallback onOpen;
  final VoidCallback onJoin;

  @override
  State<_DiscoverRow> createState() => _DiscoverRowState();
}

class _DiscoverRowState extends State<_DiscoverRow> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final group = widget.group;
    final statusLabel =
translateGroupStatus(
      group.userStatus.toString(),
      context,
      private: group.privacy == GroupStatus.private.name,
    );
    final subtitleParts = <String>[
      membersCountLine(context, group.memberCount),
      if ((group.description ?? '').trim().isNotEmpty)
        group.description!.trim(),
    ];

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Material(
        color: _hover ? t.rowHover : Colors.transparent,
        child: InkWell(
          onTap: widget.onOpen,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                _Avatar(group: group, accent: widget.accent, size: 44),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.name ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.table.copyWith(
                          color: t.ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitleParts.join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(color: t.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                if (widget.canJoin)
                  AppButton(
                    label: statusLabel,
                    icon: Icons.group_add_outlined,
                    size: AppButtonSize.small,
                    onPressed: widget.onJoin,
                  )
                else
                  AppStatusPill(
                    label: statusLabel,
                    tone: AppStatusTone.neutral,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.group,
    required this.accent,
    required this.size,
  });

  final GroupModel group;
  final Color accent;
  final double size;

  @override
  Widget build(BuildContext context) {
    final imageUrl = group.groupImage;
    final hasImage = imageUrl != null && imageUrl.trim().isNotEmpty;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: hasImage
          ? CachedNetworkImage(
              memCacheWidth: CustomCachedNetworkImage.sharedMemCacheWidth(context, layoutWidth: size * 2),
              imageUrl: imageUrl,
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Icon(
                Icons.groups_rounded,
                size: size * 0.42,
                color: accent,
              ),
            )
          : Icon(
              Icons.groups_rounded,
              size: size * 0.42,
              color: accent,
            ),
    );
  }
}
