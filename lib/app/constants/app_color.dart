import '../../exports.dart';

/// App-wide colours. Since the new identity (2026-12) these are the
/// new-look tokens (see `NewLookColors`); names are kept so every screen
/// picks them up without edits.
class AppColors {
  // Light theme colors
  /// Brand red (new-look accent).
  static const Color primary = Color(0xFFC3122F);

  /// Neutral tint behind chips and selected items (was light purple).
  static const Color subBG = Color(0xFFEFE9DE);
  static const Color scaffoldBG = Color(0xFFFBF8F2);
  static const Color description = Color(0xFF6A6470);
  static const Color title = Color(0xFF16131A);
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color transparent = Colors.transparent;

  // Dark theme colors
  /// Brand red for dark mode: deep enough for white text on it.
  static const Color darkPrimary = Color(0xFFE23B52);
  static const Color darkSubBG = Color(0xFF3A3337);
  static const Color darkScaffoldBG = Color(0xFF2A2527);
  static const Color darkDescription = Color(0xFFC4B8B4);
  static const Color darkTitle = Color(0xFFF7F1EA);
  static const Color darkCardBG = Color(0xFF342E31);
  static const Color darkSurface = Color(0xFF3A3337);
  static const Color darkBorder = Color(0xFF564C51);
}
