import 'package:egy_akin/app/shared/widgets/ask_first.dart';

import '../../../../exports.dart';

/// Asks before a comment on a patient's file, or an older post, is deleted.
Future<void> showDeleteCommentDialog({
  required BuildContext context,
  required VoidCallback onConfirm,
}) async {
  final sure = await askToDelete(
    context,
    title: context.tr('Delete this comment?'),
    message: context.tr('It goes for everyone. This cannot be undone.'),
  );
  if (sure) onConfirm();
}
