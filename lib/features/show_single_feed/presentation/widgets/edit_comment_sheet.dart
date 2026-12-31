import 'package:egy_akin/app/shared/widgets/keyboard_dismisser.dart';
import 'package:egy_akin/app/shared/widgets/leave_guard.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/data/community_api.dart';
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
}) => showCentersSheet<CommentModelInCommunity>(
  context,
  builder: (_) =>
      EditCommentSheet(comment: comment, api: api ?? sl<CommunityApi>()),
);

class EditCommentSheet extends StatefulWidget {
  const EditCommentSheet({super.key, required this.comment, required this.api});

  final CommentModelInCommunity comment;
  final CommunityApi api;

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

  bool get _changed {
    final now = _text.text.trim();
    return now.isNotEmpty && now != (widget.comment.comment ?? '').trim();
  }

  @override
  void dispose() {
    _picker?.dispose();
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_changed) return;
    setState(() {
      _saving = true;
      _problem = null;
    });
    try {
      final saved = await widget.api.editComment(
        widget.comment.id!,
        _text.written.sent,
      );
      if (mounted) Navigator.of(context).pop(saved);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _problem = e;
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
                  ],
                ),
              ),
            ),
            if (_problem case final problem?) ...[
              const SizedBox(height: 10),
              NLFieldMessage(text: centersErrorText(context, problem)),
            ],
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
                onPressed: _changed && !_saving ? _save : null,
              ),
            ),
          ],
        ),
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
