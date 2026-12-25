import 'package:egy_akin/app/shared/widgets/ask_first.dart';
import 'package:egy_akin/exports.dart';

/// Asks before messages are deleted.
///
/// [deleteForMeOnly]: the messages of others, hidden for this doctor only.
/// False for the doctor's own, which go for everyone in the chat.
Future<bool> showChatDeleteMessagesSheet({
  required BuildContext context,
  required int count,
  bool deleteForMeOnly = false,
}) =>
    askToDelete(
      context,
      title: count == 1
          ? context.tr(AppStrings.deleteMessageQuestion)
          : context
              .tr(AppStrings.deleteMessagesQuestion)
              .replaceAll('{count}', '$count'),
      message: context.tr(switch ((deleteForMeOnly, count == 1)) {
        (true, true) => AppStrings.deleteMessageForMeOnly,
        (true, false) => AppStrings.deleteMessagesForMeOnly,
        (false, true) => AppStrings.deleteMessageForEveryone,
        (false, false) => AppStrings.deleteMessagesForEveryone,
      }),
    );
