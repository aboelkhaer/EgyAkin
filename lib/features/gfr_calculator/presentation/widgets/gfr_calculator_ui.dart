import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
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
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.border),
        boxShadow: theme.cardShadow,
      ),
      child: child,
    );
  }
}

class _GfrIconTile extends StatelessWidget {
  const _GfrIconTile(this.icon, this.colors, {this.size = 40});

  final IconData icon;
  final NewLookColors colors;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: colors.accent.withValues(alpha: colors.isDark ? .16 : .08),
      borderRadius: BorderRadius.circular(size * .3),
    ),
    child: Icon(icon, size: size / 2, color: colors.accent),
  );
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
    final type = context.nlType;

    return Row(
      crossAxisAlignment: subtitle == null
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        _GfrIconTile(icon, theme.colors),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: type.label.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: theme.title,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: type.small.copyWith(
                    fontSize: 12.5,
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
    final c = theme.colors;
    final type = context.nlType;
    final line = c.isDark ? c.accent : c.primary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? theme.selectedFill
                : (c.isDark ? c.text.withValues(alpha: .05) : c.background),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? line : c.hairline,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                _GfrIconTile(icon!, c, size: 34),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: type.label.copyWith(
                        fontSize: 13.5,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w600,
                        color: selected ? line : theme.title,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: type.small.copyWith(
                          fontSize: 12,
                          color: theme.subtitle,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? c.primary : Colors.transparent,
                  border: Border.all(
                    color: selected ? c.primary : theme.borderStrong,
                    width: 1.5,
                  ),
                ),
                child: selected
                    ? Icon(Icons.check, size: 13, color: c.onPrimary)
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
    final c = theme.colors;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? c.primary : c.field,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? c.primary : theme.borderStrong,
            ),
          ),
          // One line that shrinks to fit, so a term like "Creatinine" is
          // never broken mid-word at large text sizes.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              textAlign: TextAlign.center,
              style: context.nlType.small.copyWith(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: selected ? c.onPrimary : theme.title,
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
    final c = theme.colors;
    final type = context.nlType;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.border),
        boxShadow: theme.cardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: c.primaryGradient,
              borderRadius: BorderRadius.circular(17),
              boxShadow: homeShadow(c, tint: c.primary),
            ),
            child: Icon(
              Icons.water_drop_outlined,
              color: c.onPrimary,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr(AppStrings.gfrCalculator),
                  style: type.heading2.copyWith(
                    fontSize: 17,
                    color: theme.title,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  context.tr(AppStrings.gfrCalculationDesc),
                  style: type.small.copyWith(
                    fontSize: 12.5,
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
