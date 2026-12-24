import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/gfr_calculator/data/models/gfr_calculator_model_response.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/utils/gfr_equation_formulas.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/utils/gfr_history_result_codec.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/utils/gfr_input.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/widgets/gfr_calculator_ui.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/widgets/gfr_result_dialog.dart';
import 'package:intl/intl.dart';

/// The equations the phone offers, in the same order, with their labels.
const List<(String, String)> _equations = [
  (GfrCalculatorCubit.equationNkfEgfr, AppStrings.nkfEgfrCalculator),
  ('MDRD', 'MDRD (2006)'),
  ('Sobh Equation', 'Sobh'),
];

/// KDIGO GFR categories, best to worst.
const List<(String, String, String)> _stages = [
  ('G1', '≥90', AppStrings.gfrStageG1),
  ('G2', '60–89', AppStrings.gfrStageG2),
  ('G3a', '45–59', AppStrings.gfrStageG3a),
  ('G3b', '30–44', AppStrings.gfrStageG3b),
  ('G4', '15–29', AppStrings.gfrStageG4),
  ('G5', '<15', AppStrings.gfrStageG5),
];

const List<Color> _stageColors = [
  Color(0xFF2E8F5A),
  Color(0xFF65A30D),
  Color(0xFFCA8A04),
  Color(0xFFEA580C),
  Color(0xFFD23A4E),
  Color(0xFF8E1426),
];

int _stageIndex(double egfr) =>
    _stages.indexWhere((s) => s.$1 == gfrCkdStageLabel(egfr));

/// Desktop GFR calculator (≥ 900px): clinical workspace with equation
/// selector, patient form, live result panel, and on-device history.
/// Values, calculation and history stay in [GfrCalculatorCubit].
class DesktopGfrCalculator extends StatefulWidget {
  const DesktopGfrCalculator({super.key});

  @override
  State<DesktopGfrCalculator> createState() => _DesktopGfrCalculatorState();
}

class _DesktopGfrCalculatorState extends State<DesktopGfrCalculator> {
  final ValueNotifier<GfrDesktopResult?> _result = ValueNotifier(null);
  late final GfrCalculatorCubit _cubit = GfrCalculatorCubit.get(context);
  late final _creatinine = TextEditingController(text: _cubit.creatinineForm);
  late final _cystatin = TextEditingController(text: _cubit.cystatinForm);
  late final _age = TextEditingController(text: _cubit.ageForm);
  late final _height = TextEditingController(text: _cubit.heightForm);
  late final _weight = TextEditingController(text: _cubit.weightForm);

  @override
  void dispose() {
    _result.dispose();
    for (final c in [_creatinine, _cystatin, _age, _height, _weight]) {
      c.dispose();
    }
    super.dispose();
  }

  void _clear() {
    _cubit.resetForm();
    _cubit.heightForm = '';
    _cubit.weightForm = '';
    for (final c in [_creatinine, _cystatin, _age, _height, _weight]) {
      c.clear();
    }
    _result.value = null;
  }

  Future<void> _clearHistory() async {
    if (_cubit.gfrHistory.isEmpty) return;
    final ok = await showAppConfirmDialog(
      context: context,
      title: context.tr(AppStrings.gfrClearAllHistory),
      message: context.tr(AppStrings.gfrClearAllHistoryConfirm),
      confirmLabel: context.tr(AppStrings.delete),
      cancelLabel: context.tr(AppStrings.cancel),
      destructive: true,
    );
    if (ok) await _cubit.clearAllHistory();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return GfrDesktopResultScope(
      result: _result,
      child: Material(
        color: t.page,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                t.primary.withValues(alpha: dark ? 0.10 : 0.05),
                t.page,
                t.page,
              ],
              stops: const [0, 0.22, 1],
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 16, 28, 36),
            child: Align(
              alignment: AlignmentDirectional.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1120),
                child: BlocBuilder<GfrCalculatorCubit, GfrCalculatorState>(
                  builder: (context, _) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppPageHeader(
                        title: context.tr(AppStrings.gfrCalculator),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr(AppStrings.clinicalTools),
                        style: AppText.secondary.copyWith(color: t.muted),
                      ),
                      const SizedBox(height: AppSpace.xl),
                      LayoutBuilder(
                        builder: (context, box) {
                          final form = _formCard(context);
                          final result = _ResultPanel(result: _result);
                          if (box.maxWidth < 920) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                form,
                                const SizedBox(height: AppSpace.lg),
                                result,
                              ],
                            );
                          }
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 11, child: form),
                              const SizedBox(width: AppSpace.xl),
                              Expanded(flex: 9, child: result),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: AppSpace.xl),
                      _HistoryCard(
                        history: _cubit.gfrHistory,
                        onRemove: _cubit.removeHistoryEntry,
                        onClearAll: _clearHistory,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _formCard(BuildContext context) {
    final t = context.tokens;
    final cubit = _cubit;
    final selected = _equations.indexWhere((e) => e.$1 == cubit.equationType);
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(22, 18, 22, 16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: t.divider)),
              gradient: LinearGradient(
                begin: AlignmentDirectional.centerStart,
                end: AlignmentDirectional.centerEnd,
                colors: [
                  t.primarySoft.withValues(alpha: 0.55),
                  t.surface,
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: t.primarySoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.monitor_heart_outlined,
                        size: 20,
                        color: t.primaryText,
                      ),
                    ),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.tr(AppStrings.patientValues),
                            style: AppText.cardTitle.copyWith(
                              fontSize: 17,
                              color: t.ink,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            context.tr(AppStrings.clinicalTools),
                            style: AppText.caption.copyWith(color: t.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.md),
                AppSegmentedTabs(
                  key: const ValueKey('gfr-equation'),
                  labels: [for (final e in _equations) context.tr(e.$2)],
                  selectedIndex: selected < 0 ? 0 : selected,
                  onChanged: (i) =>
                      cubit.changeEquationTypeValue(_equations[i].$1),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 8),
            child: Form(key: cubit.formKey, child: _fields(context)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
            child: ListenableBuilder(
              listenable: cubit.typed,
              builder: (context, _) => NLMissingLine(
                cubit.missingInputs(context),
                padding: const EdgeInsets.only(bottom: 4),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
            child: Row(
              children: [
                Expanded(
                  child: AppButton.secondary(
                    label: context.tr(AppStrings.clear),
                    expand: true,
                    onPressed: _clear,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ListenableBuilder(
                    listenable: cubit.typed,
                    builder: (context, _) => AppButton(
                      key: const ValueKey('gfr-calculate'),
                      label: context.tr(AppStrings.calculate),
                      icon: Icons.calculate_outlined,
                      expand: true,
                      onPressed: cubit.missingInputs(context).isEmpty
                          ? () => cubit.calculateGFR(context)
                          : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fields(BuildContext context) {
    final cubit = _cubit;
    final isNkf = cubit.equationType == GfrCalculatorCubit.equationNkfEgfr;
    final isSobh = cubit.equationType == 'Sobh Equation';
    final isMdrd = cubit.equationType == 'MDRD';
    final showCreatinine = !isNkf || cubit.showNkfCreatinineField;
    final showCystatin = isNkf && cubit.showNkfCystatinField;

    // Biomarker stays full-width so "Creatinine" / "Cystatin C" are never
    // squeezed into a half column with ellipsis.
    final fullWidth = <Widget>[
      if (isNkf)
        _choice(
          context,
          label: context.tr(AppStrings.nkfBiomarker),
          options: const [
            (
              GfrCalculatorCubit.nkfBiomarkerCreatinine,
              AppStrings.nkfUseCreatinine
            ),
            (
              GfrCalculatorCubit.nkfBiomarkerCystatin,
              AppStrings.nkfUseCystatin
            ),
            (GfrCalculatorCubit.nkfBiomarkerBoth, AppStrings.nkfUseBoth),
          ],
          selected: cubit.nkfBiomarkerMode,
          onChanged: (v) {
            if (v == GfrCalculatorCubit.nkfBiomarkerCreatinine) {
              _cystatin.clear();
            } else if (v == GfrCalculatorCubit.nkfBiomarkerCystatin) {
              _creatinine.clear();
            }
            cubit.changeNkfBiomarkerMode(v);
          },
        ),
    ];

    final fields = <Widget>[
      if (showCreatinine) _creatinineField(context),
      if (showCystatin)
        _number(
          context,
          key: 'cystatin',
          label: context.tr(AppStrings.cystatinCMgL),
          controller: _cystatin,
          input: GfrInput.cystatin,
          onChanged: cubit.changeCystatinValue,
        ),
      _number(
        context,
        key: 'age',
        label: context.tr(AppStrings.age),
        controller: _age,
        input: GfrInput.age,
        decimal: false,
        inputFormatters: gfrAgeInputFormatters,
        onChanged: (v) => cubit.ageForm = v,
      ),
      _choice(
        context,
        label: context.tr(AppStrings.gender),
        options: const [
          ('Male', AppStrings.male),
          ('Female', AppStrings.female),
        ],
        selected: cubit.genderForm,
        onChanged: cubit.changeGenderValue,
      ),
      if (isMdrd)
        _choice(
          context,
          label: context.tr(AppStrings.blackRace),
          options: const [('Yes', AppStrings.yes), ('No', AppStrings.no)],
          selected: cubit.isBlackForm,
          onChanged: cubit.changeBlackRaceValue,
        ),
      if (isSobh) ...[
        _number(
          context,
          key: 'height',
          label: context.tr(AppStrings.heightCm),
          controller: _height,
          input: GfrInput.height,
          onChanged: (v) => cubit.heightForm = v,
        ),
        _number(
          context,
          key: 'weight',
          label: context.tr(AppStrings.weightKg),
          controller: _weight,
          input: GfrInput.weight,
          onChanged: (v) => cubit.weightForm = v,
        ),
      ],
    ];

    final rows = <Widget>[];
    for (final field in fullWidth) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: AppSpace.lg));
      rows.add(field);
    }
    for (var i = 0; i < fields.length; i += 2) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: AppSpace.lg));
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: fields[i]),
            const SizedBox(width: AppSpace.xl),
            Expanded(
              child: i + 1 < fields.length ? fields[i + 1] : const SizedBox(),
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }

  Widget _creatinineField(BuildContext context) {
    final cubit = _cubit;
    const units = [
      (GfrCalculatorCubit.unitMgDl, AppStrings.creatinineUnitMgDl),
      (GfrCalculatorCubit.unitUmolL, AppStrings.creatinineUnitUmolL),
    ];
    return AppFieldLabel(
      label: cubit.creatinineFieldTitle(context),
      isRequired: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _input(
              context,
              key: 'creatinine',
              controller: _creatinine,
              input: GfrInput.creatinine,
              decimal: true,
              inputFormatters: gfrCreatinineInputFormatters,
              onChanged: (v) => cubit.creatinineForm = v,
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          SizedBox(
            width: 170,
            child: AppSegmentedChoice(
              options: [for (final u in units) context.tr(u.$2)],
              selected: context.tr(
                units.firstWhere((u) => u.$1 == cubit.creatinineUnit).$2,
              ),
              onChanged: (label) {
                for (final u in units) {
                  if (context.tr(u.$2) == label) {
                    cubit.changeCreatinineUnit(u.$1);
                  }
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _number(
    BuildContext context, {
    required String key,
    required String label,
    required TextEditingController controller,
    required GfrInput input,
    required ValueChanged<String> onChanged,
    bool decimal = true,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return AppFieldLabel(
      label: label,
      isRequired: true,
      child: _input(
        context,
        key: key,
        controller: controller,
        input: input,
        decimal: decimal,
        inputFormatters: inputFormatters,
        onChanged: onChanged,
      ),
    );
  }

  Widget _input(
    BuildContext context, {
    required String key,
    required TextEditingController controller,
    required GfrInput input,
    required bool decimal,
    required ValueChanged<String> onChanged,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return CustomTextFormField(
      key: ValueKey('gfr-$key'),
      title: '',
      textFormFieldController: controller,
      textInputType: TextInputType.numberWithOptions(decimal: decimal),
      inputFormatters: inputFormatters ?? gfrDecimalInputFormatters,
      validator: (value) => _cubit.inputProblem(context, input, value),
      onChanged: onChanged,
    );
  }

  Widget _choice(
    BuildContext context, {
    required String label,
    required List<(String, String)> options,
    required String selected,
    required ValueChanged<String> onChanged,
  }) {
    final labels = [for (final o in options) context.tr(o.$2)];
    final index = options.indexWhere((o) => o.$1 == selected);
    return AppFieldLabel(
      label: label,
      isRequired: true,
      child: AppSegmentedChoice(
        options: labels,
        selected: index < 0 ? null : labels[index],
        onChanged: (value) {
          final i = labels.indexOf(value ?? '');
          if (i >= 0) onChanged(options[i].$1);
        },
      ),
    );
  }
}

/// Live eGFR result panel: empty clinical cue, then value + KDIGO stage.
class _ResultPanel extends StatelessWidget {
  const _ResultPanel({required this.result});

  final ValueListenable<GfrDesktopResult?> result;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      key: const ValueKey('gfr-result'),
      padding: EdgeInsets.zero,
      child: ValueListenableBuilder<GfrDesktopResult?>(
        valueListenable: result,
        builder: (context, value, _) {
          final unit = context.tr(AppStrings.egfrUnitIndexed);
          final lines = <(String?, double)>[
            if (value?.singleEgfr != null) (null, value!.singleEgfr!),
            for (final l in value?.nkfResults ?? const <NkfEgfrResultLine>[])
              (context.tr(l.labelKey), l.egfr),
          ];
          final hasResult = lines.isNotEmpty;
          final stageColor =
              hasResult ? _stageColors[_stageIndex(lines.first.$2)] : t.primary;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(22, 20, 22, 18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      stageColor.withValues(alpha: dark ? 0.22 : 0.12),
                      t.surface,
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(AppStrings.estimatedGfr).toUpperCase(),
                      style: AppText.caption.copyWith(
                        color: t.muted,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: AppSpace.md),
                    if (!hasResult)
                      _EmptyResult(muted: t.muted, inkSoft: t.inkSoft)
                    else ...[
                      for (var i = 0; i < lines.length; i++) ...[
                        if (i > 0) const SizedBox(height: AppSpace.md),
                        if (lines[i].$1 != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              lines[i].$1!,
                              style: AppText.secondary.copyWith(
                                color: t.inkSoft,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        _Value(egfr: lines[i].$2, unit: unit, large: i == 0),
                      ],
                    ],
                  ],
                ),
              ),
              if (hasResult) ...[
                Divider(height: 1, color: t.divider),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 16, 22, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _StageBar(egfr: lines.first.$2),
                      const SizedBox(height: AppSpace.md),
                      Text(
                        value!.equationLabel,
                        style: AppText.caption.copyWith(color: t.muted),
                      ),
                      if (value.source != null) ...[
                        const SizedBox(height: 4),
                        GfrSourceLine(
                          source: value.source!,
                          style: AppText.caption.copyWith(color: t.muted),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _EmptyResult extends StatelessWidget {
  const _EmptyResult({required this.muted, required this.inkSoft});

  final Color muted;
  final Color inkSoft;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: muted.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.science_outlined, size: 26, color: muted),
          ),
          const SizedBox(height: AppSpace.md),
          Text(
            context.tr(AppStrings.gfrResultPlaceholder),
            textAlign: TextAlign.center,
            style: AppText.secondary.copyWith(color: inkSoft, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _Value extends StatelessWidget {
  const _Value({required this.egfr, required this.unit, required this.large});

  final double egfr;
  final String unit;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final stage = _stageIndex(egfr);
    final color = _stageColors[stage];
    final textColor = gfrCkdStageColor(
      egfr,
      dark: Theme.of(context).brightness == Brightness.dark,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: egfr.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: large ? 48 : 28,
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                  letterSpacing: -1,
                  color: textColor,
                ),
              ),
              TextSpan(
                text: '  $unit',
                style: AppText.secondary.copyWith(
                  color: t.muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: AppSpace.sm,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppRadius.pill),
                border: Border.all(color: color.withValues(alpha: 0.35)),
              ),
              child: Text(
                gfrCategoryText(context, egfr),
                style: AppText.caption.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              context.tr(_stages[stage].$3),
              style: AppText.secondary.copyWith(
                color: t.inkSoft,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Six KDIGO segments, G1–G5, with the current stage emphasized.
class _StageBar extends StatelessWidget {
  const _StageBar({required this.egfr});

  final double egfr;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final current = _stageIndex(egfr);
    return Row(
      children: [
        for (var i = 0; i < _stages.length; i++) ...[
          if (i > 0) const SizedBox(width: 5),
          Expanded(
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOut,
                  height: i == current ? 10 : 6,
                  decoration: BoxDecoration(
                    color: _stageColors[i].withValues(
                      alpha: i == current ? 1 : 0.28,
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    boxShadow: i == current
                        ? [
                            BoxShadow(
                              color: _stageColors[i].withValues(alpha: 0.35),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _stages[i].$1,
                  style: AppText.caption.copyWith(
                    color: i == current ? t.ink : t.muted,
                    fontWeight:
                        i == current ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
                Text(
                  _stages[i].$2,
                  style: AppText.caption.copyWith(
                    fontSize: 10,
                    color: t.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Saved calculations, newest first, with delete and Clear all.
class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.history,
    required this.onRemove,
    required this.onClearAll,
  });

  final List<GFRCalculatorHistoryModelResponse> history;
  final Future<void> Function(int index) onRemove;
  final VoidCallback onClearAll;

  String _time(BuildContext context, String? raw) {
    final dt = DateTime.tryParse(raw ?? '');
    if (dt == null) return raw ?? '—';
    final now = DateTime.now();
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      return '${context.tr(AppStrings.today)} ${DateFormat('HH:mm').format(dt)}';
    }
    return DateFormat('dd MMM yyyy HH:mm').format(dt);
  }

  String _equation(BuildContext context, String? type) {
    if (type == null || type.isEmpty) return '—';
    if (type == 'CKD-EPI') return 'CKD-EPI (2021)';
    if (type == 'MDRD') return 'MDRD (2006)';
    if (type == GfrCalculatorCubit.equationNkfEgfr) {
      return context.tr(AppStrings.nkfEgfrCalculator);
    }
    return type;
  }

  String _inputs(BuildContext context, GFRCalculatorHistoryModelResponse e) {
    final unit = context.tr(
      e.creatinineUnit == GfrCalculatorCubit.unitUmolL
          ? AppStrings.creatinineUnitUmolL
          : AppStrings.creatinineUnitMgDl,
    );
    return [
      if ((e.creatinine ?? '—') != '—') 'Cr ${e.creatinine} $unit',
      if ((e.cystatin ?? '').isNotEmpty) 'Cys C ${e.cystatin}',
      if ((e.height ?? '').isNotEmpty) '${e.height} cm',
      if ((e.weight ?? '').isNotEmpty) '${e.weight} kg',
      '${context.tr(AppStrings.age)} ${e.age ?? '—'}',
      context.tr(e.gender ?? '—'),
    ].join(' · ');
  }

  List<double> _values(GFRCalculatorHistoryModelResponse e) {
    final nkf = parseNkfHistoryResult(e.result);
    if (nkf != null) return [for (final l in nkf) l.egfr];
    final v = double.tryParse(e.result ?? '');
    return v == null || !v.isFinite ? const [] : [v];
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(22, 16, 18, 14),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: t.primarySoft,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    Icons.history_rounded,
                    size: 18,
                    color: t.primaryText,
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr(AppStrings.gfrHistory),
                        style: AppText.cardTitle.copyWith(
                          fontSize: 16,
                          color: t.ink,
                        ),
                      ),
                      Text(
                        context.tr(AppStrings.keptOnThisDeviceOnly),
                        style: AppText.caption.copyWith(color: t.muted),
                      ),
                    ],
                  ),
                ),
                if (history.isNotEmpty)
                  AppButton.secondary(
                    key: const ValueKey('gfr-clear-history'),
                    label: context.tr(AppStrings.gfrClearAllHistory),
                    size: AppButtonSize.small,
                    onPressed: onClearAll,
                  ),
              ],
            ),
          ),
          Divider(height: 1, color: t.divider),
          if (history.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 28, 22, 32),
              child: AppEmptyState(
                message: context.tr(AppStrings.gfrNoHistoryYet),
              ),
            )
          else
            AppDataTable(
              columns: [
                AppTableColumn(context.tr(AppStrings.timeLabel), width: 150),
                AppTableColumn(
                  context.tr(AppStrings.equationLabel),
                  width: 140,
                ),
                AppTableColumn(context.tr(AppStrings.inputsLabel), flex: 3),
                AppTableColumn(context.tr(AppStrings.egfrLabel), width: 110),
                AppTableColumn(context.tr(AppStrings.stageLabel), width: 70),
                const AppTableColumn('', width: 40),
              ],
              rows: [
                for (var i = history.length - 1; i >= 0; i--)
                  _row(context, history[i], i),
              ],
            ),
        ],
      ),
    );
  }

  List<Widget> _row(
    BuildContext context,
    GFRCalculatorHistoryModelResponse e,
    int index,
  ) {
    final t = context.tokens;
    final values = _values(e);
    final first = values.isEmpty ? null : values.first;
    return [
      Text(_time(context, e.date)),
      Text(
        _equation(context, e.equationType),
        style: AppText.secondary.copyWith(color: t.ink),
      ),
      Text(_inputs(context, e), maxLines: 2, overflow: TextOverflow.ellipsis),
      Text(
        values.isEmpty
            ? '—'
            : values.map((v) => v.toStringAsFixed(1)).join(' / '),
        style: AppText.secondary.copyWith(
          color: first == null
              ? t.muted
              : gfrCkdStageColor(
                  first,
                  dark: Theme.of(context).brightness == Brightness.dark,
                ),
          fontWeight: FontWeight.w700,
        ),
      ),
      Text(first == null ? '—' : gfrCkdStageLabel(first)),
      AppIconButton(
        icon: Icons.close_rounded,
        tooltip: context.tr(AppStrings.delete),
        onPressed: () => onRemove(index),
      ),
    ];
  }
}
