import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';

import '../../exports.dart';

class CustomElevatedButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isDisable;
  final bool isDelete;
  final IconData? icon;
  final bool hasIcon;
  final String title;
  final Color? color;
  const CustomElevatedButton({
    super.key,
    required this.onPressed,
    this.hasIcon = false,
    this.icon,
    this.isDelete = false,
    required this.title,
    this.isDisable = false,
    this.color,
  });

  IconData? get _shownIcon => icon ?? (hasIcon ? Icons.date_range : null);

  @override
  Widget build(BuildContext context) {
    // Desktop: 44px button as wide as its label.
    if (context.isDesktopLayout) {
      return AppButton(
        label: title,
        icon: _shownIcon,
        variant: isDelete ? AppButtonVariant.danger : AppButtonVariant.primary,
        onPressed: isDisable ? null : onPressed,
      );
    }
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDarkMode = themeState is ThemeLoaded && themeState.isDarkMode;

        return SizedBox(
          height: 40.h,
          
          child: ElevatedButton(
            onPressed: isDisable ? null : onPressed,
            style: ElevatedButton.styleFrom(
                // Wine black (dark: wine red); delete actions a darker red.
                backgroundColor: color ??
                    (isDelete
                        ? (isDarkMode
                            ? AppColors.darkDestructive
                            : AppColors.destructive)
                        : isDarkMode
                            ? AppColors.darkPrimary
                            : AppColors.primary),
                // Main buttons: wine black shaded to the brand red.
                backgroundBuilder: color != null || isDelete
                    ? null
                    : nlGradientBackground(
                        (isDarkMode ? NewLookColors.dark : NewLookColors.light)
                            .primaryGradient,
                      ),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _shownIcon != null
                    ? Row(
                        children: [
                          Icon(
                            _shownIcon,
                            size: 16.sp,
                            color: isDisable
                                ? Colors.grey.shade600
                                : isDarkMode
                                    ? AppColors.darkTitle
                                    : Colors.white,
                          ),
                          SizedBox(
                            width: 3.w,
                          )
                        ],
                      )
                    : const SizedBox.shrink(),
                Flexible(
                    child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.bold,
                    color: isDisable
                        ? Colors.grey.shade600
                        : isDarkMode
                            ? AppColors.darkTitle
                            : Colors.white,
                  ),
                )),
              ],
            ),
          ),
        );
      },
    );
  }
}
