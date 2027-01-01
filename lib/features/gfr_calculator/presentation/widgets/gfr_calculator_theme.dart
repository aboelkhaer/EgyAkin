import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

/// Light/dark palette tuned for the GFR calculator screen.
class GfrCalculatorTheme {
  final bool isDarkMode;

  const GfrCalculatorTheme(this.isDarkMode);

  static GfrCalculatorTheme of(BuildContext context) {
    final state = context.read<ThemeBloc>().state;
    final isDark = state is ThemeLoaded && state.isDarkMode;
    return GfrCalculatorTheme(isDark);
  }

  NewLookColors get colors =>
      isDarkMode ? NewLookColors.dark : NewLookColors.light;

  Color get scaffoldBg => colors.background;

  Color get cardBg => isDarkMode ? AppColors.darkCardBG : Colors.white;

  Color get surfaceBg =>
      isDarkMode ? AppColors.darkSurface : const Color(0xFFE9EBF0);

  Color get inputFill =>
      isDarkMode ? AppColors.darkSurface : Colors.white;

  Color get border => colors.hairline.withValues(alpha: .8);

  Color get borderStrong => colors.border;

  Color get title => colors.text;

  Color get subtitle => colors.muted;

  Color get selectedFill =>
      colors.accent.withValues(alpha: isDarkMode ? .16 : .07);

  List<BoxShadow>? get cardShadow => homeShadow(colors);
}
