import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/utils/gfr_equation_formulas.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/widgets/gfr_calculator_theme.dart';

/// GFR category (KDIGO) for display only: one eGFR does not make CKD.
String gfrCkdStageLabel(double egfr) {
  if (egfr >= 90) return 'G1';
  if (egfr >= 60) return 'G2';
  if (egfr >= 45) return 'G3a';
  if (egfr >= 30) return 'G3b';
  if (egfr >= 15) return 'G4';
  return 'G5';
}

/// The category's color as small text, readable (4.5:1) on the card and on its
/// own tint.
Color gfrCkdStageColor(double egfr, {required bool dark}) {
  if (egfr >= 60) return Color(dark ? 0xFF81C784 : 0xFF1B5E20);
  if (egfr >= 30) return Color(dark ? 0xFFFFB74D : 0xFF9A3412);
  return Color(dark ? 0xFFF7A3AE : 0xFFA61C33);
}

/// The number of a result as the website's calculators write it: whole, with
/// one decimal only where rounding would reach the next category (59.6 is not
/// 60). The same rule as `formatNumber` in the site's number-box.js.
String gfrNumberText(double egfr, {bool indexed = true}) {
  final text = egfr.toStringAsFixed(0);
  if (!indexed) return text;
  final rounded = double.parse(text);
  final reaches = const [15, 30, 45, 60, 90].any(
    (limit) => egfr < limit && rounded >= limit,
  );
  return reaches
      ? ((egfr * 10 + 1e-9).floor() / 10).toStringAsFixed(1)
      : text;
}

/// Whether an equation's result is per 1.73 m². Sobh's is mL/min for the
/// patient's own size (its weight and height stand for the body surface), so
/// it has no GFR category.
bool gfrIsIndexed(String? equationType) => equationType != 'Sobh Equation';

String gfrUnitText(BuildContext context, {required bool indexed}) => context.tr(
      indexed ? AppStrings.egfrUnitIndexed : 'mL/min',
    );

/// "GFR category G3a".
String gfrCategoryText(BuildContext context, double egfr) =>
    '${context.tr(AppStrings.gfrCategory)} ${gfrCkdStageLabel(egfr)}';

/// "Source: …" under a result.
class GfrSourceLine extends StatelessWidget {
  const GfrSourceLine({super.key, required this.source, required this.style});

  final String source;
  final TextStyle style;

  // The isolate marks keep the citation left to right in an Arabic page.
  @override
  Widget build(BuildContext context) => Text(
        '${context.tr(AppStrings.gfrSource)}: \u2066$source\u2069',
        style: style,
      );
}

/// The last calculation, shown in the desktop result card.
class GfrDesktopResult {
  const GfrDesktopResult({
    required this.equationLabel,
    required this.inputs,
    this.indexed = true,
    this.singleEgfr,
    this.nkfResults,
    this.source,
  });

  /// What it was worked out from: "Male · 60 years · Creatinine 1.8 mg/dL".
  final String inputs;

  /// See [gfrIsIndexed].
  final bool indexed;
  final String? source;
  final String equationLabel;
  final double? singleEgfr;
  final List<NkfEgfrResultLine>? nkfResults;
}

/// Put above the desktop calculator: [showGfrResultDialog] then fills
/// [result] for the result card instead of opening the popup.
class GfrDesktopResultScope extends InheritedWidget {
  const GfrDesktopResultScope({
    super.key,
    required this.result,
    required super.child,
  });

  final ValueNotifier<GfrDesktopResult?> result;

  static ValueNotifier<GfrDesktopResult?>? maybeOf(BuildContext context) =>
      context
          .getInheritedWidgetOfExactType<GfrDesktopResultScope>()
          ?.result;

  @override
  bool updateShouldNotify(GfrDesktopResultScope oldWidget) =>
      result != oldWidget.result;
}

Future<void> showGfrResultDialog({
  required BuildContext context,
  required String equationLabel,
  required String inputs,
  bool indexed = true,
  double? singleEgfr,
  List<NkfEgfrResultLine>? nkfResults,
  String? source,
}) {
  assert(singleEgfr != null || (nkfResults != null && nkfResults.isNotEmpty));

  final desktopResult = GfrDesktopResultScope.maybeOf(context);
  if (desktopResult != null) {
    desktopResult.value = GfrDesktopResult(
      equationLabel: equationLabel,
      inputs: inputs,
      indexed: indexed,
      singleEgfr: singleEgfr,
      nkfResults: nkfResults,
      source: source,
    );
    return Future<void>.value();
  }

  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) {
      return BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, themeState) {
          final theme = GfrCalculatorTheme(
            themeState is ThemeLoaded && themeState.isDarkMode,
          );

          return Dialog(
            backgroundColor: theme.cardBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: BorderSide(color: theme.border),
            ),
            insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Padding(
              padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 16.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10.w),
                        decoration: BoxDecoration(
                          color: theme.colors.accent.withValues(
                            alpha: theme.isDarkMode ? .16 : .08,
                          ),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(
                          Icons.analytics_outlined,
                          color: theme.colors.accent,
                          size: 22.sp,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          context.tr(AppStrings.gfrResult),
                          style: TextStyle(
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w700,
                            color: theme.title,
                          ),
                        ),
                      ),
                      IconButton(tooltip: MaterialLocalizations.of(context).closeButtonTooltip, 
                        onPressed: () => Navigator.pop(dialogContext),
                        icon: Icon(
                          Icons.close,
                          size: 20.sp,
                          color: theme.subtitle,
                        ),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    inputs,
                    style: TextStyle(fontSize: 12.sp, color: theme.title),
                  ),
                  SizedBox(height: 12.h),
                  if (singleEgfr != null)
                    _SingleEgfrResultBody(
                      egfr: singleEgfr,
                      equationLabel: equationLabel,
                      indexed: indexed,
                      theme: theme,
                    )
                  else if (nkfResults != null)
                    _NkfEgfrResultsBody(
                      results: nkfResults,
                      theme: theme,
                    ),
                  if (source != null) ...[
                    SizedBox(height: 10.h),
                    GfrSourceLine(
                      source: source,
                      style: TextStyle(fontSize: 11.sp, color: theme.subtitle),
                    ),
                  ],
                  SizedBox(height: 20.h),
                  SizedBox(
                    width: double.infinity,
                    child: CustomElevatedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      title: context.tr(AppStrings.ok),
                      icon: Icons.check_rounded,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

class _SingleEgfrResultBody extends StatelessWidget {
  final double egfr;
  final String equationLabel;
  final bool indexed;
  final GfrCalculatorTheme theme;

  const _SingleEgfrResultBody({
    required this.indexed,
    required this.egfr,
    required this.equationLabel,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final stageColor = gfrCkdStageColor(egfr, dark: theme.isDarkMode);
    final unit = gfrUnitText(context, indexed: indexed);

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 16.w),
          decoration: BoxDecoration(
            color: theme.surfaceBg,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: AppColors.brand(context).withOpacity(0.2),
            ),
          ),
          child: Column(
            children: [
              Text(
                context.tr(AppStrings.estimatedGfr),
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                  color: theme.subtitle,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                gfrNumberText(egfr, indexed: indexed),
                style: TextStyle(
                  fontSize: 36.sp,
                  fontWeight: FontWeight.w800,
                  height: 1,
                  color: AppColors.brand(context),
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                unit,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: theme.subtitle,
                ),
              ),
              if (indexed) SizedBox(height: 12.h),
              if (indexed) Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: stageColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: stageColor.withOpacity(0.4)),
                ),
                child: Text(
                  gfrCategoryText(context, egfr),
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: stageColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          equationLabel,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.sp,
            color: theme.subtitle,
          ),
        ),
      ],
    );
  }
}

class _NkfEgfrResultsBody extends StatelessWidget {
  final List<NkfEgfrResultLine> results;
  final GfrCalculatorTheme theme;

  const _NkfEgfrResultsBody({
    required this.results,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final unit = context.tr(AppStrings.egfrUnitIndexed);

    return Column(
      children: [
        for (var i = 0; i < results.length; i++) ...[
          if (i > 0) SizedBox(height: 10.h),
          _NkfResultRow(
            label: context.tr(results[i].labelKey),
            egfr: results[i].egfr,
            unit: unit,
            leads: i == 0,
            theme: theme,
          ),
        ],
      ],
    );
  }
}

class _NkfResultRow extends StatelessWidget {
  final String label;
  final double egfr;
  final String unit;

  /// Only the leading value gives the category.
  final bool leads;
  final GfrCalculatorTheme theme;

  const _NkfResultRow({
    required this.leads,
    required this.label,
    required this.egfr,
    required this.unit,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final stageColor = gfrCkdStageColor(egfr, dark: theme.isDarkMode);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: theme.surfaceBg,
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(color: theme.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                height: 1.3,
                color: theme.title,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                gfrNumberText(egfr),
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brand(context),
                ),
              ),
              Text(
                unit,
                style: TextStyle(
                  fontSize: 10.sp,
                  color: theme.subtitle,
                ),
              ),
              if (leads) SizedBox(height: 4.h),
              if (leads) Text(
                gfrCategoryText(context, egfr),
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                  color: stageColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
