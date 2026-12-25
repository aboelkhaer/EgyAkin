import 'package:egy_akin/app/constants/app_tokens.dart';

import '../../../../exports.dart';

/// Comments on a post: a bubble and how many. The same on a card in a list
/// and on the post's own page.
class PostCommentAction extends StatelessWidget {
  const PostCommentAction({
    super.key,
    required this.count,
    required this.onTap,
  });

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final muted = context.tokens.muted;
    return Semantics(
      button: true,
      label: '${context.tr(AppStrings.comment)} $count',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.mode_comment_outlined, color: muted, size: 20.sp),
              SizedBox(width: 5.w),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  height: 1.1,
                  color: muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Saves a post, or takes it out of the saved ones.
class PostSaveAction extends StatelessWidget {
  const PostSaveAction({super.key, required this.isSaved, required this.onTap});

  final bool isSaved;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: isSaved,
      label: context.tr('Save post'),
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10.r),
        highlightColor: Colors.transparent,
        splashColor: Colors.transparent,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSaved ? t.primarySoft : Colors.transparent,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Icon(
            isSaved ? Icons.bookmark : Icons.bookmark_outline,
            size: 20.sp,
            color: isSaved ? t.primaryText : t.muted,
          ),
        ),
      ),
    );
  }
}
