import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_actions.dart';
import 'package:egy_akin/features/patient_comments/presentation/widgets/patient_comment_card.dart';

/// Desktop comments page: one card with the discussion and, always in view
/// under it, the comment field.
class DesktopPatientComments extends StatelessWidget {
  const DesktopPatientComments({
    super.key,
    required this.patientName,
    required this.currentDoctorModel,
    required this.currentDoctorRole,
    required this.scrollController,
    required this.composer,
    required this.onBack,
    required this.onOpenPatient,
    required this.onOpenDoctor,
    required this.onDelete,
    required this.onRetry,
  });

  final String patientName;
  final DoctorModel currentDoctorModel;
  final String currentDoctorRole;
  final ScrollController scrollController;
  final Widget composer;
  final VoidCallback onBack;
  final VoidCallback onOpenPatient;
  final ValueChanged<CommentModel> onOpenDoctor;
  final ValueChanged<CommentModel> onDelete;
  final VoidCallback onRetry;

  static const double maxWidth = 860;

  @override
  Widget build(BuildContext context) {
    return AppPageBody(
      title: context.tr(AppStrings.comments),
      subtitle: Align(
        alignment: AlignmentDirectional.centerStart,
        heightFactor: 1,
        child: AppLink(
          icon: Icons.folder_open_rounded,
          label: patientName.isEmpty ? context.tr('Patient file') : patientName,
          onTap: onOpenPatient,
        ),
      ),
      maxWidth: maxWidth,
      scrolls: false,
      breadcrumbs: [
        AppBreadcrumb(context.tr(AppStrings.back), onTap: onBack),
        AppBreadcrumb(context.tr(AppStrings.comments)),
      ],
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.xl),
          child: AppCard(
            padding: EdgeInsets.zero,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BlocBuilder<PatientCommentsCubit, PatientCommentsState>(
                    builder: _header,
                  ),
                  Flexible(
                    child:
                        BlocBuilder<PatientCommentsCubit, PatientCommentsState>(
                          builder: _list,
                        ),
                  ),
                  composer,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, PatientCommentsState state) {
    final count = state.maybeWhen(
      loaded: (comments, _, __, ___, ____) => comments.length,
      orElse: () => 0,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              context.tr(AppStrings.comments),
              style: AppText.cardTitle.copyWith(color: context.tokens.ink),
            ),
          ),
          if (count > 0)
            AppStatusPill(
              label:
                  context.trCount('{n} comments', count),
              tone: AppStatusTone.info,
            ),
        ],
      ),
    );
  }

  Widget _list(BuildContext context, PatientCommentsState state) {
    return state.maybeWhen(
      orElse: () => const NLSkeleton(
        kind: NLSkeletonKind.people,
        count: 4,
        padding: EdgeInsets.all(AppSpace.lg),
        framed: false,
      ),
      error: (message) => AppEmptyState(
        message: message,
        actionLabel: context.tr(AppStrings.tryAgain),
        onAction: onRetry,
      ),
      loaded: (comments, _, __, ___, ____) => PermissionGuard(
        permission: AppPermissions.viewPatientComments,
        fallback: AppEmptyState(
          message: context.tr(
            AppStrings.youDontHavePermissionToViewPatientComments,
          ),
        ),
        child: comments.isEmpty
            ? AppEmptyState(
                message: context.tr(
                  AppStrings.shareClinicalNotesAndCollaborate,
                ),
              )
            : ListView.builder(
                controller: scrollController,
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: comments.length,
                itemBuilder: (context, index) => _row(context, comments[index]),
              ),
      ),
    );
  }

  Widget _row(BuildContext context, CommentModel comment) {
    final t = context.tokens;
    final content = comment.content ?? '';
    final isMine =
        comment.doctor?.id?.toString() == currentDoctorModel.id.toString();
    final name = doctorDisplayName(comment.doctor);
    final when = desktopTimeAgo(context, comment.updatedAt);
    return Container(
      key: ValueKey('comment-${comment.id}'),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: isMine ? t.primarySoft.withValues(alpha: 0.4) : null,
        border: Border(top: BorderSide(color: t.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            customBorder: const CircleBorder(),
            onTap: () => onOpenDoctor(comment),
            child: DoctorCircleAvatar(
              doctor: comment.doctor,
              primary: t.primary,
              size: 36,
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    InkWell(
                      onTap: () => onOpenDoctor(comment),
                      child: Text(
                        isMine
                            ? '$name ${context.tr(AppStrings.youInParentheses)}'
                            : name,
                        style: AppText.table.copyWith(
                          color: isMine ? t.primaryText : t.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (when.isNotEmpty)
                      Text(
                        ' · $when',
                        style: AppText.caption.copyWith(color: t.muted),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                SizedBox(
                  width: double.infinity,
                  child: SelectableText(
                    content,
                    textDirection: PatientCommentCard.directionOf(content),
                    style: AppText.body.copyWith(color: t.ink),
                  ),
                ),
              ],
            ),
          ),
          if (PatientCommentCard.canManage(
            comment,
            currentDoctorModel: currentDoctorModel,
            currentDoctorRole: currentDoctorRole,
          ))
            Builder(
              builder: (anchor) => AppIconButton(
                icon: Icons.more_horiz_rounded,
                tooltip: context.tr(AppStrings.moreOptions),
                onPressed: () async {
                  final action = await showAppMenu<String>(
                    context: anchor,
                    anchor: anchor,
                    items: [
                      AppMenuItem(
                        value: 'delete',
                        label: context.tr(AppStrings.delete),
                        icon: Icons.delete_outline_rounded,
                        destructive: true,
                      ),
                    ],
                  );
                  if (action == 'delete') onDelete(comment);
                },
              ),
            ),
        ],
      ),
    );
  }
}
