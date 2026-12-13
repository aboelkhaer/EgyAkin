import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/gfr_calculator/data/models/gfr_calculator_model_response.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/utils/gfr_equation_formulas.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/utils/gfr_history_result_codec.dart';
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
  Color(0xFF16A34A),
  Color(0xFF65A30D),
  Color(0xFFCA8A04),
  Color(0xFFEA580C),
  Color(0xFFDC2626),
  Color(0xFFB91C1C),
];

int _stageIndex(double egfr) =>
    _stages.indexWhere((s) => s.$1 == gfrCkdStageLabel(egfr));

/// Desktop GFR calculator (≥ 900px): the equation as a segmented control,
/// the fields for that equation, the result in a card beside the form instead
/// of the popup, and the history kept on this device as a table. All values,
/// the calculation and the history stay in [GfrCalculatorCubit].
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
    return GfrDesktopResultScope(
      result: _result,
      child: Material(
        color: t.page,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 20, 28, 32),
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: ContentWidth.wide),
              child: BlocBuilder<GfrCalculatorCubit, GfrCalculatorState>(
                builder: (context, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppPageHeader(
                      overline: context.tr(AppStrings.clinicalTools),
                      title: context.tr(AppStrings.gfrCalculator),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    LayoutBuilder(
                      builder: (context, box) {
                        final form = _formCard(context);
                        final result = _ResultCard(result: _result);
                        if (box.maxWidth < 960) {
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
                            Expanded(child: form),
                            const SizedBox(width: AppSpace.xl),
                            SizedBox(width: 380, child: result),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpace.lg,
              runSpacing: AppSpace.sm,
              children: [
                Text(
                  context.tr(AppStrings.patientValues),
                  style: AppText.cardTitle.copyWith(fontSize: 17, color: t.ink),
                ),
                AppSegmentedTabs(
                  key: const ValueKey('gfr-equation'),
                  labels: [for (final e in _equations) context.tr(e.$2)],
                  selectedIndex: selected < 0 ? 0 : selected,
                  onChanged: (i) => cubit.changeEquationTypeValue(_equations[i].$1),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: t.divider),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Form(key: cubit.formKey, child: _fields(context)),
          ),
          Divider(height: 1, color: t.divider),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppButton.secondary(
                  label: context.tr(AppStrings.clear),
                  onPressed: _clear,
                ),
                const SizedBox(width: 10),
                // The calculation reads the scope above, so it needs a
                // context under it.
                Builder(
                  builder: (context) => AppButton(
                    key: const ValueKey('gfr-calculate'),
                    label: context.tr(AppStrings.calculate),
                    onPressed: () => cubit.calculateGFR(context),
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

    final fields = <Widget>[
      if (isNkf)
        _choice(
          context,
          label: context.tr(AppStrings.nkfBiomarker),
          options: const [
            (GfrCalculatorCubit.nkfBiomarkerCreatinine, AppStrings.nkfUseCreatinine),
            (GfrCalculatorCubit.nkfBiomarkerCystatin, AppStrings.nkfUseCystatin),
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
      if (showCreatinine) _creatinineField(context),
      if (showCystatin)
        _number(
          context,
          key: 'cystatin',
          label: context.tr(AppStrings.cystatinCMgL),
          controller: _cystatin,
          error: AppStrings.pleaseEnterCystatinLevel,
          onChanged: cubit.changeCystatinValue,
        ),
      _number(
        context,
        key: 'age',
        label: context.tr(AppStrings.age),
        controller: _age,
        error: AppStrings.pleaseEnterAge,
        decimal: false,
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
          error: AppStrings.pleaseEnterHeight,
          onChanged: (v) => cubit.heightForm = v,
        ),
        _number(
          context,
          key: 'weight',
          label: context.tr(AppStrings.weightKg),
          controller: _weight,
          error: AppStrings.pleaseEnterWeight,
          onChanged: (v) => cubit.weightForm = v,
        ),
      ],
    ];

    final rows = <Widget>[];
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
              error: AppStrings.pleaseEnterCreatinineLevel,
              decimal: true,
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
    required String error,
    required ValueChanged<String> onChanged,
    bool decimal = true,
  }) {
    return AppFieldLabel(
      label: label,
      isRequired: true,
      child: _input(
        context,
        key: key,
        controller: controller,
        error: error,
        decimal: decimal,
        onChanged: onChanged,
      ),
    );
  }

  Widget _input(
    BuildContext context, {
    required String key,
    required TextEditingController controller,
    required String error,
    required bool decimal,
    required ValueChanged<String> onChanged,
  }) {
    return CustomTextFormField(
      key: ValueKey('gfr-$key'),
      title: '',
      textFormFieldController: controller,
      textInputType: TextInputType.numberWithOptions(decimal: decimal),
      validator: (value) => value == null || value.trim().isEmpty
          ? context.tr(error)
          : null,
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

/// The estimated GFR with its stage and the G1–G5 bar; a hint until the
/// first calculation.
class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});

  final ValueListenable<GfrDesktopResult?> result;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AppCard(
      key: const ValueKey('gfr-result'),
      padding: const EdgeInsets.all(20),
      child: ValueListenableBuilder<GfrDesktopResult?>(
        valueListenable: result,
        builder: (context, value, _) {
          final unit = context.tr(AppStrings.egfrUnitIndexed);
          final lines = <(String?, double)>[
            if (value?.singleEgfr != null) (null, value!.singleEgfr!),
            for (final l in value?.nkfResults ?? const <NkfEgfrResultLine>[])
              (context.tr(l.labelKey), l.egfr),
          ];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.tr(AppStrings.estimatedGfr).toUpperCase(),
                style: AppText.caption.copyWith(
                  color: t.muted,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: AppSpace.sm),
              if (lines.isEmpty)
                Text(
                  context.tr(AppStrings.gfrResultPlaceholder),
                  style: AppText.secondary.copyWith(color: t.muted),
                )
              else ...[
                for (var i = 0; i < lines.length; i++) ...[
                  if (i > 0) const SizedBox(height: AppSpace.md),
                  if (lines[i].$1 != null)
                    Text(
                      lines[i].$1!,
                      style: AppText.secondary.copyWith(
                        color: t.inkSoft,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  _Value(egfr: lines[i].$2, unit: unit, large: i == 0),
                ],
                const SizedBox(height: AppSpace.lg),
                _StageBar(egfr: lines.first.$2),
                const SizedBox(height: AppSpace.md),
                Text(
                  value!.equationLabel,
                  style: AppText.caption.copyWith(color: t.muted),
                ),
              ],
            ],
          );
        },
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: egfr.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: large ? 40 : 26,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                  color: color,
                ),
              ),
              TextSpan(
                text: '  $unit',
                style: AppText.secondary.copyWith(color: t.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: AppSpace.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                '${context.tr(AppStrings.stageLabel)} ${_stages[stage].$1}',
                style: AppText.caption.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              context.tr(_stages[stage].$3),
              style: AppText.secondary.copyWith(color: t.inkSoft),
            ),
          ],
        ),
      ],
    );
  }
}

/// Six segments, G1 to G5, with the current one in full colour.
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
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: Column(
              children: [
                Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: _stageColors[i].withValues(
                      alpha: i == current ? 1 : 0.3,
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _stages[i].$1,
                  style: AppText.caption.copyWith(
                    color: i == current ? t.ink : t.muted,
                    fontWeight: i == current ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                Text(
                  _stages[i].$2,
                  style: AppText.caption.copyWith(fontSize: 11, color: t.muted),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// The saved calculations, newest first, with delete and Clear all.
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
    return v == null ? const [] : [v];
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
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
            child: Row(
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: context.tr(AppStrings.gfrHistory),
                          style: AppText.cardTitle.copyWith(
                            fontSize: 17,
                            color: t.ink,
                          ),
                        ),
                        TextSpan(
                          text:
                              ' · ${context.tr(AppStrings.keptOnThisDeviceOnly)}',
                          style: AppText.secondary.copyWith(color: t.muted),
                        ),
                      ],
                    ),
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
          if (history.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: AppEmptyState(
                message: context.tr(AppStrings.gfrNoHistoryYet),
              ),
            )
          else
            AppDataTable(
              columns: [
                AppTableColumn(context.tr(AppStrings.timeLabel), width: 150),
                AppTableColumn(context.tr(AppStrings.equationLabel), width: 140),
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
          color: first == null ? t.muted : _stageColors[_stageIndex(first)],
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
