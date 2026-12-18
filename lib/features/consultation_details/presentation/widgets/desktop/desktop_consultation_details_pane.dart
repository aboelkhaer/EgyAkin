import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_actions.dart';

import '../../../../../exports.dart';

/// Replies the phone hides: doctors invited to the consultation who have not
/// answered yet come back with this text.
const String _noReplyPlaceholder = 'No reply available remove this';

/// Right pane of the desktop consultations page (≥ 900px): a header with the
/// patient, status and actions, the request text with the invited doctors,
/// the replies and the reply box. The details screen owns the cubit and the
/// actions; this widget only lays them out.
class DesktopConsultationDetailsPane extends StatelessWidget {
  const DesktopConsultationDetailsPane({
    super.key,
    required this.details,
    required this.patientName,
    required this.currentDoctorId,
    required this.canManageLock,
    required this.showAddDoctors,
    required this.isLocking,
    required this.isSending,
    required this.replyController,
    required this.onReplyChanged,
    required this.onSend,
    required this.onToggleLock,
    required this.onAddDoctors,
    required this.onClose,
    required this.onOpenPatient,
    required this.onOutcome,
    required this.onAddComment,
    required this.onDoctorTap,
  });

  final GetConsultationDetailsModelResponse details;
  final String patientName;
  final String currentDoctorId;
  final bool canManageLock;

  /// Same rule as the phone's Doctors button: hidden while locked.
  final bool showAddDoctors;
  final bool isLocking;
  final bool isSending;
  final TextEditingController replyController;
  final ValueChanged<String> onReplyChanged;
  final VoidCallback onSend;
  final VoidCallback onToggleLock;
  final VoidCallback onAddDoctors;
  final VoidCallback onClose;

  /// `null` when the consultation has no patient attached.
  final VoidCallback? onOpenPatient;
  final VoidCallback? onOutcome;
  final VoidCallback? onAddComment;
  final ValueChanged<DoctorsConsultationDetailsModelResponse> onDoctorTap;

  bool get _isOpen => details.isOpen ?? true;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final doctors = details.consultationDoctors ?? const [];
    final replies = doctors
        .where((d) => d.reply != null && d.reply != _noReplyPlaceholder)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _header(context),
        Divider(height: 1, color: t.divider),
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              _request(context, doctors),
              Divider(height: 1, color: t.divider),
              _replies(context, replies),
            ],
          ),
        ),
        if (_isOpen) _composer(context),
      ],
    );
  }

  Widget _header(BuildContext context) {
    final t = context.tokens;
    final time = desktopTimeAgo(context, details.createdAt);
    final owner = [
      details.doctorFirstName,
      details.doctorLastName,
    ].map((v) => (v ?? '').trim()).where((v) => v.isNotEmpty).join(' ');
    final name = patientName.trim().isNotEmpty
        ? patientName.trim()
        : (details.patientName ?? '').trim();
    final hospital = (details.patientModel?.hospital ?? '').trim();
    final asked = [
      if (owner.isNotEmpty) '${context.tr(AppStrings.askedBy)} Dr. $owner',
      if (hospital.isNotEmpty) hospital,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 12, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [
                    context.tr(AppStrings.consultationRequest),
                    if (time.isNotEmpty) time,
                  ].join(' · '),
                  style: AppText.caption.copyWith(color: t.muted),
                ),
                const SizedBox(height: 2),
                if (onOpenPatient != null && name.isNotEmpty)
                  AppLink(
                    label: name,
                    onTap: onOpenPatient,
                    style: AppText.cardTitle.copyWith(color: t.primaryText),
                  )
                else
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.cardTitle.copyWith(color: t.ink),
                  ),
                if (asked.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    asked,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.secondary.copyWith(color: t.muted),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Flexible(
            child: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpace.sm,
              runSpacing: AppSpace.sm,
              children: [
                AppStatusPill(
                  label: context.tr(
                    _isOpen ? AppStrings.open : AppStrings.closed,
                  ),
                  tone: _isOpen ? AppStatusTone.success : AppStatusTone.neutral,
                ),
                if (canManageLock)
                  AppButton.secondary(
                    key: const ValueKey('consultation-lock'),
                    label: context.tr(
                      _isOpen
                          ? AppStrings.lockConsultation
                          : AppStrings.unlockConsultation,
                    ),
                    icon: _isOpen
                        ? Icons.lock_outline_rounded
                        : Icons.lock_open_rounded,
                    size: AppButtonSize.small,
                    isLoading: isLocking,
                    onPressed: isLocking ? null : onToggleLock,
                  ),
                if (onOpenPatient != null)
                  AppButton.tinted(
                    label: context.tr(AppStrings.openPatient),
                    size: AppButtonSize.small,
                    onPressed: onOpenPatient,
                  ),
                if (showAddDoctors)
                  AppButton.secondary(
                    label: context.tr(AppStrings.addDoctors),
                    icon: Icons.person_add_alt_1_outlined,
                    size: AppButtonSize.small,
                    onPressed: onAddDoctors,
                  ),
                AppIconButton(
                  icon: Icons.close_rounded,
                  tooltip: context.tr(AppStrings.close),
                  onPressed: onClose,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _request(
    BuildContext context,
    List<DoctorsConsultationDetailsModelResponse> doctors,
  ) {
    final t = context.tokens;
    const shown = 6;
    final names = [
      for (final d in doctors)
        doctorName(
          firstName: d.doctorFirstName ?? '',
          lastName: d.doctorLastName ?? '',
          role: d.isVerified.toString(),
        ),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectableText(
            (details.consultMessage ?? '').trim(),
            style: AppText.body.copyWith(color: t.ink),
          ),
          if (names.isNotEmpty) ...[
            const SizedBox(height: AppSpace.md),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${context.tr(AppStrings.doctors)}:',
                  style: AppText.caption.copyWith(color: t.muted),
                ),
                for (final n in names.take(shown)) _Tag(label: n),
                if (names.length > shown)
                  _Tag(label: '+${names.length - shown}'),
              ],
            ),
          ],
          if (onOutcome != null || onAddComment != null) ...[
            const SizedBox(height: AppSpace.md),
            Wrap(
              spacing: AppSpace.lg,
              children: [
                if (onOutcome != null)
                  AppLink(
                    label: context.tr(AppStrings.outcome),
                    onTap: onOutcome,
                  ),
                if (onAddComment != null)
                  AppLink(
                    label: context.tr(AppStrings.addComment),
                    onTap: onAddComment,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _replies(
    BuildContext context,
    List<DoctorsConsultationDetailsModelResponse> replies,
  ) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${replies.length} ${context.tr(AppStrings.replies)}'.toUpperCase(),
            style: AppText.caption.copyWith(
              color: t.muted,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: AppSpace.md),
          if (replies.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.lg),
              child: Text(
                context.tr(AppStrings.noRepliesYet),
                style: AppText.secondary.copyWith(color: t.muted),
              ),
            )
          else
            for (final r in replies)
              _ReplyRow(
                reply: r,
                isMine: r.doctorId?.toString() == currentDoctorId,
                onDoctorTap: () => onDoctorTap(r),
              ),
        ],
      ),
    );
  }

  Widget _composer(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: t.divider)),
      ),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: replyController,
        builder: (context, value, _) {
          final hasText = value.text.trim().isNotEmpty;
          return Row(
            children: [
              Expanded(
                child: TextField(
                  key: const ValueKey('consultation-reply-field'),
                  controller: replyController,
                  enabled: !isSending,
                  minLines: 1,
                  maxLines: 4,
                  onChanged: onReplyChanged,
                  style: AppText.table.copyWith(color: t.ink),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: context.tr(AppStrings.writeYourReply),
                    hintStyle: AppText.table.copyWith(color: t.muted),
                    filled: true,
                    fillColor: t.surface,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      borderSide: BorderSide(color: t.inputBorder),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      borderSide: BorderSide(color: t.inputBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      borderSide: BorderSide(color: t.primary),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.md),
              AppButton(
                label: context.tr(AppStrings.send),
                isLoading: isSending,
                onPressed: hasText && !isSending ? onSend : null,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: t.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        label,
        style: AppText.caption.copyWith(
          color: t.inkSoft,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ReplyRow extends StatelessWidget {
  const _ReplyRow({
    required this.reply,
    required this.isMine,
    required this.onDoctorTap,
  });

  final DoctorsConsultationDetailsModelResponse reply;
  final bool isMine;
  final VoidCallback onDoctorTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final name = doctorName(
      firstName: reply.doctorFirstName ?? '',
      lastName: reply.doctorLastName ?? '',
      role: reply.isVerified.toString(),
    );
    final time = desktopTimeAgo(
      context,
      (reply.updatedAt?.trim().isNotEmpty ?? false)
          ? reply.updatedAt
          : reply.createdAt,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: onDoctorTap,
              child: AppInitialsAvatar(
                name: '${reply.doctorFirstName ?? ''} ${reply.doctorLastName ?? ''}'
                    .trim(),
                size: 34,
              ),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  children: [
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: onDoctorTap,
                        child: Text(
                          name,
                          style: AppText.table.copyWith(
                            color: isMine ? t.successText : t.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    if (reply.isVerified == true) const VerificationIcon(),
                    if (time.isNotEmpty)
                      Text(
                        time,
                        style: AppText.caption.copyWith(color: t.muted),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                SelectableText(
                  (reply.reply ?? '').toString(),
                  style: AppText.table.copyWith(color: t.inkSoft),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
