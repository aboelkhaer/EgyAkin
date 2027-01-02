import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/theme/new_look/widgets/nl_menu.dart';
import 'package:egy_akin/app/theme/new_look/widgets/nl_own_text.dart';
import 'package:egy_akin/app/theme/new_look/widgets/nl_page.dart';
import 'package:egy_akin/features/consultation/data/models/asked_doctor.dart';
import 'package:egy_akin/features/consultation/presentation/widgets/asked_doctors.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_actions.dart';

import '../../../../../exports.dart';
import '../consultation_file_notice.dart';
import '../consultation_patient_facts.dart';

/// Replies the phone hides: doctors invited to the consultation who have not
/// answered yet come back with this text.
const String _noReplyPlaceholder = 'No reply available remove this';

/// A consultation on desktop, the same in the pane beside the list and as a
/// page of its own (from a notification or a patient, [asPage]): a header in
/// one line with the rest of the actions under three dots, then the question
/// with the patient's numbers and the asked doctors, and beside it the
/// replies with the reply box. Under [twoColumnsFrom] the two stand one above
/// the other. The details screen owns the cubit and the actions; this widget
/// only lays them out.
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
    this.onAskedDoctorTap,
    this.isReplySent = false,
    this.asPage = false,
  });

  /// Page around the content instead of the pane beside the list.
  final bool asPage;

  /// Narrowest content width that puts the request beside the replies.
  static const double twoColumnsFrom = 700;

  /// Narrowest header that also shows the Doctors button; under it the
  /// button is in the menu.
  static const double _roomyHeader = 640;

  final GetConsultationDetailsModelResponse details;
  final String patientName;
  final String currentDoctorId;

  /// The doctor who asked: closes and reopens, and adds doctors.
  final bool canManageLock;

  /// Same rule as the phone's Doctors button: hidden while closed.
  final bool showAddDoctors;
  final bool isLocking;
  final bool isSending;

  /// The last reply is in: says so above the reply box.
  final bool isReplySent;
  final TextEditingController replyController;
  final ValueChanged<String> onReplyChanged;
  final VoidCallback onSend;
  final VoidCallback onToggleLock;
  final VoidCallback onAddDoctors;
  final VoidCallback onClose;

  /// `null` when the consultation has no patient attached.
  final VoidCallback? onOpenPatient;

  /// `null` also while the case has no outcome.
  final VoidCallback? onOutcome;
  final VoidCallback? onAddComment;
  final ValueChanged<DoctorsConsultationDetailsModelResponse> onDoctorTap;
  final ValueChanged<AskedDoctor>? onAskedDoctorTap;

  bool get _isOpen => details.isOpen ?? true;

  /// Only the doctors in the consultation answer; the server says who.
  bool get _canReply => _isOpen && (details.canReply ?? true);

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final replies = (details.consultationDoctors ?? const [])
        .where((d) => d.reply != null && d.reply != _noReplyPlaceholder)
        .toList();
    if (!asPage) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _header(context),
          Divider(height: 1, color: t.divider),
          Expanded(
            child: _content(
              context,
              replies,
              between: VerticalDivider(width: 1, color: t.divider),
              frame: (child, _) => child,
            ),
          ),
        ],
      );
    }
    return ColoredBox(
      color: t.page,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          NLDesktopPageHeader.gutter,
          24,
          NLDesktopPageHeader.gutter,
          24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _header(context),
            const SizedBox(height: AppSpace.lg),
            Expanded(
              child: _content(
                context,
                replies,
                between: const SizedBox(width: 20),
                frame: (child, key) =>
                    AppCard(key: key, padding: EdgeInsets.zero, child: child),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The question beside the replies where there is room, else above them.
  Widget _content(
    BuildContext context,
    List<DoctorsConsultationDetailsModelResponse> replies, {
    required Widget between,
    required Widget Function(Widget child, Key key) frame,
  }) {
    final t = context.tokens;
    return LayoutBuilder(
      builder: (context, constraints) {
        final beside = constraints.maxWidth >= twoColumnsFrom;
        final conversation = frame(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    if (!beside) ...[
                      _request(context),
                      Divider(height: 1, color: t.divider),
                    ],
                    _replies(context, replies),
                  ],
                ),
              ),
              if (_canReply) _composer(context),
            ],
          ),
          const ValueKey('consultation-replies-card'),
        );
        if (!beside) return conversation;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: (constraints.maxWidth * 0.44).clamp(300, 440).toDouble(),
              child: Align(
                alignment: Alignment.topCenter,
                child: frame(
                  SingleChildScrollView(child: _request(context)),
                  const ValueKey('consultation-request-card'),
                ),
              ),
            ),
            between,
            Expanded(child: conversation),
          ],
        );
      },
    );
  }

  /// "Add doctors" for the doctor who asked, "Doctors (3)" for the asked
  /// one, who can only look.
  String _doctorsLabel(BuildContext context) {
    if (canManageLock) return context.tr(AppStrings.addDoctors);
    final n = (details.asked ?? const []).where((d) => !d.isRemoved).length;
    return n == 0
        ? context.tr(AppStrings.doctors)
        : context.tr('Doctors ({n})').replaceAll('{n}', '$n');
  }

  IconData get _doctorsIcon => canManageLock
      ? Icons.person_add_alt_1_outlined
      : Icons.group_outlined;

  Widget _header(BuildContext context) {
    final t = context.tokens;
    final time = desktopTimeAgo(context, details.createdAt);
    final owner = [
      details.doctorFirstName,
      details.doctorLastName,
    ].map((v) => (v ?? '').trim()).where((v) => v.isNotEmpty).join(' ');
    final name = patientName.trim().isNotEmpty
        ? patientName.trim()
        : (details.patientName ?? details.patientModel?.name ?? '').trim();
    final hospital = (details.patientModel?.hospital ?? '').trim();
    final asked = [
      if (owner.isNotEmpty)
        '${context.tr(AppStrings.askedBy)} ${context.tr('Dr.')} ${context.nameInLine(owner)}',
      if (hospital.isNotEmpty) hospital,
      if (time.isNotEmpty) time,
    ].join(' · ');
    return Padding(
      padding: asPage
          ? EdgeInsets.zero
          : const EdgeInsetsDirectional.fromSTEB(20, 14, 8, 14),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final roomy = constraints.maxWidth >= _roomyHeader;
          final menu = [
            if (showAddDoctors && !roomy)
              NLMenuItem(
                key: const ValueKey('consultation-doctors'),
                icon: _doctorsIcon,
                label: _doctorsLabel(context),
                onTap: onAddDoctors,
              ),
            if (canManageLock)
              NLMenuItem(
                key: const ValueKey('consultation-lock'),
                icon: _isOpen
                    ? Icons.lock_outline_rounded
                    : Icons.lock_open_rounded,
                label: context.tr(_isOpen ? 'Close consultation' : 'Reopen'),
                onTap: onToggleLock,
              ),
          ];
          return Row(
            children: [
              if (asPage && !PageTrail.isShown(context)) ...[
                NLDesktopBackButton(
                  key: const ValueKey('consultation-back'),
                  onPressed: onClose,
                ),
                const SizedBox(width: AppSpace.lg),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            name.isEmpty
                                ? context.tr(AppStrings.consultationRequest)
                                : context.nameInLine(name),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style:
                                (asPage ? AppText.pageTitle : AppText.cardTitle)
                                    .copyWith(color: t.ink),
                          ),
                        ),
                        const SizedBox(width: AppSpace.sm),
                        AppStatusPill(
                          label: consultationStateText(
                            context,
                            isOpen: _isOpen,
                          ),
                          tone: _isOpen
                              ? AppStatusTone.success
                              : AppStatusTone.neutral,
                        ),
                      ],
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
              if (showAddDoctors && roomy) ...[
                AppButton.secondary(
                  key: const ValueKey('consultation-doctors'),
                  label: _doctorsLabel(context),
                  icon: _doctorsIcon,
                  size: AppButtonSize.small,
                  onPressed: onAddDoctors,
                ),
                const SizedBox(width: AppSpace.sm),
              ],
              if (onOpenPatient != null)
                AppButton.tinted(
                  key: const ValueKey('consultation-open-patient'),
                  label: context.tr(AppStrings.openPatient),
                  icon: Icons.folder_open_outlined,
                  size: AppButtonSize.small,
                  onPressed: onOpenPatient,
                ),
              if (isLocking)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              else if (menu.isNotEmpty)
                NLMenuButton(
                  key: const ValueKey('consultation-menu'),
                  tooltip: context.tr(AppStrings.more),
                  items: menu,
                ),
              if (!asPage)
                AppIconButton(
                  icon: Icons.close_rounded,
                  tooltip: context.tr(AppStrings.close),
                  onPressed: onClose,
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _request(BuildContext context) {
    final t = context.tokens;
    final asked = details.asked ?? const <AskedDoctor>[];
    final numbers = details.patientNumbers;
    final patient = details.patientModel;
    Widget label(String text) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: _SectionLabel(text),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          label(context.tr('Question')),
          SelectableText(
            (details.consultMessage ?? '').trim(),
            textDirection: NLOwnText.directionOf((details.consultMessage ?? '').trim()),
            textAlign: Directionality.of(context) == TextDirection.rtl
                ? TextAlign.right
                : TextAlign.left,
            style: AppText.body.copyWith(color: t.ink),
          ),
          if (numbers != null || patient != null) ...[
            const SizedBox(height: AppSpace.lg),
            ConsultationPatientFacts(numbers: numbers, patient: patient),
          ],
          ConsultationFileNotice(details: details),
          if (asked.isNotEmpty) ...[
            const SizedBox(height: AppSpace.lg),
            label(context.tr('Doctors asked')),
            AskedDoctorsList(asked: asked, onTap: onAskedDoctorTap),
          ],
          if (onOutcome != null || onAddComment != null) ...[
            const SizedBox(height: AppSpace.lg),
            Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.sm,
              children: [
                if (onAddComment != null)
                  AppButton.secondary(
                    key: const ValueKey('consultation-comments'),
                    label: context.tr(AppStrings.comments),
                    icon: Icons.forum_outlined,
                    size: AppButtonSize.small,
                    onPressed: onAddComment,
                  ),
                if (onOutcome != null)
                  AppButton.secondary(
                    key: const ValueKey('consultation-outcome'),
                    label: context.tr(AppStrings.outcome),
                    icon: Icons.flag_outlined,
                    size: AppButtonSize.small,
                    onPressed: onOutcome,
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
          _SectionLabel(
            [
              context.tr(AppStrings.replies),
              if (replies.isNotEmpty) '${replies.length}',
            ].join(' · '),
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
          final box = Row(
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
                icon: Icons.send_rounded,
                isLoading: isSending,
                onPressed: hasText && !isSending ? onSend : null,
              ),
            ],
          );
          if (!isReplySent || hasText) return box;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const ReplySentLine(),
              const SizedBox(height: AppSpace.sm),
              box,
            ],
          );
        },
      ),
    );
  }
}

/// "Reply sent" above the reply box, where a message at the bottom of the
/// window would cover it.
class ReplySentLine extends StatelessWidget {
  const ReplySentLine({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      liveRegion: true,
      child: Row(
        key: const ValueKey('reply-sent'),
        children: [
          Icon(Icons.check_circle_rounded, size: 18, color: t.successText),
          const SizedBox(width: 6),
          Text(
            context.tr('Reply sent'),
            style: AppText.table.copyWith(
              color: t.successText,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: AppText.caption.copyWith(
      color: context.tokens.muted,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.6,
    ),
  );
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
                name:
                    '${reply.doctorFirstName ?? ''} ${reply.doctorLastName ?? ''}'
                        .trim(),
                image: reply.doctorImage,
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
                    if (reply.isRemoved == true)
                      AppStatusPill(
                        label: context.tr('No longer in the consultation'),
                      )
                    else if (reply.isInvited == true)
                      AppStatusPill(
                        label: context.tr('Invited'),
                        tone: AppStatusTone.info,
                      ),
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
                  textDirection: NLOwnText.directionOf((reply.reply ?? '').toString()),
                  textAlign: Directionality.of(context) == TextDirection.rtl
                      ? TextAlign.right
                      : TextAlign.left,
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
