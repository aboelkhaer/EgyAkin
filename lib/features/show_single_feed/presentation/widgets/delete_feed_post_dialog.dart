import 'package:egy_akin/app/shared/widgets/ask_first.dart';

import '../../../../exports.dart';

/// Asks before a post is deleted and says what goes with it.
Future<void> showDeleteFeedPostDialog({
  required BuildContext context,
  required PostCommunityModel? post,
  required VoidCallback onConfirm,
}) async {
  final comments = post?.commentsCount ?? 0;
  final likes = post?.likesCount ?? 0;
  final sure = await askToDelete(
    context,
    title: context.tr('Delete this post?'),
    message: [
      if (comments > 0 || likes > 0)
        context
            .tr('Its comments ({comments}) and likes ({likes}) go with it.')
            .replaceAll('{comments}', '$comments')
            .replaceAll('{likes}', '$likes'),
      context.tr('It goes for everyone. This cannot be undone.'),
    ].join(' '),
  );
  if (sure) onConfirm();
}
