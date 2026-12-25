import 'package:egy_akin/features/v4_form/presentation/widgets/latin_digits_formatter.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/widgets/gfr_calculator_theme.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_form/domain/number_normalizer.dart';

/// Digits + one optional decimal. Length covers mg/dL (~99.99) and µmol/L (~9999.9).
const int kGfrCreatinineMaxLength = 7;

final List<TextInputFormatter> gfrCreatinineInputFormatters = [
  LengthLimitingTextInputFormatter(kGfrCreatinineMaxLength),
  _GfrDecimalInputFormatter(),
];

/// Whole years only; 3 digits covers a realistic adult age range (1–120+).
const int kGfrAgeMaxLength = 3;

final List<TextInputFormatter> gfrAgeInputFormatters = [
  // Arabic and Persian digits first: digitsOnly would drop them.
  TextInputFormatter.withFunction(
    (_, value) =>
        value.copyWith(text: NumberNormalizer.latinDigits(value.text)),
  ),
  const LatinDigitsFormatter(),
  LengthLimitingTextInputFormatter(kGfrAgeMaxLength),
];

/// Cystatin C, height and weight.
final List<TextInputFormatter> gfrDecimalInputFormatters = [
  _GfrDecimalInputFormatter(),
];

/// Allows only `123`, `123.`, or `123.45` — no letters or second dots. Arabic
/// and Persian digits become 0–9 and a decimal comma a dot, as typed; a pasted
/// "1,200" may be 1.2 or 1200, so it is refused.
class _GfrDecimalInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;
    final latin = NumberNormalizer.latinDigits(newValue.text);
    if (RegExp(r'^[1-9]\d{0,2},\d{3}$').hasMatch(latin)) return oldValue;
    final text = NumberNormalizer.normalize(newValue.text);
    if (!RegExp(r'^\d*\.?\d*$').hasMatch(text)) return oldValue;
    if (text == newValue.text) return newValue;
    // Only spaces are removed: keep the caret's distance from the end.
    final fromEnd = newValue.text.length - newValue.selection.extentOffset;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(
        offset: (text.length - fromEnd).clamp(0, text.length),
      ),
    );
  }
}

/// What each equation is for, under its name.
String gfrEquationUse(BuildContext context, String equation) =>
    switch (equation) {
      'MDRD' => context.tr('Older formula, for comparison'),
      'Sobh Equation' => context.tr('For comparison and research'),
      _ => context.tr(AppStrings.primaryRaceFreeEquation),
    };

/// Deletes a saved line and offers to put it back.
Future<void> removeGfrHistoryEntry(
  BuildContext context,
  GfrCalculatorCubit cubit,
  int index,
) async {
  if (index < 0 || index >= cubit.gfrHistory.length) return;
  final entry = cubit.gfrHistory[index];
  await cubit.removeHistoryEntry(index);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        key: const ValueKey('gfr-history-removed'),
        persist: false,
        duration: const Duration(seconds: 8),
        content: Text(context.tr('The calculation is deleted.')),
        action: SnackBarAction(
          label: context.tr(AppStrings.undo),
          onPressed: () {
            if (!cubit.isClosed) {
              unawaited(cubit.restoreHistoryEntry(index, entry));
            }
          },
        ),
      ),
    );
}

/// Where the values came from when a patient's file opened the calculator.
class GfrFilledNotice extends StatelessWidget {
  const GfrFilledNotice({super.key, required this.cubit});

  final GfrCalculatorCubit cubit;

  @override
  Widget build(BuildContext context) {
    final from = cubit.filledFrom;
    if (from == null) return const SizedBox.shrink();
    final date = from.creatinineDate;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: NewLookTheme(
        child: NLNotice(
          key: const ValueKey('gfr-filled-from-file'),
          text: from.creatinine == null
              ? context.tr(
                  "Filled from the patient's file, which has no creatinine yet.",
                )
              : date == null
              ? context.tr("Filled from the patient's file.")
              : context
                    .tr(
                      "Filled from the patient's file. The creatinine is of {date}.",
                    )
                    .replaceAll(
                      '{date}',
                      context.nlDates().format(date),
                    ),
          kind: NLNoticeKind.info,
          icon: Icons.folder_shared_outlined,
        ),
      ),
    );
  }
}

/// The form of the calculator. After a refused Calculate each box checks
/// itself as it changes, so a corrected one loses its message.
class GfrForm extends StatelessWidget {
  const GfrForm({super.key, required this.cubit, required this.child});

  final GfrCalculatorCubit cubit;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<GfrCalculatorCubit, GfrCalculatorState>(
        builder: (context, _) => Form(
          key: cubit.formKey,
          autovalidateMode: cubit.showProblems
              ? AutovalidateMode.always
              : AutovalidateMode.disabled,
          child: child,
        ),
      );
}

/// Card shell for GFR calculator sections.
class GfrSectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const GfrSectionCard({
    super.key,
    required this.child,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final theme = GfrCalculatorTheme.of(context);

    return Container(
      width: double.infinity,
      padding: padding ?? EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: theme.cardBg,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: theme.border),
        boxShadow: theme.cardShadow,
      ),
      child: child,
    );
  }
}

class GfrSectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;

  const GfrSectionHeader({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = GfrCalculatorTheme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(10.w),
          decoration: BoxDecoration(
            color: AppColors.brand(context).withOpacity(0.12),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Icon(icon, color: AppColors.brand(context), size: 20.sp),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: theme.title,
                ),
              ),
              if (subtitle != null) ...[
                SizedBox(height: 4.h),
                Text(
                  subtitle!,
                  style: TextStyle(
                    fontSize: 11.sp,
                    height: 1.35,
                    color: theme.subtitle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Selectable option row (equation, gender, etc.).
class GfrSelectOption extends StatelessWidget {
  final String label;
  final String? subtitle;
  final IconData? icon;
  final bool selected;
  final VoidCallback onTap;

  const GfrSelectOption({
    super.key,
    required this.label,
    this.subtitle,
    this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = GfrCalculatorTheme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          decoration: BoxDecoration(
            color: selected ? theme.selectedFill : theme.surfaceBg,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: selected ? AppColors.brand(context) : theme.borderStrong,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 18.sp,
                  color: selected ? AppColors.brand(context) : theme.subtitle,
                ),
                SizedBox(width: 10.w),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w600,
                        color: selected ? AppColors.brand(context) : theme.title,
                      ),
                    ),
                    if (subtitle != null) ...[
                      SizedBox(height: 2.h),
                      Text(
                        subtitle!,
                        style: TextStyle(
                          fontSize: 10.sp,
                          color: theme.subtitle,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 20.w,
                height: 20.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? AppColors.brand(context) : Colors.transparent,
                  border: Border.all(
                    color: selected ? AppColors.brand(context) : theme.borderStrong,
                    width: 1.5,
                  ),
                ),
                child: selected
                    ? Icon(Icons.check, size: 12.sp, color: Colors.white)
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Compact chip for biomarker / yes-no style choices.
class GfrChoiceChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const GfrChoiceChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = GfrCalculatorTheme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.r),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: selected ? AppColors.brand(context) : theme.cardBg,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(
              color: selected ? AppColors.primary : theme.borderStrong,
            ),
            boxShadow: !selected && !theme.isDarkMode
                ? [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          // One line that shrinks to fit, so a term like "Creatinine" is
          // never broken mid-word at large text sizes.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : theme.title,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Which equation leads and why, under the calculator.
class GfrCalculatorHeroBanner extends StatelessWidget {
  const GfrCalculatorHeroBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = GfrCalculatorTheme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: theme.heroGradient,
        ),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: theme.isDarkMode
              ? AppColors.primary.withOpacity(0.25)
              : theme.border,
        ),
        boxShadow: theme.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: theme.isDarkMode
                  ? AppColors.primary.withOpacity(0.15)
                  : Colors.white,
              shape: BoxShape.circle,
              border: theme.isDarkMode
                  ? null
                  : Border.all(color: theme.border),
              boxShadow: theme.isDarkMode
                  ? null
                  : [
                      BoxShadow(
                        color: AppColors.brand(context).withOpacity(0.12),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
            ),
            child: Icon(
              Icons.water_drop_outlined,
              color: AppColors.brand(context),
              size: 28.sp,
            ),
          ),
          SizedBox(width: 14.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr(AppStrings.gfrCalculator),
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w800,
                    color: theme.title,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  context.tr(AppStrings.gfrCalculationDesc),
                  style: TextStyle(
                    fontSize: 11.sp,
                    height: 1.35,
                    color: theme.subtitle,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
