import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart'
    show HomeSurface;
import '../../../../exports.dart';

class PostDetailsScreen extends StatefulWidget {
  final PostModel postModel;
  final DoctorModel currentDoctorModel;
  final bool accountVerification;
  final String isSyndicateCardRequired;
  final String currentDoctorRole;
  final HomeModelResponse homeDataModel;
  const PostDetailsScreen({
    super.key,
    required this.postModel,
    required this.currentDoctorModel,
    required this.accountVerification,
    required this.isSyndicateCardRequired,
    required this.currentDoctorRole,
    required this.homeDataModel,
  });

  @override
  State<PostDetailsScreen> createState() => _PostDetailsScreenState();
}

class _PostDetailsScreenState extends State<PostDetailsScreen> {
  @override
  void initState() {
    context
        .read<PostDetailsCubit>()
        .getPostComments(widget.postModel.id.toString());
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final cubit = context.read<PostDetailsCubit>();
    if (!cubit.isClosed && cubit.postDetailsScrollController.hasClients) {
      cubit.postDetailsScrollController.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    PostDetailsCubit cubit = PostDetailsCubit.get(context);
    Size size = MediaQuery.of(context).size;
    final c = context.nl;
    final desktop = context.isDesktopLayout;
    return Scaffold(
      backgroundColor: desktop ? null : c.background,
      appBar: desktop
          ? AppBar()
          : NLWineAppBar(title: context.tr(AppStrings.post)),
      body: Stack(
        fit: StackFit.expand,
        children: [
          RefreshIndicator(
            onRefresh: () =>
                cubit.getPostComments(widget.postModel.id.toString()),
            color: AppColors.brand(context),
            child: SingleChildScrollView(
              controller: cubit.postDetailsScrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  HomeSurface(
                    child: Column(
                      children: [
                        Semantics(
                          button: true,
                          label: context.tr('Open photo'),
                          child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              FullScreenImage.route(
                                imageUrl: widget.postModel.image.toString(),
                              ),
                            );
                          },
                          child: Hero(
                            tag: 'postImage${widget.postModel.id}',
                            child: CachedNetworkImage(
                              memCacheWidth: CustomCachedNetworkImage.sharedMemCacheWidth(context),
                              imageUrl: widget.postModel.image.toString(),
                              width: double.infinity,
                              fadeInCurve: Curves.easeIn,
                              height: 160.h,
                              fit: BoxFit.cover,
                              placeholder: (context, url) =>
                                  Lottie.asset(AppImages.imageLoader),
                              errorWidget: (context, url, error) {
                                return Container(
                                  color: c.segmentTrack,
                                  child: Center(
                                    child: Icon(
                                      Icons.error_outline,
                                      color: AppColors.brand(context),
                                      size: 40.0,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              PostTitle(title: widget.postModel.title.toString()),
                              const SizedBox(height: 6),
                              PostDate(date: widget.postModel.updatedAt.toString()),
                              const SizedBox(height: 14),
                              PostContent(
                                  content: widget.postModel.content.toString()),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  PostComments(
                    cubit: cubit,
                    currentDoctorModel: widget.currentDoctorModel,
                    currentDoctorRole: widget.currentDoctorRole,
                    homeDataModel: widget.homeDataModel,
                  ),
                  SizedBox(height: 100.h),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: NewLookFields(
              child: AddCommentField(
                size: size,
                cubit: cubit,
                currentDoctorModel: widget.currentDoctorModel,
                accountVerification: widget.homeDataModel.verified ?? false,
                postModel: widget.postModel,
                isSyndicateCardRequired:
                    widget.homeDataModel.isSyndicateCardRequired.toString(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
