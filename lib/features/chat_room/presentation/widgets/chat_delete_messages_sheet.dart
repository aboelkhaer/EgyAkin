import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/app/shared/widgets/ask_first.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/chat_room/presentation/models/chat_message_item.dart';

/// For whom the chosen messages go.
enum ChatDeleteChoice {
  /// All of them, for the reader alone.
  forMe,

  /// Those that can still be taken back go for everyone, the rest for the
  /// reader alone.
  forEveryone,
}

/// Asks before [messages] are deleted and says what happens to each. Null:
/// nothing is deleted.
Future<ChatDeleteChoice?> showChatDeleteMessagesSheet({
  required BuildContext context,
  required List<ChatMessageItem> messages,
}) async {
  final count = messages.length;
  final forEveryone = messages.where((m) => m.canDeleteForEveryone).length;
  final tooOld = messages.any((m) => m.isOutgoing && !m.canDeleteForEveryone);
  final title = count == 1
      ? context.tr(AppStrings.deleteMessageQuestion)
      : context.trCount(AppStrings.deleteMessagesQuestion, count);
  // One that is still on this device was never sent to anyone.
  final unsent = messages.every((m) => int.tryParse(m.id) == null);

  if (forEveryone == 0 || unsent) {
    final onlyForMe = context.tr(
      count == 1
          ? AppStrings.deleteMessageForMeOnly
          : AppStrings.deleteMessagesForMeOnly,
    );
    final sure = await askToDelete(
      context,
      title: title,
      message: unsent
          ? null
          : tooOld
          ? '$onlyForMe ${context.tr(AppStrings.deleteForEveryoneTime)}'
          : onlyForMe,
    );
    return sure ? ChatDeleteChoice.forMe : null;
  }

  return showGeneralDialog<ChatDeleteChoice>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 250),
    transitionBuilder: nlDialogTransition,
    pageBuilder: (dialogContext, _, _) {
      void answer(ChatDeleteChoice? choice) {
        final route = ModalRoute.of(dialogContext);
        if (route?.isCurrent ?? false) Navigator.of(dialogContext).pop(choice);
      }

      final onlyForMe = count - forEveryone;
      return NewLookTheme(
        child: NLDialog(
          key: const ValueKey('chat-delete-choice'),
          title: title,
          icon: Icons.delete_outline_rounded,
          tone: NLDialogTone.danger,
          message: [
            onlyForMe == 0
                ? context.tr(AppStrings.deleteChoice)
                : context
                      .tr(AppStrings.deleteForEveryoneMixed)
                      .replaceAll('{everyone}', '$forEveryone')
                      .replaceAll('{me}', '$onlyForMe'),
            if (tooOld) context.tr(AppStrings.deleteForEveryoneTime),
          ].join(' '),
          secondaryKey: const ValueKey('chat-delete-no'),
          secondaryLabel: context.tr(AppStrings.cancel),
          secondaryLeading: Icons.close_rounded,
          onSecondary: () => answer(null),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NLPrimaryButton(
                key: const ValueKey('chat-delete-everyone'),
                label: context.tr(
                  onlyForMe == 0
                      ? AppStrings.deleteForEveryone
                      : AppStrings.delete,
                ),
                icon: Icons.delete_outline_rounded,
                arrow: false,
                destructive: true,
                height: 50,
                onPressed: () => answer(ChatDeleteChoice.forEveryone),
              ),
              const SizedBox(height: 10),
              NLSecondaryButton(
                key: const ValueKey('chat-delete-me'),
                label: context.tr(
                  onlyForMe == 0
                      ? AppStrings.deleteForMe
                      : AppStrings.deleteAllForMe,
                ),
                icon: Icons.visibility_off_outlined,
                height: 50,
                onPressed: () => answer(ChatDeleteChoice.forMe),
              ),
            ],
          ),
        ),
      );
    },
  );
}
