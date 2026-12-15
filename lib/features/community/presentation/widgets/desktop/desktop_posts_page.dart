import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/community/presentation/widgets/desktop/desktop_community.dart';

/// Desktop frame of a pushed posts list (saved posts, one doctor's posts):
/// breadcrumb and title, the posts at feed width, and the community right
/// column when there is room.
class DesktopPostsPage extends StatelessWidget {
  const DesktopPostsPage({
    super.key,
    required this.title,
    required this.homeDataModel,
    required this.currentDoctorModel,
    required this.posts,
  });

  final String title;
  final HomeModelResponse homeDataModel;
  final DoctorModel currentDoctorModel;

  /// Scrolls on its own; see [listPadding].
  final Widget posts;

  static const EdgeInsetsGeometry listPadding = EdgeInsetsDirectional.only(
    end: DesktopCommunityLayout.scrollbarGutter,
    bottom: AppSpace.xxl,
  );

  static const double _withSide =
      DesktopCommunityLayout.feedWidth +
      AppSpace.xl +
      DesktopCommunityLayout.sideWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final showSide =
            constraints.maxWidth >= DesktopCommunityLayout.sideBreakpoint;
        return AppPageBody(
          title: title,
          scrolls: false,
          maxWidth: showSide ? _withSide : DesktopCommunityLayout.feedWidth,
          breadcrumbs: [
            AppBreadcrumb(
              context.tr(AppStrings.back),
              onTap: () => Navigator.of(context).maybePop(),
            ),
            AppBreadcrumb(title),
          ],
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: posts),
              if (showSide) ...[
                const SizedBox(width: AppSpace.xl),
                SizedBox(
                  width: DesktopCommunityLayout.sideWidth,
                  child: _side(),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _side() {
    return BlocProvider<TrendingCubit>.value(
      value: sl<TrendingCubit>(),
      child: DesktopCommunitySideColumn(
        myGroups: resolveMyGroupsInCommunityCubit(),
        savedCount: homeDataModel.savedPosts,
        onOpenTrend: (tag) => navigatorKey.currentState?.pushNamed(
          AppRoutes.communitySearch,
          arguments: AppRoutesArgs.communitySearchRouteArgs(
            currentDoctorModel: currentDoctorModel,
            homeDataModel: homeDataModel,
            initialValueInSearch: tag,
          ),
        ),
        onOpenGroup: (group) {
          if (group.id == null) return;
          navigatorKey.currentState?.pushNamed(
            AppRoutes.groupDetailsInCommunity,
            arguments: AppRoutesArgs.groupDetailsInCommunityRouteArgs(
              currentDoctorModel: currentDoctorModel,
              homeDataModel: homeDataModel,
              groupId: group.id.toString(),
            ),
          );
        },
        onBrowseGroups: () => navigatorKey.currentState?.pushNamed(
          AppRoutes.allGroupsInCommunity,
          arguments: AppRoutesArgs.allGroupsInCommunityRouteArgs(
            currentDoctorModel: currentDoctorModel,
            homeDataModel: homeDataModel,
            initialTab: 0,
          ),
        ),
        onOpenSaved: () => navigatorKey.currentState?.pushNamed(
          AppRoutes.savedPosts,
          arguments: AppRoutesArgs.savedPostsRouteArgs(
            currentDoctorModel: currentDoctorModel,
            homeDataModel: homeDataModel,
            doctorId: currentDoctorModel.id.toString(),
            doctorName: doctorName(
              firstName: currentDoctorModel.firstName.toString(),
              lastName: currentDoctorModel.lastName.toString(),
              role: homeDataModel.isSyndicateCardRequired.toString(),
            ),
          ),
        ),
      ),
    );
  }
}
