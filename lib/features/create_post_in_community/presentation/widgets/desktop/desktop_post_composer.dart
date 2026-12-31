import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/presentation/poll_rules.dart';
import 'package:egy_akin/features/create_post_in_community/presentation/cubit/create_post_in_community_state.dart';
import 'package:egy_akin/features/create_post_in_community/presentation/pages/create_post_in_community_screen.dart';
import 'package:egy_akin/features/create_post_in_community/presentation/post_limits.dart';
import 'package:egy_akin/features/v4_mentions/presentation/mention_fields.dart';
import 'package:egy_akin/features/v4_mentions/presentation/mention_list.dart';
import 'package:egy_akin/features/v4_mentions/presentation/mention_picker.dart';

/// Desktop post composer: the author, the text, then either photos or a poll,
/// and the tools and the submit button in the footer.
class DesktopPostComposer extends StatefulWidget {
  const DesktopPostComposer({
    super.key,
    required this.doctor,
    required this.destination,
    required this.isEdit,
    required this.isPublishedPoll,
    this.textOnly = false,
    required this.poll,
    required this.textDirection,
    required this.onTextChanged,
    required this.onCreatePoll,
    required this.onDeletePoll,
    this.onRecordVoice,
    required this.onSubmit,
    required this.onCancel,
  });

  final DoctorModel doctor;

  /// "Publishing to Community" or "Posting in <group>".
  final String destination;
  final bool isEdit;

  /// The post being edited already has a poll, which can't change.
  final bool isPublishedPoll;

  /// No pictures and no poll, e.g. on a discussed case.
  final bool textOnly;
  final PollModel? poll;
  final ValueListenable<TextDirection> textDirection;
  final ValueChanged<String> onTextChanged;
  final VoidCallback onCreatePoll;
  final VoidCallback onDeletePoll;
  final VoidCallback? onRecordVoice;
  final VoidCallback onSubmit;
  final VoidCallback onCancel;

  @override
  State<DesktopPostComposer> createState() => _DesktopPostComposerState();
}

class _DesktopPostComposerState extends State<DesktopPostComposer> {
  late final HashtagTextEditingController _text;
  MentionPicker? _picker;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<CreatePostInCommunityCubit>();
    _text = HashtagTextEditingController(
      text: cubit.editableFeed?.content ?? cubit.postContent,
      hashtagStyle: const TextStyle(),
      mentions: cubit.mentions,
    );
    _picker = doctorsPicker(_text, onInserted: _changed);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _text.hashtagStyle = TextStyle(
      color: context.tokens.primaryText,
      fontWeight: FontWeight.w600,
    );
  }

  void _changed(String text) {
    context.read<CreatePostInCommunityCubit>().mentions = _text.mentions;
    widget.onTextChanged(text);
  }

  @override
  void dispose() {
    _picker?.dispose();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CreatePostInCommunityCubit, CreatePostInCommunityState>(
      builder: (context, state) {
        final cubit = CreatePostInCommunityCubit.get(context);
        final (picking, publishing) = state.maybeWhen(
          loaded: (_, __, picking, publishing, ___, ____) =>
              (picking, publishing),
          orElse: () => (false, false),
        );
        final remote = cubit.editableFeed?.mediaPath ?? const <String>[];
        final hasImages = cubit.imagesPicked.isNotEmpty || remote.isNotEmpty;

        return AppCard(
          padding: EdgeInsets.zero,
          child: AbsorbPointer(
            absorbing: publishing,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                _Author(doctor: widget.doctor, destination: widget.destination),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                  child: MentionKeys(
                    picker: _picker,
                    child: SendWithKeys(
                      onSend: publishing || !_ready(cubit)
                          ? null
                          : widget.onSubmit,
                      child: _textField(context),
                    ),
                  ),
                ),
                if (_picker case final picker?)
                  MentionList(
                    picker: picker,
                    margin: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                  ),
                if (widget.poll != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                    child: _PollPreview(
                      poll: widget.poll!,
                      isPublished: widget.isPublishedPoll,
                      onEdit: widget.onCreatePoll,
                      onDelete: widget.onDeletePoll,
                    ),
                  ),
                ComposerVoiceNote(
                  cubit: cubit,
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                ),
                if (publishing)
                  ValueListenableBuilder<double?>(
                    valueListenable: cubit.uploadProgress,
                    builder: (context, sent, _) => sent == null
                        ? const SizedBox.shrink()
                        : Padding(
                            padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                            child: LinearProgressIndicator(
                              key: const ValueKey('composer-progress'),
                              value: sent >= 1 ? null : sent,
                              color: context.tokens.primary,
                            ),
                          ),
                  ),
                if (hasImages)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                    child: _Photos(cubit: cubit, remote: remote),
                  ),
                if (cubit.imagesPicked.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                    child: _UploadMode(cubit: cubit),
                  ),
                _footer(
                  context,
                  cubit: cubit,
                  picking: picking,
                  publishing: publishing,
                  hasImages: hasImages,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  bool _ready(CreatePostInCommunityCubit cubit) =>
      cubit.hasSomethingToPost(widget.poll) &&
      _text.text.length <= PostLimits.letters;

  Widget _textField(BuildContext context) {
    final t = context.tokens;
    return ValueListenableBuilder<TextDirection>(
      valueListenable: widget.textDirection,
      builder: (context, direction, _) => TextField(
        key: const ValueKey('composer-text'),
        controller: _text,
        autofocus: true,
        minLines: 6,
        maxLines: null,
        textDirection: direction,
        keyboardType: TextInputType.multiline,
        style: AppText.body.copyWith(fontSize: 17, height: 1.6, color: t.ink),
        decoration: InputDecoration(
          hintText: context.tr(AppStrings.whatsOnYourMind),
          hintStyle: AppText.body.copyWith(
            fontSize: 17,
            height: 1.6,
            color: t.muted,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          isDense: true,
          contentPadding: EdgeInsets.zero,
        ),
        onChanged: _changed,
      ),
    );
  }

  Widget _footer(
    BuildContext context, {
    required CreatePostInCommunityCubit cubit,
    required bool picking,
    required bool publishing,
    required bool hasImages,
  }) {
    final t = context.tokens;
    final hasPoll = widget.poll != null;
    final content = Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpace.md,
      runSpacing: AppSpace.sm,
      children: [
        Wrap(
          children: [
            if (!widget.textOnly && !widget.isPublishedPoll) ...[
              AppButton(
                key: const ValueKey('composer-gallery'),
                label: context.tr(AppStrings.gallery),
                icon: Icons.image_outlined,
                variant: AppButtonVariant.text,
                size: AppButtonSize.small,
                isLoading: picking,
                onPressed: hasPoll
                    ? null
                    : () => cubit.pickImageAndShowIt(false, context),
              ),
              AppButton(
                label: context.tr(AppStrings.camera),
                icon: Icons.photo_camera_outlined,
                variant: AppButtonVariant.text,
                size: AppButtonSize.small,
                onPressed: picking || hasPoll
                    ? null
                    : () => cubit.pickImageAndShowIt(true, context),
              ),
            ],
            if (!widget.textOnly && !widget.isPublishedPoll)
              AppButton(
                key: const ValueKey('composer-poll'),
                label: context.tr(AppStrings.poll),
                icon: Icons.how_to_vote_outlined,
                variant: AppButtonVariant.text,
                size: AppButtonSize.small,
                onPressed: picking || hasImages ? null : widget.onCreatePoll,
              ),
            if (!widget.textOnly && widget.onRecordVoice != null)
              AppButton(
                key: const ValueKey('composer-voice'),
                label: context.tr('Voice'),
                icon: Icons.mic_none_rounded,
                variant: AppButtonVariant.text,
                size: AppButtonSize.small,
                onPressed: picking ? null : widget.onRecordVoice,
              ),
          ],
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: AppSpace.sm,
          children: [
            ListenableBuilder(
              listenable: _text,
              builder: (_, __) {
                final length = _text.text.length;
                final tooLong = PostLimits.tooLong(length);
                return Text(
                  '${tooLong == null ? '' : '$tooLong · '}'
                  '$length / ${PostLimits.letters}',
                  key: const ValueKey('composer-length'),
                  style: AppText.secondary.copyWith(
                    color: tooLong == null ? t.muted : t.danger,
                  ),
                );
              },
            ),
            AppButton.secondary(
              label: context.tr(AppStrings.cancel),
              icon: Icons.close_rounded,
              onPressed: widget.onCancel,
            ),
            AppButton(
              key: const ValueKey('composer-submit'),
              label: context.tr(
                publishing
                    ? (widget.isEdit
                          ? AppStrings.savingEllipsis
                          : AppStrings.publishingEllipsis)
                    : (widget.isEdit ? AppStrings.save : AppStrings.addPost),
              ),
              icon: widget.isEdit ? Icons.check_rounded : Icons.send_rounded,
              isLoading: publishing,
              onPressed: picking || !_ready(cubit)
                  ? null
                  : widget.onSubmit,
            ),
          ],
        ),
      ],
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: t.divider)),
      ),
      // The line of what is missing has a row of its own, so the buttons keep
      // their place while the doctor starts to write.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SizedBox(width: double.infinity, child: content),
          if (!publishing && !cubit.hasSomethingToPost(widget.poll))
            NLMissingLine([
              context.tr(
                widget.textOnly
                    ? AppStrings.content
                    : hasPoll
                    ? PollRules.textOrQuestion
                    : 'Text or a photo',
              ),
            ]),
        ],
      ),
    );
  }
}

class _Author extends StatelessWidget {
  const _Author({required this.doctor, required this.destination});

  final DoctorModel doctor;
  final String destination;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
      child: Row(
        children: [
          DoctorCircleAvatar(doctor: doctor, size: 44, primary: t.primary),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpace.sm,
                  children: [
                    Text(
                      doctorDisplayName(doctor),
                      style: AppText.table.copyWith(
                        color: t.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (doctorIsVerified(doctor))
                      const VerificationIcon(),
                  ],
                ),
                Text(
                  destination,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.secondary.copyWith(color: t.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Photos extends StatelessWidget {
  const _Photos({required this.cubit, required this.remote});

  final CreatePostInCommunityCubit cubit;
  final List<String> remote;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = AppSpace.md;
        final width = (constraints.maxWidth - 2 * gap) / 3;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < remote.length; i++)
              _PhotoTile(
                width: width,
                onRemove: () => cubit.removeMediaPathInEditableFeed(i),
                child: CachedNetworkImage(
                  memCacheWidth: CustomCachedNetworkImage.sharedMemCacheWidth(
                    context,
                    layoutWidth: width * 2,
                  ),
                  imageUrl: remote[i],
                  fit: BoxFit.cover,
                ),
              ),
            for (var i = 0; i < cubit.imagesPicked.length; i++)
              _PhotoTile(
                width: width,
                onRemove: () => cubit.removeImage(i),
                child: LocalFiles.image(
                  cubit.imagesPicked[i],
                  fit: BoxFit.cover,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.width,
    required this.onRemove,
    required this.child,
  });

  final double width;
  final VoidCallback onRemove;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: width,
        height: width * 0.75,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: t.surfaceMuted, child: child),
            PositionedDirectional(
              top: 6,
              end: 6,
              child: Tooltip(
                message: context.tr(AppStrings.remove),
                child: Material(
                  color: t.surface,
                  shape: CircleBorder(side: BorderSide(color: t.border)),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onRemove,
                    child: SizedBox.square(
                      dimension: 28,
                      child: Icon(Icons.close_rounded, size: 16, color: t.ink),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UploadMode extends StatelessWidget {
  const _UploadMode({required this.cubit});

  final CreatePostInCommunityCubit cubit;

  @override
  Widget build(BuildContext context) {
    final fast = cubit.uploadMode == PostImageUploadMode.fast;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpace.md,
      runSpacing: AppSpace.sm,
      children: [
        AppSegmentedTabs(
          labels: [
            context.tr(AppStrings.faster),
            context.tr(AppStrings.fullQuality),
          ],
          selectedIndex: fast ? 0 : 1,
          onChanged: (i) => cubit.setUploadMode(
            i == 0 ? PostImageUploadMode.fast : PostImageUploadMode.fullQuality,
          ),
        ),
        Text(
          context.tr(fast ? AppStrings.smallerFiles : AppStrings.originalSize),
          style: AppText.secondary.copyWith(color: context.tokens.muted),
        ),
      ],
    );
  }
}

class _PollPreview extends StatelessWidget {
  const _PollPreview({
    required this.poll,
    required this.isPublished,
    required this.onEdit,
    required this.onDelete,
  });

  final PollModel poll;

  /// Already posted: shown as it is.
  final bool isPublished;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final settings = [
      if (poll.allowMultipleChoices ?? false)
        context.tr(AppStrings.allowMultipleChoices),
      if (poll.allowAddOptions ?? false) context.tr(AppStrings.allowAddOptions),
      if (poll.showNames ?? false) context.tr(PollRules.showNames),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: Border.all(color: t.inputBorder),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppStatusPill(
                label: context.tr(AppStrings.poll),
                tone: AppStatusTone.primary,
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Text(
                  poll.question ?? '',
                  style: AppText.table.copyWith(
                    color: t.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (isPublished)
                Icon(Icons.lock_outline, size: 18, color: t.muted)
              else ...[
                AppButton(
                  label: context.tr(AppStrings.edit),
                  icon: Icons.edit_outlined,
                  variant: AppButtonVariant.text,
                  size: AppButtonSize.small,
                  onPressed: onEdit,
                ),
                const SizedBox(width: AppSpace.sm),
                AppButton(
                  label: context.tr(AppStrings.delete),
                  icon: Icons.delete_outline,
                  variant: AppButtonVariant.danger,
                  size: AppButtonSize.small,
                  onPressed: onDelete,
                ),
              ],
            ],
          ),
          for (final option in poll.options ?? const <String>[])
            Container(
              margin: const EdgeInsets.only(top: AppSpace.sm),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(color: t.inputBorder),
                borderRadius: BorderRadius.circular(AppRadius.control),
              ),
              child: Text(option, style: AppText.table.copyWith(color: t.ink)),
            ),
          if (isPublished) ...[
            const SizedBox(height: AppSpace.sm),
            Text(
              context.tr(PollRules.published),
              key: const ValueKey('poll-published'),
              style: AppText.secondary.copyWith(color: t.muted),
            ),
          ] else if (settings.isNotEmpty) ...[
            const SizedBox(height: AppSpace.sm),
            Text(
              settings.join(' · '),
              style: AppText.secondary.copyWith(color: t.muted),
            ),
          ],
        ],
      ),
    );
  }
}
