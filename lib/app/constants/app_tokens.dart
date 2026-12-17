import 'package:egy_akin/app/theme/new_look/new_look_colors.dart';
import 'package:flutter/material.dart';

/// Design tokens for the desktop layout (windows ≥ 900px wide).
///
/// Every size here is a fixed logical pixel: desktop widgets never use
/// ScreenUtil's `.w`, `.h` or `.sp`. Colours come in a light and a dark set;
/// read them with `AppTokens.colorsOf(context)` or `context.tokens`.
abstract final class AppTokens {
  /// Since the new identity the light and dark palettes are the new-look
  /// tokens; a custom `NewLookColors` set in the theme is mapped too.
  static AppPalette colorsOf(BuildContext context) {
    final theme = Theme.of(context);
    final nl = theme.extension<NewLookColors>();
    if (nl != null &&
        !identical(nl, NewLookColors.light) &&
        !identical(nl, NewLookColors.dark)) {
      return AppPalette.fromNewLook(nl);
    }
    if (nl != null) {
      return nl.isDark ? AppPalette.dark : AppPalette.light;
    }
    return theme.brightness == Brightness.dark
        ? AppPalette.dark
        : AppPalette.light;
  }
}

/// Spacing scale.
abstract final class AppSpace {
  /// Gap between an icon and its label.
  static const double xs = 4;

  /// Padding inside controls.
  static const double sm = 8;

  /// Gaps between list items.
  static const double md = 12;

  /// Card padding.
  static const double lg = 16;

  /// Gaps between cards.
  static const double xl = 20;

  /// Page gutter.
  static const double xxl = 32;
}

/// Corner radii.
abstract final class AppRadius {
  /// Buttons, fields, segmented controls.
  static const double control = 10;

  /// Cards and panels.
  static const double card = 16;

  /// Pills, chips, badges.
  static const double pill = 99;
}

/// Control heights.
abstract final class AppSize {
  /// Default button and field height.
  static const double control = 44;

  /// Compact button inside list and table rows.
  static const double controlSmall = 36;

  /// Sidebar item height.
  static const double navItem = 42;
}

/// Type scale. Colours are left out so callers pick them from the palette.
abstract final class AppText {
  static const TextStyle pageTitle = TextStyle(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    height: 1.15,
  );
  static const TextStyle cardTitle = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );
  static const TextStyle body = TextStyle(fontSize: 15, height: 1.45);
  static const TextStyle table = TextStyle(fontSize: 14, height: 1.45);
  static const TextStyle secondary = TextStyle(fontSize: 13, height: 1.45);
  static const TextStyle caption = TextStyle(fontSize: 12, height: 1.4);
  static const TextStyle kpi = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.w700,
    height: 1.1,
  );
  static const TextStyle button = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );
  static const TextStyle buttonSmall = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.2,
  );
}

/// The colour set of the Components sheet, for one brightness.
@immutable
class AppPalette {
  const AppPalette({
    required this.primary,
    required this.onPrimary,
    required this.primaryText,
    required this.primarySoft,
    required this.primaryBorder,
    required this.primaryDisabled,
    required this.page,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.inputBorder,
    required this.divider,
    required this.ink,
    required this.inkSoft,
    required this.muted,
    required this.rowHover,
    required this.success,
    required this.successSoft,
    required this.successText,
    required this.warning,
    required this.warningSoft,
    required this.warningText,
    required this.danger,
    required this.dangerSoft,
    required this.dangerBorder,
    required this.info,
    required this.infoSoft,
    required this.infoText,
  });

  final Color primary;
  final Color onPrimary;

  /// Primary colour for text and icons on light surfaces.
  final Color primaryText;

  /// Selected nav item, chip and avatar fill.
  final Color primarySoft;

  /// Border of tinted buttons.
  final Color primaryBorder;
  final Color primaryDisabled;

  /// Window background behind cards.
  final Color page;

  /// Cards, sidebar, inputs.
  final Color surface;

  /// Table header, segmented track.
  final Color surfaceMuted;

  /// Card borders.
  final Color border;

  /// Field and secondary-button borders.
  final Color inputBorder;

  /// Lines between rows.
  final Color divider;

  /// Main text.
  final Color ink;

  /// Body text on cards, labels.
  final Color inkSoft;

  /// Secondary text, captions.
  final Color muted;
  final Color rowHover;

  final Color success;
  final Color successSoft;
  final Color successText;
  final Color warning;
  final Color warningSoft;
  final Color warningText;
  final Color danger;
  final Color dangerSoft;
  final Color dangerBorder;
  final Color info;
  final Color infoSoft;
  final Color infoText;

  static const AppPalette light = AppPalette(
    primary: Color(0xFF41131F),
    onPrimary: Color(0xFFFFFFFF),
    primaryText: Color(0xFFC3122F),
    primarySoft: Color(0xFFEFE9DE),
    primaryBorder: Color(0xFFCFC6B6),
    primaryDisabled: Color(0xFFCFC6B6),
    page: Color(0xFFFBF8F2),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFEFE9DE),
    border: Color(0xFFE4DCCD),
    inputBorder: Color(0xFF948A7B),
    divider: Color(0xFFE4DCCD),
    ink: Color(0xFF16131A),
    inkSoft: Color(0xFF16131A),
    muted: Color(0xFF6A6470),
    rowHover: Color(0xFFFBF8F2),
    success: Color(0xFF1F7A4D),
    successSoft: Color(0xFFDFF1E7),
    successText: Color(0xFF1F7A4D),
    warning: Color(0xFFB54708),
    warningSoft: Color(0xFFFEF0E1),
    warningText: Color(0xFFB54708),
    danger: Color(0xFFA3192E),
    dangerSoft: Color(0xFFFBE9EC),
    dangerBorder: Color(0x59A3192E),
    info: Color(0xFF1D5BD8),
    infoSoft: Color(0xFFF6F2EA),
    infoText: Color(0xFF1D5BD8),
  );

  static const AppPalette dark = AppPalette(
    primary: Color(0xFFA3283D),
    onPrimary: Color(0xFFFFFFFF),
    primaryText: Color(0xFFFF6B7C),
    primarySoft: Color(0xFF3A3337),
    primaryBorder: Color(0xFF564C51),
    primaryDisabled: Color(0xFF564C51),
    page: Color(0xFF2A2527),
    surface: Color(0xFF342E31),
    surfaceMuted: Color(0xFF3A3337),
    border: Color(0xFF463E42),
    inputBorder: Color(0xFF8A7F84),
    divider: Color(0xFF463E42),
    ink: Color(0xFFF7F1EA),
    inkSoft: Color(0xFFF7F1EA),
    muted: Color(0xFFC4B8B4),
    rowHover: Color(0xFF2A2527),
    success: Color(0xFF6FD39C),
    successSoft: Color(0xFF1E3A2B),
    successText: Color(0xFF6FD39C),
    warning: Color(0xFFFDB022),
    warningSoft: Color(0xFF463619),
    warningText: Color(0xFFFDB022),
    danger: Color(0xFFEE7D8E),
    dangerSoft: Color(0xFF4A2329),
    dangerBorder: Color(0x59E4677A),
    info: Color(0xFFFFB3BD),
    infoSoft: Color(0xFF342E31),
    infoText: Color(0xFFFFB3BD),
  );

  /// The palette drawn from new-look tokens: solid primary buttons, red
  /// accent for links and active items, warm neutrals. [light] and [dark]
  /// are this mapping of `NewLookColors.light` / `.dark`.
  factory AppPalette.fromNewLook(NewLookColors nl) => AppPalette(
        primary: nl.primary,
        onPrimary: nl.onPrimary,
        primaryText: nl.accent,
        primarySoft: nl.segmentTrack,
        primaryBorder: nl.border,
        primaryDisabled: nl.border,
        page: nl.background,
        surface: nl.surface,
        surfaceMuted: nl.segmentTrack,
        border: nl.hairline,
        inputBorder: nl.fieldBorder,
        divider: nl.hairline,
        ink: nl.text,
        inkSoft: nl.text,
        muted: nl.muted,
        rowHover: nl.background,
        success: nl.success,
        successSoft: nl.successFill,
        successText: nl.success,
        warning: nl.warning,
        warningSoft: nl.warningFill,
        warningText: nl.warning,
        danger: nl.danger,
        dangerSoft: nl.dangerFill,
        dangerBorder: nl.danger.withValues(alpha: 0.35),
        info: nl.info,
        infoSoft: nl.infoFill,
        infoText: nl.info,
      );

  /// eGFR colour: under 30 danger, 30–59 warning, 60 and over success.
  Color egfr(num value) =>
      value < 30 ? danger : (value < 60 ? warning : success);
}

extension AppTokensContext on BuildContext {
  AppPalette get tokens => AppTokens.colorsOf(this);
}
