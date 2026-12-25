import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../domain/ai_draft.dart';

/// The AI answered and found nothing for the form: what it heard or read, so
/// the doctor can tell why, and whatever can be done next. Nothing that was
/// recorded or chosen is thrown away before the doctor says so.
class NothingFound extends StatelessWidget {
  const NothingFound({
    super.key,
    required this.draft,
    required this.canKeepFiles,
    required this.onKeepFiles,
    required this.onSendAgain,
    required this.onChange,
    required this.changeLabel,
    required this.changeIcon,
    this.keeping = false,
    this.error,
  });

  final AiDraft draft;
  final bool canKeepFiles;
  final VoidCallback onKeepFiles;
  final VoidCallback onSendAgain;

  /// Back to the microphone, the files or the note.
  final VoidCallback onChange;
  final String changeLabel;
  final IconData changeIcon;
  final bool keeping;
  final String? error;

  @override
  Widget build(BuildContext context) => Column(
    key: const ValueKey('ai-nothing-found'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NLNotice(
        kind: NLNoticeKind.info,
        icon: Icons.search_off_rounded,
        text: context.tr('Nothing new was found. Nothing was changed.'),
      ),
      if (AiHeardText.of(draft) case final heard?) ...[
        const SizedBox(height: 12),
        AiHeardText(text: heard, spoken: draft.isSpoken),
      ],
      const SizedBox(height: 16),
      if (error case final error?) ...[
        NLNotice(kind: NLNoticeKind.danger, text: error),
        const SizedBox(height: 12),
      ],
      if (canKeepFiles) ...[
        NLPrimaryButton(
          key: const ValueKey('ai-keep-files'),
          icon: Icons.inventory_2_outlined,
          arrow: false,
          loading: keeping,
          label: context.tr('Keep the photos and files only'),
          onPressed: keeping ? null : onKeepFiles,
        ),
        const SizedBox(height: 12),
      ],
      NLSecondaryButton(
        key: const ValueKey('ai-nothing-change'),
        icon: changeIcon,
        label: context.tr(changeLabel),
        onPressed: keeping ? null : onChange,
      ),
      const SizedBox(height: 12),
      NLSecondaryButton(
        key: const ValueKey('ai-nothing-again'),
        icon: Icons.refresh_rounded,
        label: context.tr('Send it again'),
        onPressed: keeping ? null : onSendAgain,
      ),
    ],
  );
}

/// The recording in words, or what was read in the photos and files.
class AiHeardText extends StatelessWidget {
  const AiHeardText({super.key, required this.text, required this.spoken});

  final String text;
  final bool spoken;

  /// Null when there is nothing to show, or it is the doctor's own note.
  static String? of(AiDraft draft) {
    final text = draft.sourceText?.trim();
    return text == null || text.isEmpty || draft.inputType == 'text'
        ? null
        : text;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Container(
      key: const ValueKey('ai-heard-text'),
      constraints: const BoxConstraints(maxHeight: 220),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.field,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        border: Border.all(color: c.hairline),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr(spoken ? 'What was heard' : 'What was read'),
              style: type.small.copyWith(color: c.muted),
            ),
            const SizedBox(height: 4),
            NLOwnText(text, style: type.body.copyWith(color: c.text)),
          ],
        ),
      ),
    );
  }
}
