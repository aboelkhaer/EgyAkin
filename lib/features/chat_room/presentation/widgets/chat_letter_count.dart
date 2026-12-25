import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/app/shared/widgets/hashtag_text_editing_controller.dart';
import 'package:egy_akin/features/chat/data/services/chat_outbox.dart';
import 'package:intl/intl.dart' show NumberFormat;

/// Over the message box, once the message comes near the longest one a chat
/// takes: how many letters it has, and that it cannot go when it has more.
class ChatLetterCount extends StatelessWidget {
  const ChatLetterCount({super.key, required this.controller});

  final HashtagTextEditingController controller;

  static const _near = ChatOutbox.maxLetters - 500;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      // Never fewer units than letters, so most messages stop here.
      if (controller.text.length <= _near) return const SizedBox.shrink();
      final letters = ChatOutbox.lettersOf(controller.written.sent);
      if (letters <= _near) return const SizedBox.shrink();
      final t = context.tokens;
      final over = letters > ChatOutbox.maxLetters;
      final style = AppText.caption.copyWith(color: over ? t.danger : t.muted);
      final digits = NumberFormat.decimalPattern('en');
      return Padding(
        key: const ValueKey('chat-letter-count'),
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
        child: Row(
          children: [
            Icon(
              over ? Icons.error_outline_rounded : Icons.short_text_rounded,
              size: 16,
              color: style.color,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: over
                  ? Semantics(
                      liveRegion: true,
                      child: Text(
                        context.tr(AppStrings.chatMessageTooLong),
                        style: style,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            const SizedBox(width: 8),
            Text(
              '${digits.format(letters)} / ${digits.format(ChatOutbox.maxLetters)}',
              textDirection: TextDirection.ltr,
              style: style,
            ),
          ],
        ),
      );
    },
  );
}
