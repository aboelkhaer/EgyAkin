import 'package:egy_akin/app/shared/functions/count_line.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';

import '../../../../exports.dart';

/// Desktop groups list: a grid of group cards with the join action at the
/// bottom of each. The last cell shows a spinner while the next page loads.
class DesktopGroupsGrid extends StatelessWidget {
  const DesktopGroupsGrid({
    super.key,
    required this.groups,
    required this.isLoadingMore,
    required this.scrollController,
    required this.accentFor,
    required this.joinLabel,
    required this.canJoin,
    required this.onOpen,
    required this.onJoin,
  });

  final List<GroupModel> groups;
  final bool isLoadingMore;
  final ScrollController? scrollController;
  final Color Function(GroupModel group) accentFor;
  final String Function(GroupModel group) joinLabel;
  final bool Function(GroupModel group) canJoin;
  final ValueChanged<GroupModel> onOpen;
  final ValueChanged<GroupModel> onJoin;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return GridView.builder(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(0, 20, 0, 32),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 360,
        mainAxisExtent: 156,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: groups.length + (isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= groups.length) {
          return Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: t.primary,
              ),
            ),
          );
        }
        final group = groups[index];
        return _GroupCard(
          key: ValueKey('group-card-${group.id}'),
          group: group,
          accent: accentFor(group),
          joinLabel: joinLabel(group),
          canJoin: canJoin(group),
          onOpen: () => onOpen(group),
          onJoin: () => onJoin(group),
        );
      },
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({
    super.key,
    required this.group,
    required this.accent,
    required this.joinLabel,
    required this.canJoin,
    required this.onOpen,
    required this.onJoin,
  });

  final GroupModel group;
  final Color accent;
  final String joinLabel;
  final bool canJoin;
  final VoidCallback onOpen;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final image = group.groupImage?.trim() ?? '';
    final private = group.privacy == GroupStatus.private.name;
    final description = group.description?.trim() ?? '';
    return AppCard(
      onTap: onOpen,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                clipBehavior: Clip.antiAlias,
                child: image.isNotEmpty
                    ? CustomCachedNetworkImage(
                        imageUrl: image,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                      )
                    : Icon(Icons.groups_rounded, size: 22, color: accent),
              ),
              const SizedBox(width: AppSpace.md),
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
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Icon(
                          private
                              ? Icons.lock_rounded
                              : Icons.people_alt_outlined,
                          size: 13,
                          color: t.muted,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            membersCountLine(context, group.memberCount),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.caption.copyWith(color: t.muted),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Text(
              description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppText.secondary.copyWith(color: t.inkSoft),
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: canJoin
                ? AppButton(
                    key: ValueKey('group-join-${group.id}'),
                    label: joinLabel,
                    icon: Icons.person_add_alt_1_rounded,
                    size: AppButtonSize.small,
                    onPressed: onJoin,
                  )
                : AppStatusPill(label: joinLabel),
          ),
        ],
      ),
    );
  }
}
