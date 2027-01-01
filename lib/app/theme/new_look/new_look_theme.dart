import 'package:egy_akin/app/services/theme_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'new_look_colors.dart';
import 'widgets/nl_menu.dart';

export 'new_look_colors.dart';

/// Font families bundled for the new look (see pubspec.yaml).
abstract final class NewLookFonts {
  static const sans = 'IBMPlexSans';
  static const arabic = 'IBMPlexSansArabic';
  static const mono = 'IBMPlexMono';
}

/// Corners, heights, spacing and motion from the Foundations page.
abstract final class NewLookMetrics {
  /// Fields and buttons.
  static const double radius = 10;
  static const double cardRadius = 16;
  static const double pillRadius = 999;

  static const double buttonHeight = 54;
  static const double denseButtonHeight = 44;
  static const double fieldHeight = 50;
  static const double minTap = 44;

  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s48 = 48;

  static const Duration tap = Duration(milliseconds: 200);
  static const Duration page = Duration(milliseconds: 300);
  static const Duration curveDraw = Duration(seconds: 1);

  /// True when the platform asks for reduced motion: every new-look
  /// animation is skipped then.
  static bool reduceMotion(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;
}

/// Type scale from the Foundations page. Sizes depend on the screen class
/// (phone, tablet, web); Arabic gets 0.1 more line height.
class NewLookType {
  const NewLookType._(this._arabic, this._size);

  final bool _arabic;
  final _NLSize _size;

  factory NewLookType.of(BuildContext context) {
    final arabic = Directionality.maybeOf(context) == TextDirection.rtl;
    final width = MediaQuery.sizeOf(context).width;
    final size = width >= 840
        ? _NLSize.web
        : width >= 600
        ? _NLSize.tablet
        : _NLSize.phone;
    return NewLookType._(arabic, size);
  }

  String get family => _arabic ? NewLookFonts.arabic : NewLookFonts.sans;
  List<String> get fallback =>
      _arabic ? const [NewLookFonts.sans] : const [NewLookFonts.arabic];

  double _h(double latin) => _arabic ? latin + 0.1 : latin;

  TextStyle _base(double size, FontWeight weight, double height) => TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: size,
    fontWeight: weight,
    height: _h(height),
  );

  TextStyle get display => _base(
    switch (_size) {
      _NLSize.web => 50,
      _NLSize.tablet => 40,
      _NLSize.phone => 30,
    },
    FontWeight.w700,
    1.1,
  );

  TextStyle get heading1 =>
      _base(_size == _NLSize.web ? 32 : 26, FontWeight.w700, 1.3);

  TextStyle get heading2 =>
      _base(_size == _NLSize.web ? 24 : 20, FontWeight.w700, 1.35);

  TextStyle get body => _base(16, FontWeight.w400, 1.6);
  TextStyle get label => _base(15, FontWeight.w600, 1.4);
  TextStyle get small => _base(14, FontWeight.w400, 1.5);
  TextStyle get button => _base(17, FontWeight.w700, 1.2);

  /// Mono label: 13, caps, +0.1em letter spacing.
  TextStyle get mono => const TextStyle(
    fontFamily: NewLookFonts.mono,
    fontFamilyFallback: [NewLookFonts.sans, NewLookFonts.arabic],
    fontSize: 13,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.3,
    height: 1.3,
  );
}

enum _NLSize { phone, tablet, web }

extension NewLookContext on BuildContext {
  /// New-look colors. Falls back to the light or dark set when the screen is
  /// not wrapped in [NewLookTheme] (for example in tests).
  NewLookColors get nl =>
      Theme.of(this).extension<NewLookColors>() ??
      (Theme.of(this).brightness == Brightness.dark
          ? NewLookColors.dark
          : NewLookColors.light);

  NewLookType get nlType => NewLookType.of(this);

  /// Line and fill of a chosen option: the wine of the tabs and buttons
  /// beside it, so one screen has one "selected" colour.
  ({Color line, Color fill}) get nlSelected {
    final c = nl;
    return (line: c.isDark ? c.accent : c.primary, fill: c.segmentTrack);
  }

  /// Ring of the text field being typed in: the wine of the tabs and buttons.
  /// Errors stay on [NewLookColors.danger], a brighter red.
  Color get nlFocus => nlSelected.line;
}

/// Wraps a new-look screen: picks the light or dark set from the app's
/// [ThemeBloc] and sets the IBM Plex fonts for everything below, text fields
/// included. Nothing outside these screens is affected.
class NewLookTheme extends StatelessWidget {
  const NewLookTheme({super.key, required this.child, this.isDark});

  final Widget child;

  /// Overrides the app setting (tests, previews).
  final bool? isDark;

  @override
  Widget build(BuildContext context) {
    if (isDark != null) return _build(context, isDark!);
    ThemeBloc? bloc;
    try {
      bloc = BlocProvider.of<ThemeBloc>(context);
    } catch (_) {
      bloc = null;
    }
    if (bloc == null) {
      return _build(context, Theme.of(context).brightness == Brightness.dark);
    }
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, state) =>
          _build(context, state is ThemeLoaded && state.isDarkMode),
    );
  }

  Widget _build(BuildContext context, bool dark) {
    final colors = dark ? NewLookColors.dark : NewLookColors.light;
    final base = Theme.of(context);
    final type = NewLookType.of(context);
    final textTheme = base.textTheme.apply(
      fontFamily: type.family,
      fontFamilyFallback: type.fallback,
      bodyColor: colors.text,
      displayColor: colors.text,
    );
    final scheme = (dark ? const ColorScheme.dark() : const ColorScheme.light())
        .copyWith(
          primary: colors.accent,
          onPrimary: colors.onAccent,
          secondary: colors.accent,
          surface: colors.surface,
          onSurface: colors.text,
          error: colors.danger,
          outline: colors.fieldBorder,
        );
    return Theme(
      data: base.copyWith(
        brightness: colors.brightness,
        colorScheme: scheme,
        scaffoldBackgroundColor: colors.background,
        textTheme: textTheme,
        primaryTextTheme: textTheme,
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: colors.accent,
          selectionColor: colors.accent.withValues(alpha: 0.25),
          selectionHandleColor: colors.accent,
        ),
        popupMenuTheme: NLMenuButton.themeFor(colors),
        switchTheme: _switches(colors),
        datePickerTheme: _dates(base.datePickerTheme, colors),
        timePickerTheme: _times(colors),
        adaptations: [
          ...base.adaptationMap.values.where(
            (a) => a is! Adaptation<SwitchThemeData>,
          ),
          _AppSwitch(_switches(colors)),
        ],
        extensions: [
          ...base.extensions.values.where((e) => e is! NewLookColors),
          colors,
        ],
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(
          fontFamily: type.family,
          fontFamilyFallback: type.fallback,
          color: colors.text,
        ),
        child: child,
      ),
    );
  }
}

const _pickerShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(26)),
);

/// The calendar under a wine head, as the app's dialogs.
DatePickerThemeData _dates(DatePickerThemeData base, NewLookColors c) {
  final chosen = c.isDark ? c.accent : c.primary;
  final onChosen = c.isDark ? c.onAccent : c.onPrimary;
  WidgetStateProperty<Color?> on(Color? selected, [Color? other]) =>
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? selected
            : states.contains(WidgetState.disabled)
            ? other?.withValues(alpha: .38)
            : other,
      );
  return base.copyWith(
    backgroundColor: c.surface,
    surfaceTintColor: Colors.transparent,
    shape: _pickerShape,
    headerBackgroundColor: const Color(0xFF41131F),
    headerForegroundColor: c.panelText,
    dividerColor: c.hairline,
    dayBackgroundColor: on(chosen),
    dayForegroundColor: on(onChosen, c.text),
    todayBackgroundColor: on(chosen),
    todayForegroundColor: on(onChosen, c.accent),
    todayBorder: BorderSide(color: c.accent),
    yearBackgroundColor: on(chosen),
    yearForegroundColor: on(onChosen, c.text),
  );
}

TimePickerThemeData _times(NewLookColors c) {
  final chosen = c.isDark ? c.accent : c.primary;
  final onChosen = c.isDark ? c.onAccent : c.onPrimary;
  final box = WidgetStateColor.resolveWith(
    (states) => states.contains(WidgetState.selected) ? chosen : c.segmentTrack,
  );
  final ink = WidgetStateColor.resolveWith(
    (states) => states.contains(WidgetState.selected) ? onChosen : c.text,
  );
  return TimePickerThemeData(
    backgroundColor: c.surface,
    shape: _pickerShape,
    dialBackgroundColor: c.isDark ? c.field : c.background,
    dialHandColor: chosen,
    dialTextColor: ink,
    hourMinuteColor: box,
    hourMinuteTextColor: ink,
    dayPeriodColor: box,
    dayPeriodTextColor: ink,
    dayPeriodBorderSide: BorderSide(color: c.border),
    entryModeIconColor: c.accent,
  );
}

/// Switches in the app's own colour, not the system green or pink.
SwitchThemeData _switches(NewLookColors c) => SwitchThemeData(
  thumbColor: WidgetStateProperty.resolveWith(
    (states) => states.contains(WidgetState.selected) ? Colors.white : null,
  ),
  trackColor: WidgetStateProperty.resolveWith(
    (states) =>
        states.contains(WidgetState.selected) &&
            !states.contains(WidgetState.disabled)
        ? (c.isDark ? c.accent : c.primary)
        : null,
  ),
);

/// `Switch.adaptive` ignores the theme on Apple's systems (a Mac's browser
/// too) unless it is handed over here.
class _AppSwitch extends Adaptation<SwitchThemeData> {
  const _AppSwitch(this.data);

  final SwitchThemeData data;

  @override
  SwitchThemeData adapt(ThemeData theme, SwitchThemeData defaultValue) => data;
}
