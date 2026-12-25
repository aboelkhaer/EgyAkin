import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../../v4_ai/data/ai_api.dart';

/// Above an answer: the question the doctor typed.
class AiAsked extends StatelessWidget {
  const AiAsked({super.key, required this.question});

  final String question;

  @override
  Widget build(BuildContext context) => NewLookTheme(
    child: Builder(
      builder: (context) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.tr('You asked'),
              style: context.nlType.small.copyWith(color: context.nl.muted),
            ),
            NLOwnText(
              question,
              key: const ValueKey('ai-asked'),
              style: context.nlType.label.copyWith(color: context.nl.text),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Under an answer: copy it, or put a part of it in the case's discussion.
class AiAnswerActions extends StatelessWidget {
  const AiAnswerActions({
    super.key,
    required this.answer,
    required this.patientId,
    this.addComment,
  });

  final String answer;
  final String patientId;

  /// Adds a comment to the case; true when it was saved.
  final Future<bool> Function(String patientId, String text)? addComment;

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final done = context.tr('Copied');
    await Clipboard.setData(ClipboardData(text: answer));
    messenger?.showSnackBar(SnackBar(content: Text(done)));
  }

  Future<void> _add(BuildContext context) async {
    final messenger = ScaffoldMessenger.maybeOf(context);
    final done = context.tr('Added to the case discussion');
    final added = await showNLSheet<bool>(
      context,
      titleBesideClose: true,
      builder: (_) => NewLookTheme(
        child: AddAnswerSheet(
          answer: answer,
          save: (text) => (addComment ?? _comment)(patientId, text),
        ),
      ),
    );
    if (added == true) messenger?.showSnackBar(SnackBar(content: Text(done)));
  }

  static Future<bool> _comment(String patientId, String text) async {
    final result = await sl<AddPatientCommentsUsecase>().execute(
      AddCommentUseCaseInput(patientId: patientId, content: text),
    );
    return result.isRight();
  }

  @override
  Widget build(BuildContext context) => NewLookTheme(
    child: Builder(
      builder: (themed) {
        final c = themed.nl;
        final style = themed.nlType.small.copyWith(color: c.accent);
        return Wrap(
          spacing: 4,
          children: [
            TextButton.icon(
              key: const ValueKey('ai-answer-copy'),
              onPressed: () => _copy(context),
              icon: Icon(Icons.copy_rounded, size: 18, color: c.accent),
              label: Text(context.tr('Copy'), style: style),
            ),
            TextButton.icon(
              key: const ValueKey('ai-answer-add'),
              onPressed: () => _add(context),
              icon: Icon(Icons.post_add_rounded, size: 18, color: c.accent),
              label: Text(context.tr('Add to the file'), style: style),
            ),
          ],
        );
      },
    ),
  );
}

/// The doctor chooses and edits what goes in: a comment is shorter than an
/// answer, and only their own words belong in the case.
class AddAnswerSheet extends StatefulWidget {
  const AddAnswerSheet({super.key, required this.answer, required this.save});

  final String answer;
  final Future<bool> Function(String text) save;

  /// The longest comment the server takes, in letters.
  static const maxLength = 1000;

  @override
  State<AddAnswerSheet> createState() => _AddAnswerSheetState();
}

class _AddAnswerSheetState extends State<AddAnswerSheet> {
  late final _text = TextEditingController(text: _first());
  bool _saving = false;
  bool _failed = false;

  /// The answer to the question, else the summary.
  String _first() {
    final sections = AiSection.parseText(widget.answer);
    final body = sections == null
        ? widget.answer.trim()
        : sections.firstWhere((s) => s.body.isNotEmpty).body;
    final text = 'Ask AI: $body';
    return text.length <= AddAnswerSheet.maxLength
        ? text
        : text.substring(0, AddAnswerSheet.maxLength);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    bool ok;
    try {
      ok = await widget.save(_text.text.trim());
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    if (ok) return Navigator.of(context).pop(true);
    setState(() {
      _saving = false;
      _failed = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          8,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          key: const ValueKey('ai-add-sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.only(
                end: NLSheetSpace.close(context),
              ),
              child: Text(
                context.tr('Add to the file'),
                style: type.heading2.copyWith(fontSize: 20, color: c.text),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              context.tr(
                "It is added in your name to the case's discussion, where the case's doctors read it. Change it first if you want.",
              ),
              style: type.small.copyWith(color: c.muted),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('ai-add-text'),
              controller: _text,
              minLines: 5,
              maxLines: 12,
              maxLength: AddAnswerSheet.maxLength,
              onChanged: (_) => setState(() {}),
              style: type.body.copyWith(color: c.text),
              decoration: InputDecoration(
                filled: true,
                fillColor: c.field,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(NewLookMetrics.radius),
                  borderSide: BorderSide(color: c.fieldBorder),
                ),
              ),
            ),
            if (_failed) ...[
              const SizedBox(height: 8),
              NLNotice(
                kind: NLNoticeKind.danger,
                text: context.tr("Couldn't save. Try again."),
              ),
            ],
            const SizedBox(height: 12),
            NLPrimaryButton(
              key: const ValueKey('ai-add-save'),
              icon: Icons.check_rounded,
              arrow: false,
              loading: _saving,
              label: context.tr('Add to the discussion'),
              onPressed: _text.text.trim().isEmpty ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
