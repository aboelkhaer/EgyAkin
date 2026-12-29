import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/community/presentation/widgets/share_post_sheet.dart';

import '../../../../exports.dart';

class ShareButton extends StatelessWidget {
  final PostCommunityModel feed;

  const ShareButton({super.key, required this.feed});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDarkMode = themeState is ThemeLoaded && themeState.isDarkMode;
        final c = isDarkMode ? NewLookColors.dark : NewLookColors.light;

        return InkWell(
          onTap: () => showSharePostSheet(context: context, feed: feed),
          highlightColor: Colors.transparent,
          splashColor: Colors.transparent,
          borderRadius: BorderRadius.circular(20.r),
          child: Semantics(
            button: true,
            label: context.tr(AppStrings.share),
            excludeSemantics: true,
            child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                child: Align(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: c.background,
                        border: Border.all(color: c.hairline),
                      ),
                      child: Icon(
                        Icons.share_outlined,
                        size: 18,
                        color: c.muted,
                      ),
                    ))),
          ),
        );
      },
    );
  }
}
