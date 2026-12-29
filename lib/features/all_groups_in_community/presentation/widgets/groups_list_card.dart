import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart'
    show homeShadow;
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/functions/count_line.dart';

import '../../../../exports.dart';

class GroupsListCard extends StatelessWidget {
  final GroupModel group;
  final bool isDark;
  final Color primary;
  final Color accent;
  final VoidCallback onTap;
  final Widget? trailing;

  /// Who invited, on an invitation.
  final String? note;

  /// Under the group's name, for actions too wide to stand beside it.
  final Widget? actions;

  const GroupsListCard({
    super.key,
    required this.group,
    required this.isDark,
    required this.primary,
    required this.accent,
    required this.onTap,
    this.trailing,
    this.note,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final c = isDark ? NewLookColors.dark : NewLookColors.light;
    final type = context.nlType;
    final muted = c.muted;
    final imageUrl = group.groupImage;
    final hasImage = imageUrl != null && imageUrl.trim().isNotEmpty;
    final private = group.privacy == GroupStatus.private.name;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: homeShadow(c),
      ),
      child: Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: EdgeInsetsDirectional.fromSTEB(12.w, 12.h, 10.w, 12.h),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: c.hairline.withValues(alpha: .8)),
          ),
          child: Row(
            children: [
              Container(
                width: 46.r,
                height: 46.r,
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(14.r),
                ),
                clipBehavior: Clip.antiAlias,
                child: hasImage
                    ? CustomCachedNetworkImage(
                        imageUrl: imageUrl,
                        width: 46.r,
                        height: 46.r,
                        fit: BoxFit.cover,
                      )
                    : Icon(
                        Icons.groups_rounded,
                        size: 20.sp,
                        color: accent,
                      ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.label.copyWith(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: c.text,
                        height: 1.25,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(
                          private
                              ? Icons.lock_rounded
                              : Icons.people_alt_outlined,
                          size: 11.sp,
                          color: muted,
                        ),
                        SizedBox(width: 4.w),
                        Flexible(
                          child: Text(
                            membersCountLine(context, group.memberCount),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: type.small.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              height: 1.3,
                              color: muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (note case final note? when note.isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      Text(
                        note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: type.small.copyWith(fontSize: 12.5, color: muted),
                      ),
                    ],
                    ?actions,
                  ],
                ),
              ),
              if (trailing != null) ...[
                SizedBox(width: 8.w),
                trailing!,
              ],
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class GroupsJoinChip extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final String label;
  final bool enabled;
  final VoidCallback? onTap;

  const GroupsJoinChip({
    super.key,
    required this.isDark,
    required this.primary,
    required this.label,
    required this.enabled,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = isDark ? NewLookColors.dark : NewLookColors.light;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(20.r),
        child: Ink(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
          decoration: BoxDecoration(
            color: enabled ? primary : c.segmentTrack,
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                enabled
                    ? Icons.person_add_alt_1_rounded
                    : Icons.check_rounded,
                size: 12.sp,
                color: enabled
                    ? Colors.white
                    : c.muted,
              ),
              SizedBox(width: 3.w),
              Text(
                label,
                style: context.nlType.label.copyWith(
                  fontSize: 12,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                  color: enabled
                      ? Colors.white
                      : c.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GroupsListLoading extends StatelessWidget {
  final bool isDark;
  final int count;

  const GroupsListLoading({
    super.key,
    required this.isDark,
    this.count = 6,
  });

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: EdgeInsets.zero,
    children: [
      NLSkeleton(kind: NLSkeletonKind.rows, count: count, isDark: isDark),
    ],
  );
}
