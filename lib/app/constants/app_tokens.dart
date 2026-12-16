import 'package:egy_akin/app/theme/new_look/new_look_colors.dart';
import 'package:flutter/material.dart';

/// Design tokens for the desktop layout (windows ≥ 900px wide).
///
/// Every size here is a fixed logical pixel: desktop widgets never use
/// ScreenUtil's `.w`, `.h` or `.sp`. Colours come in a light and a dark set;
/// read them with `AppTokens.colorsOf(context)` or `context.tokens`.
abstract final class AppTokens {
  /// Inside a `NewLookTheme` (for now only the Home tab) the palette is
  /// mapped from the new-look tokens; everywhere else it is unchanged.
  static AppPalette colorsOf(BuildContext context) {
    final theme = Theme.of(context);
    final nl = theme.extension<NewLookColors>();
    if (nl != null) {
      return identical(nl, NewLookColors.dark)
          ? _newLookDark
          : identical(nl, NewLookColors.light)
              ? _newLookLight
              : AppPalette.fromNewLook(nl);
    }
    return theme.brightness == Brightness.dark
        ? AppPalette.dark
        : AppPalette.light;
  }

  static final AppPalette _newLookLight =
      AppPalette.fromNewLook(NewLookColors.light);
  static final AppPalette _newLookDark =
      AppPalette.fromNewLook(NewLookColors.dark);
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
    primary: Color(0xFF6B47E6),
    onPrimary: Color(0xFFFFFFFF),
    primaryText: Color(0xFF5B3BD6),
    primarySoft: Color(0xFFEDE7FF),
    primaryBorder: Color(0xFFD9CFFF),
    primaryDisabled: Color(0xFFC9BCF7),
    page: Color(0xFFF5F5F7),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF3F4F6),
    border: Color(0xFFE8E8EE),
    inputBorder: Color(0xFFE5E7EB),
    divider: Color(0xFFF1F1F5),
    ink: Color(0xFF111827),
    inkSoft: Color(0xFF374151),
    muted: Color(0xFF6B7280),
    rowHover: Color(0xFFFAF9FF),
    success: Color(0xFF15803D),
    successSoft: Color(0xFFDCFCE7),
    successText: Color(0xFF166534),
    warning: Color(0xFFB45309),
    warningSoft: Color(0xFFFEF3C7),
    warningText: Color(0xFF92400E),
    danger: Color(0xFFB91C1C),
    dangerSoft: Color(0xFFFEE2E2),
    dangerBorder: Color(0xFFFECACA),
    info: Color(0xFF0369A1),
    infoSoft: Color(0xFFE0F2FE),
    infoText: Color(0xFF075985),
  );

  static const AppPalette dark = AppPalette(
    primary: Color(0xFF8B5CF6),
    onPrimary: Color(0xFFFFFFFF),
    primaryText: Color(0xFFC4B5FD),
    primarySoft: Color(0xFF2E2650),
    primaryBorder: Color(0xFF4C3D8F),
    primaryDisabled: Color(0xFF4A4166),
    page: Color(0xFF0E0D12),
    surface: Color(0xFF18161F),
    surfaceMuted: Color(0xFF23202C),
    border: Color(0xFF2A2733),
    inputBorder: Color(0xFF3A3645),
    divider: Color(0xFF24212D),
    ink: Color(0xFFF3F4F6),
    inkSoft: Color(0xFFD1D5DB),
    muted: Color(0xFF9CA3AF),
    rowHover: Color(0xFF1F1C29),
    success: Color(0xFF4ADE80),
    successSoft: Color(0xFF14321F),
    successText: Color(0xFF86EFAC),
    warning: Color(0xFFFBBF24),
    warningSoft: Color(0xFF3A2C0B),
    warningText: Color(0xFFFCD34D),
    danger: Color(0xFFF87171),
    dangerSoft: Color(0xFF3B1515),
    dangerBorder: Color(0xFF7F1D1D),
    info: Color(0xFF38BDF8),
    infoSoft: Color(0xFF0C2A3D),
    infoText: Color(0xFF7DD3FC),
  );

  /// The desktop palette drawn from the new-look tokens: solid primary
  /// buttons, red accent for links and active items, warm neutrals.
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
