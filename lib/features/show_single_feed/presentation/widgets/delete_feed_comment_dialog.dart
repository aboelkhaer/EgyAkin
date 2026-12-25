import 'package:egy_akin/app/shared/widgets/ask_first.dart';

import '../../../../exports.dart';

/// Asks before a comment, or a reply to one, is deleted.
Future<void> showDeleteFeedCommentDialog({
  required BuildContext context,
  required VoidCallback onConfirm,
  bool isReply = false,
  int replies = 0,
}) async {
  final sure = await askToDelete(
    context,
    title: context.tr(isReply ? 'Delete this reply?' : 'Delete this comment?'),
    message: [
      if (replies > 0)
        context
            .tr('Its replies ({count}) go with it.')
            .replaceAll('{count}', '$replies'),
      context.tr('It goes for everyone. This cannot be undone.'),
    ].join(' '),
  );
  if (sure) onConfirm();
}
