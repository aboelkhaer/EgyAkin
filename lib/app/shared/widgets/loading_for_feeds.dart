import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';

class ShimmerLoadingFeeds extends StatelessWidget {
  final int? numberOfShimmer;

  const ShimmerLoadingFeeds({
    super.key,
    this.numberOfShimmer,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) => NLSkeleton(
        kind: NLSkeletonKind.cards,
        count: numberOfShimmer ?? 5,
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        isDark: themeState is ThemeLoaded && themeState.isDarkMode,
      ),
    );
  }
}
