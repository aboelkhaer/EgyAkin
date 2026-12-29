import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/functions/count_line.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';

/// Opens [child] (the group members page) as a wide dialog, with its own
/// messenger so messages show on the dialog and not behind it.
Future<void> showDesktopGroupMembers({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return showAppDialog<void>(
    context: context,
    width: 820,
    builder: (dialogContext) => SizedBox(
      height: 720,
      child: ScaffoldMessenger(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: builder(dialogContext),
        ),
      ),
    ),
  );
}

/// Desktop group members: pending invitations, then the members, as tables
/// in one scroll.
class DesktopGroupMembers extends StatelessWidget {
  const DesktopGroupMembers({
    super.key,
    required this.pending,
    this.invited,
    required this.members,
    required this.total,
    required this.ownerId,
    required this.currentDoctorId,
    required this.canModerate,
    required this.isLoading,
    required this.hasError,
    required this.hasMore,
    required this.isLoadingMore,
    required this.acceptingId,
    required this.decliningId,
    required this.removingId,
    required this.scrollController,
    required this.onRetry,
    required this.onLoadMore,
    required this.onOpen,
    required this.onRespond,
    required this.onRemove,
  });

  /// Doctors who asked to join.
  final List<DoctorModel> pending;

  /// The doctors invited by the owner, drawn between the two tables.
  final Widget? invited;
  final List<DoctorModel> members;
  final int total;
  final String ownerId;
  final String currentDoctorId;
  final bool canModerate;
  final bool isLoading;
  final bool hasError;
  final bool hasMore;
  final bool isLoadingMore;

  /// Doctor whose request is running, or null.
  final String? acceptingId;
  final String? decliningId;
  final String? removingId;
  final ScrollController? scrollController;
  final VoidCallback onRetry;
  final VoidCallback onLoadMore;
  final ValueChanged<DoctorModel> onOpen;
  final void Function(DoctorModel doctor, AcceptOrDeclineMemberInGroup status)
  onRespond;
  final ValueChanged<DoctorModel> onRemove;

  @override
  Widget build(BuildContext context) {
    final String subtitle;
    if (isLoading) {
      subtitle = context.tr(AppStrings.loadingMembers);
    } else if (hasError) {
      subtitle = '';
    } else {
      subtitle = [
        membersCountLine(context, total),
        if (pending.isNotEmpty)
          context
              .tr('{count} asked to join')
              .replaceAll('{count}', '${pending.length}'),
      ].join(' · ');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppOverlayHeader(
          title: context.tr(AppStrings.groupMembers),
          subtitle: subtitle,
        ),
        Expanded(child: _body(context)),
      ],
    );
  }

  Widget _body(BuildContext context) {
    if (isLoading) return const NLSkeleton(kind: NLSkeletonKind.people);
    if (hasError || (pending.isEmpty && members.isEmpty)) {
      return Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xl),
          child: AppEmptyState(
            message: context.tr(
              hasError ? AppStrings.couldntLoadMembers : AppStrings.noMembersYet,
            ),
            actionLabel: hasError ? context.tr(AppStrings.tryAgain) : null,
            onAction: onRetry,
          ),
        ),
      );
    }
    final t = context.tokens;
    final columns = [
      AppTableColumn(context.tr(AppStrings.doctorLabel), minWidth: 200),
      AppTableColumn(context.tr(AppStrings.roleLabel), width: 130),
      const AppTableColumn('', width: 290, alignEnd: true),
    ];
    Widget sectionLabel(String label, int count) => Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
      child: Text(
        '${context.tr(label)} · $count',
        style: AppText.secondary.copyWith(
          color: t.muted,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

    return SingleChildScrollView(
      controller: scrollController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (pending.isNotEmpty) ...[
            sectionLabel('Asked to join', pending.length),
            AppDataTable(
              semanticLabel: context.tr('Asked to join'),
              columns: columns,
              onRowTap: (i) => onOpen(pending[i]),
              rows: [for (final doctor in pending) _pendingRow(context, doctor)],
            ),
          ],
          ?invited,
          if (members.isNotEmpty) ...[
            sectionLabel(AppStrings.members, total),
            AppDataTable(
              semanticLabel: context.tr(AppStrings.members),
              columns: columns,
              onRowTap: (i) => onOpen(members[i]),
              rows: [for (final doctor in members) _memberRow(context, doctor)],
            ),
          ],
          if (hasMore || isLoadingMore)
            Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Center(
                child: AppButton.tinted(
                  key: const ValueKey('members-more'),
                  label: context.tr(AppStrings.seeMore),
                  icon: Icons.expand_more_rounded,
                  size: AppButtonSize.small,
                  isLoading: isLoadingMore,
                  onPressed: onLoadMore,
                ),
              ),
            )
          else
            const SizedBox(height: AppSpace.lg),
        ],
      ),
    );
  }

  List<Widget> _pendingRow(BuildContext context, DoctorModel doctor) {
    final id = doctor.id.toString();
    final busy = acceptingId == id || decliningId == id;
    return [
      AppDoctorName(doctor: doctor),
      AppStatusPill(
        label: context.tr('Asked to join'),
        tone: AppStatusTone.warning,
      ),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppButton.secondary(
            key: ValueKey('decline-$id'),
            label: context.tr(AppStrings.decline),
            icon: Icons.close_rounded,
            size: AppButtonSize.small,
            isLoading: decliningId == id,
            onPressed: busy
                ? null
                : () =>
                      onRespond(doctor, AcceptOrDeclineMemberInGroup.declined),
          ),
          const SizedBox(width: AppSpace.sm),
          AppButton.tinted(
            key: ValueKey('accept-$id'),
            label: context.tr(AppStrings.acceptLabel),
            icon: Icons.check_rounded,
            size: AppButtonSize.small,
            isLoading: acceptingId == id,
            onPressed: busy
                ? null
                : () =>
                      onRespond(doctor, AcceptOrDeclineMemberInGroup.accepted),
          ),
        ],
      ),
    ];
  }

  List<Widget> _memberRow(BuildContext context, DoctorModel doctor) {
    final id = doctor.id.toString();
    final isOwner = id == ownerId;
    final isSelf = id == currentDoctorId;
    final role = context.tr(
      isOwner ? AppStrings.ownerOfGroup : AppStrings.memberOfGroup,
    );
    return [
      AppDoctorName(doctor: doctor),
      AppStatusPill(
        label: isSelf
            ? '$role ${context.tr(AppStrings.youInParentheses)}'
            : role,
        tone: isOwner ? AppStatusTone.primary : AppStatusTone.neutral,
      ),
      if (canModerate && !isSelf && !isOwner)
        AppButton(
          key: ValueKey('remove-$id'),
          label: context.tr(AppStrings.remove),
          icon: Icons.person_remove_outlined,
          variant: AppButtonVariant.danger,
          size: AppButtonSize.small,
          isLoading: removingId == id,
          onPressed: () => onRemove(doctor),
        )
      else
        const SizedBox.shrink(),
    ];
  }
}
