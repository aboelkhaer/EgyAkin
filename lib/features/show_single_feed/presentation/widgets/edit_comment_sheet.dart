import 'dart:io';

import 'package:egy_akin/app/shared/functions/clean_old_temp_files.dart';
import 'package:egy_akin/app/shared/widgets/keyboard_dismisser.dart';
import 'package:egy_akin/app/shared/widgets/leave_guard.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/data/community_api.dart';
import 'package:egy_akin/features/community/data/community_media_files.dart';
import 'package:egy_akin/features/community/data/models/community_media.dart';
import 'package:egy_akin/features/community/presentation/voice/voice_note_player.dart';
import 'package:egy_akin/features/community/presentation/voice/voice_note_recorder.dart';
import 'package:egy_akin/features/create_post_in_community/presentation/post_limits.dart';
import 'package:egy_akin/features/show_single_feed/presentation/widgets/comment_media.dart';
import 'package:egy_akin/features/v4_ai_entry/data/ai_inputs.dart';
import 'package:egy_akin/features/v4_centers/presentation/widgets/choice_row.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/widgets/profile_parts.dart';
import 'package:egy_akin/features/v4_mentions/presentation/mention_fields.dart';
import 'package:egy_akin/features/v4_mentions/presentation/mention_list.dart';
import 'package:egy_akin/features/v4_mentions/presentation/mention_picker.dart';

/// The author corrects a comment or a reply. Answers it as it was saved, or
/// null when nothing changed.
Future<CommentModelInCommunity?> showEditCommentSheet(
  BuildContext context,
  CommentModelInCommunity comment, {
  CommunityApi? api,
  bool takesFiles = true,
}) => showCentersSheet<CommentModelInCommunity>(
  context,
  builder: (_) => EditCommentSheet(
    comment: comment,
    api: api ?? sl<CommunityApi>(),
    takesFiles: takesFiles,
  ),
);

class EditCommentSheet extends StatefulWidget {
  const EditCommentSheet({
    super.key,
    required this.comment,
    required this.api,
    this.takesFiles = true,
    this.picker = const PluginAiFilePicker(),
    this.record = recordVoiceNote,
    this.open = openCommunityFile,
  });

  final CommentModelInCommunity comment;
  final CommunityApi api;

  /// False under a discussed case, which takes words only.
  final bool takesFiles;
  final AiFilePicker picker;
  final Future<VoiceNoteDraft?> Function(BuildContext context) record;
  final CommunityFileOpener open;

  @override
  State<EditCommentSheet> createState() => _EditCommentSheetState();
}

class _EditCommentSheetState extends State<EditCommentSheet> {
  late final HashtagTextEditingController _text = HashtagTextEditingController(
    text: widget.comment.comment ?? '',
    mentions: widget.comment.mentions ?? const [],
    hashtagStyle: const TextStyle(fontWeight: FontWeight.w700),
  );
  late final MentionPicker? _picker = doctorsPicker(_text);
  late final _author = resolveDoctorForAvatar(widget.comment.doctor);
  final _focus = FocusNode();
  bool _saving = false;
  Object? _problem;

  /// The saved pictures that go away, by their ids.
  final Set<int> _removed = {};
  List<File> _added = const [];
  VoiceNoteDraft? _voice;
  bool _voiceRemoved = false;
  bool _picking = false;
  double? _sent;

  List<CommentPicture> get _kept => [
    for (final picture in widget.comment.images ?? const <CommentPicture>[])
      if (!_removed.contains(picture.id)) picture,
  ];

  VoiceNote? get _keptVoice =>
      _voice != null || _voiceRemoved ? null : widget.comment.voiceNote;

  int get _pictureCount => _kept.length + _added.length;

  bool get _filesChanged =>
      _removed.isNotEmpty ||
      _added.isNotEmpty ||
      _voice != null ||
      _voiceRemoved;

  bool get _changed =>
      _filesChanged ||
      _text.text.trim() != (widget.comment.comment ?? '').trim();

  /// Words, or a voice note in their place.
  bool get _complete =>
      _text.text.trim().isNotEmpty || _voice != null || _keptVoice != null;

  Future<void> _addPictures() async {
    if (_picking) return;
    _picking = true;
    try {
      final picked = await widget.picker.photos();
      if (picked.isEmpty) return;
      final room = CommentLimits.pictures - _pictureCount;
      final added = picked.take(room).toList();
      final tooLarge = await PostLimits.tooLarge(added);
      unawaited(
        deleteTempCopies([
          ...picked.skip(room),
          if (tooLarge != null) ...added,
        ]),
      );
      if (!mounted) return;
      if (tooLarge == null) setState(() => _added = [..._added, ...added]);
      if (tooLarge != null || picked.length > room) {
        customSnackBar(
          context: context,
          message: tooLarge ?? CommentLimits.tooManyPictures(context),
        );
      }
    } catch (error) {
      debugPrint('Comment pictures: $error');
      if (!mounted) return;
      customSnackBar(
        context: context,
        message: context.tr('The picture could not be opened. Try again.'),
      );
    } finally {
      _picking = false;
    }
  }

  Future<void> _addVoice() async {
    if (_picking) return;
    _picking = true;
    dismissKeyboard();
    try {
      final voice = await widget.record(context);
      if (voice == null) return;
      if (!mounted) return unawaited(voice.discard());
      unawaited(_voice?.discard());
      setState(() => _voice = voice);
    } finally {
      _picking = false;
    }
  }

  void _removeVoice() {
    final draft = _voice;
    setState(() {
      _voice = null;
      if (draft == null) _voiceRemoved = true;
    });
    unawaited(draft?.discard());
  }

  void _removeAdded(int index) {
    final gone = _added[index];
    setState(() => _added = [..._added]..removeAt(index));
    unawaited(deleteTempCopies([gone]));
  }

  @override
  void dispose() {
    unawaited(deleteTempCopies(_added));
    unawaited(_voice?.discard());
    _picker?.dispose();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_changed || !_complete) return;
    setState(() {
      _saving = true;
      _problem = null;
    });
    try {
      final saved = await widget.api.editComment(
        widget.comment.id!,
        _text.written.sent,
        upload: _filesChanged
            ? await CommunityUpload.of(
                pictures: _added,
                voice: _voice,
                removeVoice: _voiceRemoved,
                removeImages: _removed.toList(),
                onProgress: (sent, total) {
                  if (mounted && total > 0) {
                    setState(() => _sent = sent / total);
                  }
                },
              )
            : CommunityUpload.none,
      );
      if (mounted) Navigator.of(context).pop(saved);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _sent = null;
        _problem = e is FileSystemException
            ? context.tr('The files could not be read. Add them again.')
            : e;
      });
    }
  }

  bool get _keyboardUp => MediaQuery.viewInsetsOf(context).bottom > 0;

  /// A small phone with its keyboard up has room for the words only.
  bool get _tight =>
      _keyboardUp &&
      MediaQuery.sizeOf(context).height -
              MediaQuery.viewInsetsOf(context).bottom <
          380;

  /// The first press outside, or back, only closes the keyboard.
  bool _closeKeyboard() {
    if (!_keyboardUp) return false;
    dismissKeyboard();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final reply = widget.comment.parentId != null;
    _text.updateHashtagStyle(
      TextStyle(color: c.accent, fontWeight: FontWeight.w700),
    );
    return ListenableBuilder(
      listenable: _text,
      builder: (context, child) => LeaveGuard(
        unsaved: _changed,
        message: context.tr('What you wrote here is not saved.'),
        onBack: _closeKeyboard,
        // The guard answers for this one too, by [_closeKeyboard].
        child: PopScope<Object?>(canPop: !_keyboardUp, child: child!),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NLSheetHead(
              icon: Icons.edit_outlined,
              title: context.tr(reply ? 'Edit reply' : 'Edit comment'),
              subtitle: _tight
                  ? null
                  : context.tr('“Edited” shows beside it after you save.'),
            ),
            const SizedBox(height: 14),
            Flexible(
              // From the bottom, so the names offered never push the text
              // out of sight on a small phone.
              child: SingleChildScrollView(
                reverse: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_picker case final picker?)
                      MentionList(
                        picker: picker,
                        margin: const EdgeInsets.only(bottom: 8),
                      ),
                    _editor(context),
                    // A small phone with its keyboard up shows the words only.
                    if (!_tight) _files(context),
                  ],
                ),
              ),
            ),
            if (_problem case final problem?) ...[
              const SizedBox(height: 10),
              NLFieldMessage(
                text: problem is String
                    ? problem
                    : centersErrorText(context, problem),
              ),
            ],
            if (_sent case final sent? when _saving) ...[
              const SizedBox(height: 14),
              LinearProgressIndicator(
                key: const ValueKey('edit-comment-progress'),
                value: sent >= 1 ? null : sent,
                color: c.accent,
                backgroundColor: c.segmentTrack,
              ),
            ],
            ListenableBuilder(
              listenable: _text,
              builder: (context, _) => _changed && !_complete && !_tight
                  ? Padding(
                      key: const ValueKey('edit-comment-needs-words'),
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        context.tr(
                          _pictureCount > 0
                              ? 'Write something, or record a voice note, to send the pictures.'
                              : 'Write something, or record a voice note.',
                        ),
                        style: context.nlType.small.copyWith(color: c.muted),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(height: 14),
            ListenableBuilder(
              listenable: _text,
              builder: (context, _) => NLPrimaryButton(
                key: const ValueKey('save-comment'),
                label: context.tr(AppStrings.save),
                icon: Icons.check_rounded,
                arrow: false,
                height: 52,
                fontSize: 16,
                radius: 16,
                loading: _saving,
                onPressed: _changed && _complete && !_saving ? _save : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The files the comment keeps and gets, and the buttons for more.
  Widget _files(BuildContext context) {
    final kept = _kept;
    final saved = _keptVoice;
    if (!widget.takesFiles && kept.isEmpty && saved == null) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      ignoring: _saving,
      child: Column(
        key: const ValueKey('edit-comment-files'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_pictureCount > 0) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final picture in kept)
                  PrivatePicture(
                    key: ValueKey('edit-picture-${picture.id}'),
                    picture: picture,
                    size: 64,
                    open: widget.open,
                    onRemove: () => setState(() => _removed.add(picture.id)),
                  ),
                for (final (index, file) in _added.indexed)
                  PictureTile(
                    key: ValueKey('edit-added-${file.path}'),
                    size: 64,
                    onRemove: () => _removeAdded(index),
                    child: LocalFiles.image(
                      file,
                      fit: BoxFit.cover,
                      cacheWidth: 200,
                      errorBuilder: (context, _, _) => Icon(
                        Icons.broken_image_outlined,
                        color: context.nl.muted,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          if (_voice != null || saved != null) ...[
            const SizedBox(height: 12),
            VoiceNotePlayer(
              key: ValueKey('edit-voice-${_voice?.file.path ?? saved!.id}'),
              draft: _voice,
              note: saved,
              open: widget.open,
              onRemove: _removeVoice,
            ),
          ],
          if (widget.takesFiles) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 4,
              children: [
                TextButton.icon(
                  key: const ValueKey('edit-add-picture'),
                  onPressed: _pictureCount >= CommentLimits.pictures
                      ? null
                      : _addPictures,
                  icon: const Icon(Icons.image_outlined, size: 18),
                  label: Text(context.tr('Add pictures')),
                ),
                TextButton.icon(
                  key: const ValueKey('edit-add-voice'),
                  onPressed: _addVoice,
                  icon: const Icon(Icons.mic_none_rounded, size: 18),
                  label: Text(
                    context.tr(
                      _voice != null || saved != null
                          ? 'Record it again'
                          : 'Record a voice note',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  /// The comment as it looks in the post: its author, then the words.
  Widget _editor(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final name = doctorDisplayName(_author);
    return ListenableBuilder(
      listenable: _focus,
      builder: (context, child) => AnimatedContainer(
        duration: NewLookMetrics.reduceMotion(context)
            ? Duration.zero
            : NewLookMetrics.tap,
        decoration: BoxDecoration(
          color: c.isDark ? c.text.withValues(alpha: .05) : c.background,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            width: 1.5,
            color: _focus.hasFocus ? context.nlFocus : c.fieldBorder,
          ),
        ),
        child: child,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (name.isNotEmpty && !_tight)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 0),
              child: Row(
                children: [
                  ProfileAvatar(
                    name: name,
                    image: doctorImageUrl(_author),
                    size: 30,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.label.copyWith(fontSize: 14, color: c.text),
                    ),
                  ),
                ],
              ),
            ),
          MentionKeys(
            picker: _picker,
            child: SendWithKeys(
              onSend: _save,
              child: TextField(
                key: const ValueKey('edit-comment-text'),
                controller: _text,
                focusNode: _focus,
                autofocus: true,
                enabled: !_saving,
                minLines: _tight ? 2 : 3,
                maxLines: 8,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                cursorColor: c.accent,
                style: type.body.copyWith(height: 1.45, color: c.text),
                decoration: const InputDecoration(
                  isDense: true,
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  contentPadding: EdgeInsets.fromLTRB(14, 10, 14, 14),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
