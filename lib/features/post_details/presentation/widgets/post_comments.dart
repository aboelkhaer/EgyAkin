import 'package:egy_akin/app/theme/new_look/new_look.dart';
import '../../../../exports.dart';

class PostComments extends StatelessWidget {
  final PostDetailsCubit cubit;
  final DoctorModel currentDoctorModel;
  final String currentDoctorRole;
  final HomeModelResponse homeDataModel;
  const PostComments({
    super.key,
    required this.cubit,
    required this.currentDoctorModel,
    required this.currentDoctorRole,
    required this.homeDataModel,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PostDetailsCubit, PostDetailsState>(
        builder: (context, state) {
      return state.maybeWhen(
        orElse: () {
          return const ShimmerLoadingPatientsCards(
            ishorizontal: false,
            numberOfShimmer: 2,
          );
        },
        loaded: (comments) {
          return Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: context.nl.accent.withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 17,
                      color: context.nl.accent,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      '${context.tr('Comments')}:',
                      style: context.nlType.label.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: context.nl.text,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    comments.length.toString(),
                    style: context.nlType.label.copyWith(
                      fontSize: 13,
                      color: context.nl.muted,
                    ),
                  ),
                ],
              ),
              SizedBox(
                width: double.infinity,
                // height: double.maxFinite,
                child: ListView.builder(
                  itemCount: comments.length,
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(top: 12),
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    return CommentCard(
                      commentModel: comments[index],
                      currentDoctorModel: currentDoctorModel,
                      currentDoctorRole: currentDoctorRole,
                      homeDataModel: homeDataModel,
                      onDelete: () {
                        cubit.deletePostComment(comments[index].id.toString());
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      );
    });
  }
}
