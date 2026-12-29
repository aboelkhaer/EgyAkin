import 'package:egy_akin/app/theme/new_look/new_look.dart';
import '../../../../../../exports.dart';

class LoadingForGroupRow extends StatelessWidget {
  final int count;
  final bool isTrends;
  const LoadingForGroupRow({
    super.key,
    this.count = 3,
    this.isTrends = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) => NLSkeleton(
        kind: isTrends ? NLSkeletonKind.rows : NLSkeletonKind.people,
        count: count,
        padding: EdgeInsets.zero,
        isDark: themeState is ThemeLoaded && themeState.isDarkMode,
      ),
    );
  }
}
