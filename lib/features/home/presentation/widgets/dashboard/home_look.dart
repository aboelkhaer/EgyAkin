import 'package:egy_akin/app/services/theme_bloc.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'home_dashboard_shared.dart';

/// Colours of the Home dashboard.
///
/// Inside a [NewLookTheme] (the Home tab and its header) they come from the
/// new-look tokens. Anywhere else they stay the old [HomeDashboardColors], so
/// screens that share these widgets keep their look.
///
/// Mapping: purple accents (icons, links, active states) become the brand
/// red [NewLookColors.accent]; filled buttons become [NewLookColors.primary];
/// light purple tints become [NewLookColors.segmentTrack].
class HomeLook {
  const HomeLook._(this.nl, this.isDark);

  factory HomeLook.of(BuildContext context) {
    final theme = Theme.of(context);
    return HomeLook._(theme.extension<NewLookColors>(), _isDark(context, theme));
  }

  /// Same source as the old `isDark` flags: the app's [ThemeBloc], so the
  /// fallback colours match the old ones even in "system" mode.
  static bool _isDark(BuildContext context, ThemeData theme) {
    try {
      final state = BlocProvider.of<ThemeBloc>(context, listen: false).state;
      return state is ThemeLoaded && state.isDarkMode;
    } catch (_) {
      // No ThemeBloc above (tests, previews): use the theme.
    }
    return theme.brightness == Brightness.dark;
  }

  /// Null outside a [NewLookTheme].
  final NewLookColors? nl;
  final bool isDark;

  bool get isNewLook => nl != null;

  Color get success => nl?.success ?? HomeDashboardColors.success;
  Color get warning => nl?.warning ?? HomeDashboardColors.warning;
  Color get danger => nl?.danger ?? HomeDashboardColors.danger;
  Color get info => nl?.info ?? HomeDashboardColors.info;
  Color get score => nl?.success ?? HomeDashboardColors.score;
  Color get online => nl?.success ?? HomeDashboardColors.online;

  Color get cardBg => nl?.surface ?? HomeDashboardColors.cardBg(isDark);
  Color get surfaceBg =>
      nl?.segmentTrack ?? HomeDashboardColors.surfaceBg(isDark);
  Color get border => nl?.border ?? HomeDashboardColors.border(isDark);
  Color get title => nl?.text ?? HomeDashboardColors.title(isDark);
  Color get subtitle => nl?.muted ?? HomeDashboardColors.subtitle(isDark);
  Color get scaffold =>
      nl?.background ?? HomeDashboardColors.scaffold(isDark);
  Color get header => nl?.background ?? HomeDashboardColors.header(isDark);

  /// Search field and other input-like boxes.
  Color get fieldBg =>
      nl?.field ?? (isDark ? HomeDashboardColors.surfaceBg(true) : Colors.white);

  /// Icons, links, active states, small accents.
  Color get primary => nl?.accent ?? HomeDashboardColors.primary(isDark);

  /// Light tint behind an accent icon or chip.
  Color get primarySoft => nl == null
      ? primary.withValues(alpha: isDark ? 0.18 : 0.10)
      : nl!.accent.withValues(alpha: nl!.isDark ? .16 : .08);

  /// Section cards that had a faint purple wash. Plain cards in the new look.
  Color get tintedCardBg =>
      nl?.surface ?? primary.withValues(alpha: isDark ? 0.12 : 0.06);

  /// A purple tint used as a fill becomes the neutral track colour.
  Color soft(Color old) => nl?.segmentTrack ?? old;

  /// A purple tint used as a border becomes the card border.
  Color line(Color old) => nl?.border ?? old;

  /// Coloured glows are dropped in the new look.
  Color glow(Color old) => nl == null ? old : const Color(0x00000000);

  /// Filled buttons.
  Color get primaryFill => nl?.primary ?? HomeDashboardColors.primary(isDark);

  /// Text and icons on [primaryFill].
  Color get onPrimaryFill => nl?.onPrimary ?? Colors.white;

  /// Card box used across Home.
  BoxDecoration card({Color? color}) {
    if (nl == null) return HomeDashboardDecor.card(isDark, color: color);
    return BoxDecoration(
      color: color ?? nl!.surface,
      borderRadius: BorderRadius.circular(18.r),
      border: Border.all(color: nl!.hairline.withValues(alpha: .8)),
      boxShadow: nl!.isDark
          ? null
          : [
              BoxShadow(
                color: nl!.primary.withValues(alpha: .05),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
    );
  }
}
