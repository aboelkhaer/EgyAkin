import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';

import '../../exports.dart';

class CustomOutlineBotton extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData? icon;
  final String title;
  final bool isFlatBotton;
  final bool isDisable;
  const CustomOutlineBotton({
    super.key,
    required this.onPressed,
    this.isFlatBotton = false,
    this.isDisable = false,
    this.icon,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    // Desktop: secondary button. Taps go through as on the phone, where
    // isDisable does not block them either.
    if (context.isDesktopLayout) {
      return AppButton.secondary(
        label: title,
        icon: icon,
        onPressed: onPressed,
      );
    }
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDarkMode = themeState is ThemeLoaded && themeState.isDarkMode;
        return SizedBox(
          // width: double.infinity,
          height: 40.h,
          child: OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
                foregroundColor: isFlatBotton ? Colors.grey.shade200 : null,
                side: isDarkMode
                    ? BorderSide.none
                    : BorderSide(
                        width: 2.0,
                        color:
                            isFlatBotton ? AppColors.subBG : AppColors.brand(context),
                      ),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            child: _label(
              Text(
                title,
                style: TextStyle(
                    color:
                        isFlatBotton ? Colors.grey.shade600 : AppColors.brand(context),
                    fontSize: 12.sp),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _label(Text words) =>
      icon == null ? words : NLIconLabel(icon: icon!, child: words);
}
