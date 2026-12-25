import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/data/community_api.dart';
import 'package:egy_akin/features/v4_centers/presentation/widgets/choice_row.dart';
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

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final reply = widget.comment.parentId != null;
    _text.updateHashtagStyle(
      TextStyle(color: c.accent, fontWeight: FontWeight.w700),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              context.tr(reply ? 'Edit reply' : 'Edit comment'),
              style: type.heading2.copyWith(color: c.text),
            ),
          ),
          const SizedBox(height: 14),
          if (_picker case final picker?)
            MentionList(
              picker: picker,
              margin: const EdgeInsets.only(bottom: 8),
            ),
          MentionKeys(
            picker: _picker,
            child: SendWithKeys(
              onSend: _save,
              child: TextField(
                key: const ValueKey('edit-comment-text'),
                controller: _text,
                autofocus: true,
                enabled: !_saving,
                minLines: 3,
                maxLines: 8,
                keyboardType: TextInputType.multiline,
                style: type.body.copyWith(color: c.text),
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(NewLookMetrics.radius),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            context.tr('“Edited” shows beside it after you save.'),
            style: type.small.copyWith(color: c.muted),
          ),
          if (_problem case final problem?) ...[
            const SizedBox(height: 10),
            Text(
              centersErrorText(context, problem),
              style: type.small.copyWith(color: c.danger),
            ),
          ],
          const SizedBox(height: 14),
          ListenableBuilder(
            listenable: _text,
            builder: (context, _) => NLPrimaryButton(
              key: const ValueKey('save-comment'),
              label: context.tr(AppStrings.save),
              icon: Icons.check_rounded,
              arrow: false,
              height: 50,
              loading: _saving,
              onPressed: _changed && !_saving ? _save : null,
            ),
          ),
        ],
      ),
    );
  }
}
