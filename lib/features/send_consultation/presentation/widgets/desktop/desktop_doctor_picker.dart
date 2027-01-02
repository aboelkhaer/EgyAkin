import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/send_consultation/presentation/widgets/doctor_row_action.dart';
import 'package:egy_akin/features/send_consultation/presentation/widgets/invite_external_doctor_dialog.dart';
import 'package:egy_akin/features/send_consultation/presentation/widgets/send_consultation_confirm_dialog.dart';

/// A doctor row in [DesktopDoctorPicker].
class DesktopDoctorPick {
  const DesktopDoctorPick({
    required this.doctor,
    required this.isChecked,
    this.isExistingMember = false,
    this.isCurrentUser = false,
    this.onChanged,
    this.action,
  });

  final DoctorModelInConsultationModelResponse doctor;
  final bool isChecked;

  /// Already in the consultation.
  final bool isExistingMember;
  final bool isCurrentUser;

  /// Null when the row can't be picked.
  final ValueChanged<bool>? onChanged;

  /// In place of the tick box, on a doctor who is already asked.
  final DoctorRowAction? action;
}

String _nameOf(DoctorModelInConsultationModelResponse doctor) => doctorName(
  firstName: doctor.firstName,
  lastName: doctor.lastName,
  role: doctor.isSyndicateCardRequired.toString(),
);

/// Desktop picker used to invite members to a group and to send a
/// consultation: search and results on one side, the chosen doctors and the
/// send button on the other.
class DesktopDoctorPicker extends StatelessWidget {
  const DesktopDoctorPicker({
    super.key,
    required this.search,
    required this.onSearch,
    required this.onClearSearch,
    required this.isSearching,
    required this.isSending,
    required this.picks,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.selected,
    required this.emailInvites,
    required this.canRemove,
    required this.onRemove,
    required this.onRemoveEmail,
    required this.onOpenDoctor,
    this.canSubmit = true,
    required this.submitLabel,
    this.submitIcon = Icons.person_add_alt_1_outlined,
    required this.onSubmit,
    required this.onCancel,
    this.emptyActionLabel,
    this.onEmptyAction,
    this.listTitle,
    this.viewOnly = false,
  });

  final TextEditingController search;
  final VoidCallback onSearch;
  final VoidCallback onClearSearch;
  final bool isSearching;
  final bool isSending;
  final List<DesktopDoctorPick> picks;

  /// Shown in place of [picks] when there are none.
  final String emptyTitle;
  final String emptyMessage;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;

  /// Over [picks] when they are not the answer to a search.
  final String? listTitle;

  final List<DoctorModelInConsultationModelResponse> selected;
  final List<PendingExternalInvite> emailInvites;
  final bool Function(DoctorModelInConsultationModelResponse doctor) canRemove;
  final ValueChanged<DoctorModelInConsultationModelResponse> onRemove;
  final ValueChanged<String> onRemoveEmail;
  final ValueChanged<DoctorModelInConsultationModelResponse> onOpenDoctor;

  /// A doctor or an email is picked; the button waits for one.
  final bool canSubmit;
  final String submitLabel;
  final IconData submitIcon;
  final VoidCallback onSubmit;
  final VoidCallback onCancel;

  /// An invited doctor only sees the list: no search and nothing to pick.
  final bool viewOnly;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final results = _results(context);
        if (viewOnly) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.xl),
            child: results,
          );
        }
        final wide = constraints.maxWidth >= 760;
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.xl),
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: results),
                    const SizedBox(width: AppSpace.lg),
                    SizedBox(
                      width: 340,
                      child: _selectedCard(
                        context,
                        maxChips: (constraints.maxHeight - 160).clamp(80, 420),
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _selectedCard(context, maxChips: 96),
                    const SizedBox(height: AppSpace.lg),
                    Expanded(child: results),
                  ],
                ),
        );
      },
    );
  }

  Widget _results(BuildContext context) {
    final t = context.tokens;
    final Widget body;
    if (isSearching) {
      body = const NLSkeleton(
        kind: NLSkeletonKind.people,
        count: 4,
        framed: false,
      );
    } else if (picks.isEmpty) {
      body = SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              emptyTitle,
              textAlign: TextAlign.center,
              style: AppText.table.copyWith(
                color: t.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            AppEmptyState(
              message: emptyMessage,
              actionLabel: emptyActionLabel,
              onAction: onEmptyAction,
            ),
          ],
        ),
      );
    } else {
      body = ListView.builder(
        shrinkWrap: true,
        itemCount: picks.length,
        itemBuilder: (_, i) => _DoctorRow(
          pick: picks[i],
          viewOnly: viewOnly,
          showDivider: i > 0,
          onOpen: () => onOpenDoctor(picks[i].doctor),
        ),
      );
    }
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!viewOnly)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: t.divider)),
              ),
              child: Row(
                children: [
                  Expanded(child: _searchField(context)),
                  const SizedBox(width: 10),
                  AppButton.secondary(
                    key: const ValueKey('picker-search'),
                    label: context.tr(AppStrings.search),
                    icon: Icons.search_rounded,
                    onPressed: isSearching ? null : onSearch,
                  ),
                ],
              ),
            ),
          if (listTitle case final title?
              when !isSearching && picks.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 6),
              child: Text(
                title,
                style: AppText.caption.copyWith(
                  color: t.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          Flexible(child: body),
        ],
      ),
    );
  }

  Widget _searchField(BuildContext context) {
    final t = context.tokens;
    OutlineInputBorder outline(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.control),
      borderSide: BorderSide(color: color),
    );
    return TextField(
      key: const ValueKey('picker-field'),
      controller: search,
      autofocus: true,
      textInputAction: TextInputAction.search,
      onSubmitted: (_) => onSearch(),
      style: AppText.body.copyWith(color: t.ink),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: t.surface,
        hintText: context.tr(AppStrings.searchByDoctorNameOrEmail),
        hintStyle: AppText.body.copyWith(color: t.muted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        prefixIcon: Icon(Icons.search_rounded, size: 20, color: t.muted),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: search,
          builder: (context, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: context.tr(AppStrings.clear),
                  onPressed: onClearSearch,
                  icon: Icon(Icons.close_rounded, size: 18, color: t.muted),
                ),
        ),
        enabledBorder: outline(t.inputBorder),
        focusedBorder: outline(t.primary),
      ),
    );
  }

  Widget _selectedCard(BuildContext context, {required double maxChips}) {
    final t = context.tokens;
    final total = selected.length + emailInvites.length;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr(AppStrings.selected),
                    style: AppText.cardTitle.copyWith(color: t.ink),
                  ),
                ),
                if (total > 0) AppCountBadge(count: total),
              ],
            ),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxChips),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
              child: total == 0
                  ? Text(
                      context.tr(AppStrings.chooseAtLeastOneDoctor),
                      style: AppText.secondary.copyWith(color: t.muted),
                    )
                  : Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Wrap(
                        spacing: AppSpace.sm,
                        runSpacing: AppSpace.sm,
                        children: [
                          for (final doctor in selected)
                            _PickChip(
                              key: ValueKey('chip-${doctor.id}'),
                              label: _nameOf(doctor),
                              leading: AppInitialsAvatar(
                                name: _nameOf(doctor),
                                image: doctor.image,
                                size: 24,
                              ),
                              onTap: () => onOpenDoctor(doctor),
                              onRemove: canRemove(doctor)
                                  ? () => onRemove(doctor)
                                  : null,
                            ),
                          for (final invite in emailInvites)
                            _PickChip(
                              key: ValueKey('chip-${invite.email}'),
                              label: invite.email,
                              leading: Icon(
                                Icons.mail_outline_rounded,
                                size: 18,
                                color: t.primaryText,
                              ),
                              onRemove: () => onRemoveEmail(invite.email),
                            ),
                        ],
                      ),
                    ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: t.divider)),
            ),
            child: Wrap(
              alignment: WrapAlignment.end,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: AppSpace.sm,
              children: [
                if (!canSubmit && !isSending)
                  Text(
                    context.tr(AppStrings.chooseAtLeastOneDoctor),
                    style: AppText.secondary.copyWith(color: t.muted),
                  ),
                AppButton.secondary(
                  label: context.tr(AppStrings.cancel),
                  icon: Icons.close_rounded,
                  onPressed: onCancel,
                ),
                AppButton(
                  key: const ValueKey('picker-submit'),
                  label: submitLabel,
                  icon: submitIcon,
                  isLoading: isSending,
                  onPressed: canSubmit ? onSubmit : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DoctorRow extends StatelessWidget {
  const _DoctorRow({
    required this.pick,
    required this.viewOnly,
    required this.showDivider,
    required this.onOpen,
  });

  final DesktopDoctorPick pick;
  final bool viewOnly;
  final bool showDivider;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final doctor = pick.doctor;
    final name = _nameOf(doctor);
    final onChanged = pick.onChanged;
    final checked = pick.isChecked;
    final action = pick.action;
    final canTick = action == null && !pick.isExistingMember;
    final image = doctor.image ?? '';
    final details = [
      if (action?.note != null) action!.note!,
      doctor.specialty?.trim() ?? '',
      doctor.placeLine(context.tr),
      doctor.email?.trim() ?? '',
    ].where((text) => text.isNotEmpty).join(' · ');

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey('pick-${doctor.id}'),
        // The row picks the doctor; the name opens the profile.
        onTap: onChanged == null ? onOpen : () => onChanged(!checked),
        hoverColor: t.rowHover,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            border: showDivider
                ? Border(top: BorderSide(color: t.divider))
                : null,
          ),
          child: Row(
            children: [
              if (!viewOnly && !canTick)
                const SizedBox(width: 48)
              else if (!viewOnly) ...[
                Checkbox(
                  value: checked && !pick.isCurrentUser,
                  activeColor: t.primary,
                  checkColor: t.onPrimary,
                  onChanged: onChanged == null
                      ? null
                      : (value) => onChanged(value ?? false),
                ),
                const SizedBox(width: AppSpace.sm),
              ],
              if (image.isEmpty)
                AppInitialsAvatar(name: name, size: 40)
              else
                ClipOval(
                  child: CustomCachedNetworkImage(
                    imageUrl: image,
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                    showLoaderPlaceholder: false,
                  ),
                ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpace.sm,
                      children: [
                        AppLink(
                          label: name,
                          onTap: onOpen,
                          style: AppText.table.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (doctor.isSyndicateCardRequired == 'Verified')
                          AppStatusPill(
                            label: context.tr(AppStrings.verified),
                            tone: AppStatusTone.success,
                          ),
                        if (doctor.isInvited == true)
                          AppStatusPill(
                            label: context.tr('Invited'),
                            tone: AppStatusTone.info,
                          ),
                        if (pick.isCurrentUser)
                          AppStatusPill(label: context.tr(AppStrings.you)),
                        if (pick.isExistingMember && !viewOnly)
                          AppStatusPill(
                            label: context.tr(AppStrings.alreadyInConsultation),
                            tone: AppStatusTone.primary,
                          ),
                      ],
                    ),
                    if (details.isNotEmpty)
                      Text(
                        details,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.secondary.copyWith(color: t.muted),
                      ),
                  ],
                ),
              ),
              if (action?.onTap != null) ...[
                const SizedBox(width: AppSpace.md),
                AppButton.secondary(
                  key: ValueKey('row-action-${doctor.id}'),
                  label: action!.label,
                  icon: action.icon,
                  size: AppButtonSize.small,
                  onPressed: action.onTap,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PickChip extends StatelessWidget {
  const _PickChip({
    super.key,
    required this.label,
    required this.leading,
    required this.onRemove,
    this.onTap,
  });

  final String label;
  final Widget leading;
  final VoidCallback? onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: t.primarySoft,
      shape: StadiumBorder(side: BorderSide(color: t.primaryBorder)),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: 6, end: 4),
        child: SizedBox(
          height: 34,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              leading,
              const SizedBox(width: AppSpace.sm),
              Flexible(
                child: InkWell(
                  onTap: onTap,
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.secondary.copyWith(
                      color: t.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (onRemove == null)
                const SizedBox(width: AppSpace.sm)
              else
                Tooltip(
                  message: '${context.tr(AppStrings.remove)} $label',
                  child: InkWell(
                    onTap: onRemove,
                    customBorder: const CircleBorder(),
                    child: SizedBox.square(
                      dimension: 26,
                      child: Icon(
                        Icons.close_rounded,
                        size: 16,
                        color: t.muted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Last step before sending: how many doctors, the question or a note for a
/// consultation, and the confirm button.
class DesktopSendConfirmDialog extends StatefulWidget {
  const DesktopSendConfirmDialog({
    super.key,
    required this.isConsultation,
    required this.selectedCount,
    required this.confirmLabel,
    required this.onNoteChanged,
    required this.onConfirm,
    this.confirmIcon = Icons.send_rounded,
    this.noteRequired = false,
    this.initialNote = '',
    this.hasEmailInvites = false,
  });

  final bool isConsultation;
  final int selectedCount;
  final String confirmLabel;
  final IconData confirmIcon;

  /// The confirm button waits for the text.
  final bool noteRequired;

  /// What was typed before the box was closed or the sending failed.
  final String initialNote;
  final bool hasEmailInvites;
  final ValueChanged<String> onNoteChanged;
  final VoidCallback onConfirm;

  @override
  State<DesktopSendConfirmDialog> createState() =>
      _DesktopSendConfirmDialogState();
}

class _DesktopSendConfirmDialogState extends State<DesktopSendConfirmDialog> {
  late final _note = TextEditingController(text: widget.initialNote);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final texts = consultationNoteTexts(
      context,
      noteRequired: widget.noteRequired,
      hasEmailInvites: widget.hasEmailInvites,
    );
    final count = widget.selectedCount;
    return AppDialog(
      title: widget.isConsultation
          ? texts.title
          : inviteQuestion(context, count),
      actions: [
        AppButton.secondary(
          label: context.tr(AppStrings.cancel),
          icon: Icons.close_rounded,
          onPressed: () => Navigator.of(context).pop(),
        ),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _note,
          builder: (context, value, _) => AppButton(
            key: const ValueKey('send-confirm'),
            label: widget.confirmLabel,
            icon: widget.confirmIcon,
            onPressed:
                widget.isConsultation &&
                    widget.noteRequired &&
                    value.text.trim().isEmpty
                ? null
                : () {
                    Navigator.of(context).pop();
                    widget.onConfirm();
                  },
          ),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.isConsultation) ...[
            Text(
              context.trCount('{n} doctors chosen', count),
              style: AppText.table.copyWith(
                color: t.ink,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpace.xs),
          ],
          Text(
            widget.isConsultation
                ? texts.help
                : context.tr(inviteHelp),
            style: AppText.table.copyWith(color: t.muted),
          ),
          if (widget.isConsultation) ...[
            const SizedBox(height: AppSpace.md),
            CustomTextFormField(
              key: const ValueKey('send-note'),
              title: texts.hint,
              textFormFieldController: _note,
              textInputType: TextInputType.multiline,
              minLines: 3,
              maxLines: 6,
              // Same as the phone: no limit on the note.
              inputFormatters: const [],
              autoFocus: true,
              validator: (_) => null,
              onChanged: widget.onNoteChanged,
            ),
          ],
        ],
      ),
    );
  }
}
