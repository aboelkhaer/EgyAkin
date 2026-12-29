import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/features/community/presentation/widgets/post_actions.dart';
import 'package:egy_akin/app/shared/widgets/page_arrows.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../../exports.dart';

class ImagesInPostCard extends StatefulWidget {
  final PostCommunityModel feed;
  final HomeModelResponse homeDataModel;
  final DoctorModel currentDoctorModel;
  final String showPostFrom;

  const ImagesInPostCard({
    super.key,
    required this.feed,
    required this.homeDataModel,
    required this.currentDoctorModel,
    required this.showPostFrom,
  });

  @override
  _ImagesInPostCardState createState() => _ImagesInPostCardState();
}

class _ImagesInPostCardState extends State<ImagesInPostCard> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final feed = widget.feed;
    final homeDataModel = widget.homeDataModel;
    final currentDoctorModel = widget.currentDoctorModel;
    final desktop = context.isDesktopLayout;
    final c = postActionColors(context);
    final height = desktop ? 180.h : 240.0;

    return feed.mediaPath == null || feed.mediaPath!.isEmpty
        ? const SizedBox.shrink()
        : Semantics(
            button: true,
            label: context.tr('Open the post'),
            child: GestureDetector(
              onTap: () {
                navigatorKey.currentState?.pushNamed(
                  AppRoutes.showSingleFeed,
                  arguments: AppRoutesArgs.showSingleFeedRouteArgs(
                    homeDataModel: homeDataModel,
                    currentDoctorModel: currentDoctorModel,
                    feed: feed,
                    isComeFromNotification: false,
                    feedId: '',
                    showPostFrom: widget.showPostFrom,
                  ),
                );
              },
              child: Container(
                margin: desktop
                    ? EdgeInsets.zero
                    : const EdgeInsets.fromLTRB(14, 0, 14, 12),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(desktop ? 14.r : 14),
                ),
                foregroundDecoration: desktop
                    ? null
                    : BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: c.hairline),
                      ),
                child: SizedBox(
                  height: height,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      PageView.builder(
                        controller: _pageController,
                        itemCount: feed.mediaPath!.length,
                        itemBuilder: (context, index) {
                          final imageUrl = feed.mediaPath![index];
                          if (imageUrl.isEmpty) {
                            return const Placeholder();
                          }
                          return LayoutBuilder(
                            builder: (context, constraints) {
                              final w = constraints.maxWidth.isFinite
                                  ? constraints.maxWidth
                                  : MediaQuery.sizeOf(context).width;
                              // The whole picture: an ECG must not be cut.
                              return ColoredBox(
                                color: desktop
                                    ? context.tokens.surfaceMuted
                                    : c.segmentTrack,
                                child: CustomCachedNetworkImage(
                                  imageUrl: imageUrl,
                                  width: w,
                                  height: height,
                                  fit: BoxFit.contain,
                                  showLoaderPlaceholder: false,
                                ),
                              );
                            },
                          );
                        },
                      ),
                      Positioned.fill(
                        child: PageArrows(
                          controller: _pageController,
                          count: feed.mediaPath!.length,
                          size: 18,
                        ),
                      ),
                      if (!desktop && feed.mediaPath!.length > 1)
                        PositionedDirectional(
                          top: 10,
                          end: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: .6),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.photo_library_outlined,
                                  size: 13,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${feed.mediaPath!.length}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (feed.mediaPath!.length > 1)
                        Positioned(
                          bottom: 8,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 8.w,
                              vertical: 5.h,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.55),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.35),
                                width: 0.8,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.35),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: SmoothPageIndicator(
                              controller: _pageController,
                              count: feed.mediaPath!.length,
                              effect: WormEffect(
                                activeDotColor: Colors.white,
                                dotColor: Colors.white.withOpacity(0.45),
                                dotHeight: 7,
                                dotWidth: 7,
                                spacing: 6,
                              ),
                            ),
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
