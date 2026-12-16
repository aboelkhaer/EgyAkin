import 'package:flutter/material.dart';

/// Color tokens of the new look (Option B), light and dark.
///
/// Taken from the "Foundations" page of the design. Screens on the new look
/// read these through `context.nl` and never use a raw color. The rest of the
/// app keeps `AppColors` for now.
@immutable
class NewLookColors extends ThemeExtension<NewLookColors> {
  const NewLookColors({
    required this.brightness,
    required this.panel,
    required this.background,
    required this.surface,
    required this.field,
    required this.border,
    required this.fieldBorder,
    required this.hairline,
    required this.text,
    required this.muted,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.onAccent,
    required this.danger,
    required this.dangerFill,
    required this.warning,
    required this.warningFill,
    required this.success,
    required this.successFill,
    required this.info,
    required this.infoFill,
    required this.segmentTrack,
    required this.segmentThumb,
    required this.panelGrid,
    required this.panelGlow,
    required this.panelText,
    required this.panelMuted,
    required this.panelAccent,
    required this.panelEmphasis,
    required this.panelPillBorder,
    required this.panelTrack,
    required this.paper,
    required this.paperText,
    required this.paperMuted,
    required this.paperLine,
  });

  final Brightness brightness;

  /// Brand panel with the grid and the red glow (always dark).
  final Color panel;
  final Color background;
  final Color surface;
  final Color field;

  /// Card outlines, secondary buttons, segmented and step tracks.
  final Color border;

  /// Outline of text fields. Darker than [border] so a field edge reaches
  /// 3:1 against its background (WCAG 1.4.11).
  final Color fieldBorder;

  /// Thin lines: tab underline track, "or" divider.
  final Color hairline;
  final Color text;
  final Color muted;

  /// Main action button: black mixed with the brand red (wine black).
  final Color primary;
  final Color onPrimary;

  /// Brand red: tab line, links, logo. Small details only.
  final Color accent;
  final Color onAccent;

  final Color danger;
  final Color dangerFill;
  final Color warning;
  final Color warningFill;
  final Color success;
  final Color successFill;
  final Color info;
  final Color infoFill;

  final Color segmentTrack;
  final Color segmentThumb;

  final Color panelGrid;
  final Color panelGlow;
  final Color panelText;
  final Color panelMuted;
  final Color panelAccent;
  final Color panelEmphasis;
  final Color panelPillBorder;
  final Color panelTrack;

  /// The "case sheet" card drawn on the panel (same in light and dark).
  final Color paper;
  final Color paperText;
  final Color paperMuted;
  final Color paperLine;

  bool get isDark => brightness == Brightness.dark;

  /// Main buttons: [primary] shaded from deeper black to the brand red.
  LinearGradient get primaryGradient => LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: [
          Color.lerp(primary, const Color(0xFF000000), isDark ? 0.15 : 0.3)!,
          Color.lerp(primary, accent, isDark ? 0.3 : 0.5)!,
        ],
      );

  /// Delete, block, remove: a solid darker red.
  Color get destructive =>
      isDark ? const Color(0xFFB3283D) : const Color(0xFF8E1426);

  static const light = NewLookColors(
    brightness: Brightness.light,
    panel: Color(0xFF16131A),
    background: Color(0xFFFBF8F2),
    surface: Color(0xFFFFFFFF),
    field: Color(0xFFFFFFFF),
    border: Color(0xFFCFC6B6),
    fieldBorder: Color(0xFF948A7B),
    hairline: Color(0xFFE4DCCD),
    text: Color(0xFF16131A),
    muted: Color(0xFF6A6470),
    primary: Color(0xFF41131F),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFFC3122F),
    onAccent: Color(0xFFFFFFFF),
    danger: Color(0xFFA3192E),
    dangerFill: Color(0xFFFBE9EC),
    warning: Color(0xFFB54708),
    warningFill: Color(0xFFFEF0E1),
    success: Color(0xFF1F7A4D),
    successFill: Color(0xFFDFF1E7),
    info: Color(0xFF1D5BD8),
    infoFill: Color(0xFFE6EEFC),
    segmentTrack: Color(0xFFEFE9DE),
    segmentThumb: Color(0xFFFFFFFF),
    panelGrid: Color(0xFF221E27),
    panelGlow: Color(0x38C3122F),
    panelText: Color(0xFFF6F2EA),
    panelMuted: Color(0xFFC9C2B6),
    panelAccent: Color(0xFFFF6B7F),
    panelEmphasis: Color(0xFFFF4D63),
    panelPillBorder: Color(0xFF4A4550),
    panelTrack: Color(0xFF3A3337),
    paper: Color(0xFFF6F2EA),
    paperText: Color(0xFF16131A),
    paperMuted: Color(0xFF6A6470),
    paperLine: Color(0xFFE4DCCD),
  );

  static const dark = NewLookColors(
    brightness: Brightness.dark,
    panel: Color(0xFF211B1E),
    background: Color(0xFF2A2527),
    surface: Color(0xFF342E31),
    field: Color(0xFF3A3337),
    border: Color(0xFF564C51),
    fieldBorder: Color(0xFF8A7F84),
    hairline: Color(0xFF463E42),
    text: Color(0xFFF7F1EA),
    muted: Color(0xFFC4B8B4),
    primary: Color(0xFFA3283D),
    onPrimary: Color(0xFFFFFFFF),
    accent: Color(0xFFFF6B7C),
    onAccent: Color(0xFF1E1A1C),
    danger: Color(0xFFE4677A),
    dangerFill: Color(0xFF4A2329),
    warning: Color(0xFFFDB022),
    warningFill: Color(0xFF463619),
    success: Color(0xFF6FD39C),
    successFill: Color(0xFF1E3A2B),
    info: Color(0xFF7AA7FF),
    infoFill: Color(0xFF1E2A44),
    segmentTrack: Color(0xFF3A3337),
    segmentThumb: Color(0xFF51484D),
    panelGrid: Color(0xFF2D2529),
    panelGlow: Color(0x47FF4D63),
    panelText: Color(0xFFF6F2EA),
    panelMuted: Color(0xFFC9C2B6),
    panelAccent: Color(0xFFFF6B7F),
    panelEmphasis: Color(0xFFFF4D63),
    panelPillBorder: Color(0xFF4A4550),
    panelTrack: Color(0xFF3A3337),
    paper: Color(0xFFF6F2EA),
    paperText: Color(0xFF16131A),
    paperMuted: Color(0xFF6A6470),
    paperLine: Color(0xFFE4DCCD),
  );

  @override
  NewLookColors copyWith({Brightness? brightness}) => brightness == null
      ? this
      : (brightness == Brightness.dark ? dark : light);

  @override
  NewLookColors lerp(ThemeExtension<NewLookColors>? other, double t) {
    if (other is! NewLookColors) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return NewLookColors(
      brightness: t < 0.5 ? brightness : other.brightness,
      panel: c(panel, other.panel),
      background: c(background, other.background),
      surface: c(surface, other.surface),
      field: c(field, other.field),
      border: c(border, other.border),
      fieldBorder: c(fieldBorder, other.fieldBorder),
      hairline: c(hairline, other.hairline),
      text: c(text, other.text),
      muted: c(muted, other.muted),
      primary: c(primary, other.primary),
      onPrimary: c(onPrimary, other.onPrimary),
      accent: c(accent, other.accent),
      onAccent: c(onAccent, other.onAccent),
      danger: c(danger, other.danger),
      dangerFill: c(dangerFill, other.dangerFill),
      warning: c(warning, other.warning),
      warningFill: c(warningFill, other.warningFill),
      success: c(success, other.success),
      successFill: c(successFill, other.successFill),
      info: c(info, other.info),
      infoFill: c(infoFill, other.infoFill),
      segmentTrack: c(segmentTrack, other.segmentTrack),
      segmentThumb: c(segmentThumb, other.segmentThumb),
      panelGrid: c(panelGrid, other.panelGrid),
      panelGlow: c(panelGlow, other.panelGlow),
      panelText: c(panelText, other.panelText),
      panelMuted: c(panelMuted, other.panelMuted),
      panelAccent: c(panelAccent, other.panelAccent),
      panelEmphasis: c(panelEmphasis, other.panelEmphasis),
      panelPillBorder: c(panelPillBorder, other.panelPillBorder),
      panelTrack: c(panelTrack, other.panelTrack),
      paper: c(paper, other.paper),
      paperText: c(paperText, other.paperText),
      paperMuted: c(paperMuted, other.paperMuted),
      paperLine: c(paperLine, other.paperLine),
    );
  }
}
