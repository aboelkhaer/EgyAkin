import '../../exports.dart';
import '../theme/new_look/new_look_colors.dart';

/// App-wide colours. Since the new identity (2026-12) these are the
/// new-look tokens (see `NewLookColors`); names are kept so every screen
/// picks them up without edits.
class AppColors {
  /// Brand colour for the current mode: wine black in light, wine red in
  /// dark (wine black would vanish on the dark page).
  /// Colours of the main-button gradient (wine black shaded to red) for the
  /// current mode; same as `NewLookColors.primaryGradient`.
  static List<Color> brandGradientColors(BuildContext context) =>
      (Theme.of(context).brightness == Brightness.dark
              ? NewLookColors.dark
              : NewLookColors.light)
          .primaryGradient
          .colors;

  static Color brand(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? darkPrimary : primary;

  // Light theme colors
  /// Wine black: black mixed with the brand red. Buttons, links, icons.
  static const Color primary = Color(0xFF41131F);

  /// Brand red for links and hashtags, so they stand out from body text.
  static const Color accent = Color(0xFFC3122F);
  static const Color darkAccent = Color(0xFFFF6B7C);

  /// Delete, block, remove (light mode).
  static const Color destructive = Color(0xFF8E1426);

  /// Neutral tint behind chips and selected items (was light purple).
  static const Color subBG = Color(0xFFEFE9DE);
  static const Color scaffoldBG = Color(0xFFFBF8F2);
  static const Color description = Color(0xFF6A6470);
  static const Color title = Color(0xFF16131A);
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color transparent = Colors.transparent;

  // Dark theme colors
  /// Wine red for dark mode: light enough to read on the dark page and
  /// deep enough for white text on it.
  static const Color darkPrimary = Color(0xFFD2566A);
  /// Wine for text on dark surfaces; darkPrimary is a fill and reads at
  /// only ~3.3:1 as text on #342E31. Same as the dark primaryText token.
  static const Color darkPrimaryText = Color(0xFFFF6B7C);

  /// Delete, block, remove (dark mode).
  static const Color darkDestructive = Color(0xFFB3283D);
  static const Color darkSubBG = Color(0xFF3A3337);
  static const Color darkScaffoldBG = Color(0xFF2A2527);
  static const Color darkDescription = Color(0xFFC4B8B4);
  static const Color darkTitle = Color(0xFFF7F1EA);
  static const Color darkCardBG = Color(0xFF342E31);
  static const Color darkSurface = Color(0xFF3A3337);
  static const Color darkBorder = Color(0xFF564C51);
}
