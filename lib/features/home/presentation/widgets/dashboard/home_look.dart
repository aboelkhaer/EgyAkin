import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/material.dart';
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
    return HomeLook._(
      theme.extension<NewLookColors>(),
      theme.brightness == Brightness.dark,
    );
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
  Color get primarySoft =>
      nl?.segmentTrack ?? primary.withValues(alpha: isDark ? 0.18 : 0.10);

  /// Section cards that had a faint purple wash. Plain cards in the new look.
  Color get tintedCardBg =>
      nl?.surface ?? primary.withValues(alpha: isDark ? 0.12 : 0.06);

  /// Filled buttons.
  Color get primaryFill => nl?.primary ?? HomeDashboardColors.primary(isDark);

  /// Text and icons on [primaryFill].
  Color get onPrimaryFill => nl?.onPrimary ?? Colors.white;

  /// Card box used across Home.
  BoxDecoration card({Color? color}) {
    if (nl == null) return HomeDashboardDecor.card(isDark, color: color);
    return BoxDecoration(
      color: color ?? nl!.surface,
      borderRadius: BorderRadius.circular(16.r),
      border: Border.all(color: nl!.hairline),
    );
  }
}
