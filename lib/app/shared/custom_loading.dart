import 'package:egy_akin/app/theme/new_look/new_look.dart';
import '../../exports.dart';

class ShimmerLoadingPatientsCards extends StatelessWidget {
  final bool ishorizontal;
  final int? numberOfShimmer;
  final bool isTopDoctor;
  final bool isFeedsComments;
  const ShimmerLoadingPatientsCards({
    super.key,
    required this.ishorizontal,
    this.numberOfShimmer,
    this.isTopDoctor = false,
    this.isFeedsComments = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDarkMode = themeState is ThemeLoaded && themeState.isDarkMode;
        if (ishorizontal) {
          return NewLookTheme(
            isDark: isDarkMode,
            child: SizedBox(
              height: 140,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                physics: const NeverScrollableScrollPhysics(),
                itemCount: numberOfShimmer ?? 5,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (_, _) => SizedBox(
                  width: isTopDoctor ? 140 : 240,
                  child: const NLSkeletonBlock(140),
                ),
              ),
            ),
          );
        }
        return NLSkeleton(
          kind: NLSkeletonKind.people,
          count: numberOfShimmer ?? 6,
          framed: !isFeedsComments,
          isDark: isDarkMode,
        );
      },
    );
  }
}
