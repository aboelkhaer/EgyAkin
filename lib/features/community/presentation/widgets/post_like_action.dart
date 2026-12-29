import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/group_members/presentation/pages/group_members_screen.dart';

import '../../../../exports.dart';

/// Heart toggles like; the count chip opens the likers sheet (never toggles like).
class PostLikeAction extends StatelessWidget {
  final bool isLiked;
  final int likesCount;
  final bool isDark;
  final VoidCallback onToggleLike;
  final HomeModelResponse homeDataModel;
  final DoctorModel currentDoctorModel;
  final String postId;

  const PostLikeAction({
    super.key,
    required this.isLiked,
    required this.likesCount,
    required this.isDark,
    required this.onToggleLike,
    required this.homeDataModel,
    required this.currentDoctorModel,
    required this.postId,
  });

  void _openLikers(BuildContext context) {
    if (likesCount <= 0) return;
    // Grow with likers; stay compact for 1–2 so there’s no huge empty gap.
    final heightFactor =
        (0.28 + (likesCount * 0.075)).clamp(0.30, 0.72).toDouble();
    showCustomBottomSheet(
      context: context,
      heightFactor: heightFactor,
      builder: (context) {
        return BlocProvider(
          create: (context) => GroupMembersCubit(
            sl(),
            sl(),
            sl(),
            sl(),
          ),
          child: GroupMembersScreen(
            groupId: '',
            currentDoctorModel: currentDoctorModel,
            homeDataModel: homeDataModel,
            postId: postId,
            isPostLikes: true,
            ownerId: '',
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = isDark ? NewLookColors.dark : NewLookColors.light;
    final ink = isLiked ? c.accent : c.muted;

    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          top: 4,
          bottom: 4,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              color: isLiked
                  ? c.accent.withValues(alpha: isDark ? .18 : .09)
                  : c.background,
              borderRadius: BorderRadius.circular(NewLookMetrics.pillRadius),
              border: Border.all(
                color: isLiked ? c.accent.withValues(alpha: .25) : c.hairline,
              ),
            ),
          ),
        ),
        SizedBox(
          height: 44,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                button: true,
                selected: isLiked,
                label: context.tr(AppStrings.likeTag),
                excludeSemantics: true,
                child: GestureDetector(
                  onTap: onToggleLike,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 6, 0),
                    child: Icon(
                      isLiked
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      size: 19,
                      color: ink,
                    ),
                  ),
                ),
              ),
              // The count opens who liked; with no likes it likes.
              GestureDetector(
                onTap: likesCount > 0
                    ? () => _openLikers(context)
                    : onToggleLike,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 13),
                  child: Center(
                    child: Text(
                      '$likesCount',
                      style: context.nlType.label.copyWith(
                        fontSize: 13.5,
                        height: 1.1,
                        color: ink,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
