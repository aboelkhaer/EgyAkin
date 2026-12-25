import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/app/shared/functions/chat_text_direction.dart';
import 'package:egy_akin/features/chat/data/services/chat_drafts.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_message_item.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_pending_send_store.dart';
import 'package:egy_akin/features/inbox/data/models/inbox_thread.dart';

/// The last line of a chat in the chats list. It says first what of the
/// doctor's own is still on this device, a message that was not sent or a
/// draft, and otherwise shows [child].
class InboxKeptLine extends StatelessWidget {
  const InboxKeptLine({
    super.key,
    required this.thread,
    required this.style,
    required this.child,
  });

  final InboxThread thread;
  final TextStyle style;
  final Widget child;

  static final _changes = Listenable.merge([
    ChatPendingSendStore.instance,
    ChatDrafts.instance,
  ]);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _changes,
    builder: (context, _) {
      final chatType = thread.resolvedChatType;
      final contextId = thread.resolvedContextId;
      if (chatType == null || contextId == null || thread.hasPeerActivity) {
        return child;
      }
      // One on its way out right now is not worth a word.
      final unsent = ChatPendingSendStore.instance
          .entriesFor(chatType: chatType, contextId: contextId)
          .where((entry) => entry.status != ChatMessageStatus.sending)
          .lastOrNull;
      if (unsent != null) {
        final words = unsent.shownText;
        final label = context.tr(AppStrings.chatNotSent);
        return _line(
          context,
          Icons.error_outline_rounded,
          words == null ? label : '$label: ',
          words,
        );
      }
      final draft = ChatDrafts.instance.of(chatType, contextId);
      if (draft == null) return child;
      return _line(
        context,
        Icons.edit_outlined,
        '${context.tr(AppStrings.draft)}: ',
        draft.text.trim(),
      );
    },
  );

  Widget _line(
    BuildContext context,
    IconData icon,
    String label,
    String? words,
  ) {
    final mark = style.copyWith(
      color: context.tokens.danger,
      fontWeight: FontWeight.w600,
    );
    return Row(
      key: const ValueKey('inbox-kept-line'),
      children: [
        Icon(icon, size: 14, color: mark.color),
        const SizedBox(width: 4),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: label, style: mark),
                if (words != null)
                  TextSpan(
                    text: ChatTextDirection.isolate(
                      words.replaceAll(RegExp(r'\s+'), ' '),
                    ),
                  ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ],
    );
  }
}
