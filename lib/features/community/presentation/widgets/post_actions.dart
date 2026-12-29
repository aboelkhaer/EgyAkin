import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';

/// The new-look colours for the app's light or dark setting.
NewLookColors postActionColors(BuildContext context) {
  try {
    final state = context.watch<ThemeBloc>().state;
    return state is ThemeLoaded && state.isDarkMode
        ? NewLookColors.dark
        : NewLookColors.light;
  } catch (_) {
    return context.nl;
  }
}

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
    final c = postActionColors(context);
    return Semantics(
      button: true,
      label: '${context.tr(AppStrings.comment)} $count',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: 44,
          alignment: Alignment.center,
          child: Container(
            height: 36,
            padding: const EdgeInsetsDirectional.fromSTEB(11, 0, 12, 0),
            decoration: BoxDecoration(
              color: c.background,
              borderRadius: BorderRadius.circular(NewLookMetrics.pillRadius),
              border: Border.all(color: c.hairline),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.chat_bubble_outline_rounded,
                  color: c.muted,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  '$count',
                  style: context.nlType.label.copyWith(
                    fontSize: 13.5,
                    height: 1.1,
                    color: c.muted,
                  ),
                ),
              ],
            ),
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
    final c = postActionColors(context);
    return Semantics(
      button: true,
      selected: isSaved,
      label: context.tr('Save post'),
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          width: 44,
          height: 44,
          alignment: AlignmentDirectional.centerEnd,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSaved
                  ? c.accent.withValues(alpha: c.isDark ? .18 : .09)
                  : c.background,
              border: Border.all(
                color: isSaved ? c.accent.withValues(alpha: .25) : c.hairline,
              ),
            ),
            child: Icon(
              isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              size: 19,
              color: isSaved ? c.accent : c.muted,
            ),
          ),
        ),
      ),
    );
  }
}
