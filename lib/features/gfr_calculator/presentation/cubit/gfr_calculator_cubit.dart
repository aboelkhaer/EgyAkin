import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/shared/widgets/ask_first.dart';
import 'package:egy_akin/features/gfr_calculator/data/datasources/gfr_calculator_history_storage.dart';
import 'package:egy_akin/features/gfr_calculator/data/models/gfr_calculator_model_response.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/utils/gfr_equation_formulas.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/utils/gfr_history_result_codec.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/utils/gfr_input.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/utils/gfr_start.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/widgets/gfr_result_dialog.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';
import 'dart:math';
import 'package:egy_akin/features/v4_form/domain/number_normalizer.dart';
import '../../../../exports.dart';

class GfrCalculatorCubit extends SafeCubit<GfrCalculatorState> {
  GfrCalculatorCubit(this._preferences)
      : _historyStorage = GfrCalculatorHistoryStorage(),
        super(const GfrCalculatorState.initial(0)) {
    for (final input in GfrInput.values) {
      _boxes[input]!.addListener(() => _onText(input));
    }
    loadHistory();
  }

  static GfrCalculatorCubit get(context) => BlocProvider.of(context);

  final AppPreferences _preferences;
  final GfrCalculatorHistoryStorage _historyStorage;

  static const String equationNkfEgfr = 'NKF eGFR';
  static const String nkfBiomarkerCreatinine = 'creatinine';
  static const String nkfBiomarkerCystatin = 'cystatin';
  static const String nkfBiomarkerBoth = 'both';

  /// Equations expect mg/dL; divide µmol/L by this before computing.
  static const double creatinineUmolPerMgDl = 88.4;
  static const String unitMgDl = 'mg/dL';
  static const String unitUmolL = 'umol/L';

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  /// Goes up with every change of a value, the unit, the sex or the equation;
  /// Calculate listens to it, and a result on the screen goes with it.
  final ValueNotifier<int> typed = ValueNotifier(0);

  final Map<GfrInput, TextEditingController> _boxes = {
    for (final input in GfrInput.values) input: TextEditingController(),
  };
  final Map<GfrInput, String> _lastText = {};

  /// The box of one number, shared by the phone and the desktop page.
  TextEditingController box(GfrInput input) => _boxes[input]!;

  /// A controller also calls when only the caret moves.
  void _onText(GfrInput input) {
    final text = _value(input);
    if (text == (_lastText[input] ?? '')) return;
    _lastText[input] = text;
    typed.value++;
  }

  String _value(GfrInput input) => _boxes[input]!.text;
  void _setValue(GfrInput input, String value) {
    if (value != _value(input)) _boxes[input]!.text = value;
  }

  /// The patient's file the values came from, until the form is cleared or
  /// filled from the history.
  GfrStart? filledFrom;

  /// Fills the form from a patient's file. CKD-EPI and mg/dL, as it starts.
  void fillFrom(GfrStart? start) {
    if (start == null || start.isEmpty) return;
    filledFrom = start;
    genderForm = switch (start.gender?.toLowerCase()) {
      'male' => 'Male',
      'female' => 'Female',
      _ => '',
    };
    ageForm = '${start.age ?? ''}';
    creatinineForm = start.creatinine == null ? '' : _plain(start.creatinine!);
    _changed();
  }

  /// "1.8", "2": no trailing zeros.
  static String _plain(num value) =>
      value == value.roundToDouble() ? value.toStringAsFixed(0) : '$value';

  void _changed() {
    typed.value++;
    emit(GfrCalculatorState.initial(changesCounter += 1));
  }

  String get ageForm => _value(GfrInput.age);
  set ageForm(String value) => _setValue(GfrInput.age, value);
  String get creatinineForm => _value(GfrInput.creatinine);
  set creatinineForm(String value) => _setValue(GfrInput.creatinine, value);
  String get cystatinForm => _value(GfrInput.cystatin);
  set cystatinForm(String value) => _setValue(GfrInput.cystatin, value);
  String get heightForm => _value(GfrInput.height);
  set heightForm(String value) => _setValue(GfrInput.height, value);
  String get weightForm => _value(GfrInput.weight);
  set weightForm(String value) => _setValue(GfrInput.weight, value);

  /// True after Calculate refused a value: each box then follows its text, so
  /// a corrected one loses its message.
  bool showProblems = false;

  /// The boxes on the screen that are still empty, in their order.
  List<String> missingInputs(BuildContext context) {
    final nkf = equationType == equationNkfEgfr;
    final sobh = equationType == 'Sobh Equation';
    return [
      for (final (input, shown, label) in [
        (
          GfrInput.creatinine,
          !nkf || showNkfCreatinineField,
          creatinineFieldTitle(context),
        ),
        (
          GfrInput.cystatin,
          nkf && showNkfCystatinField,
          context.tr(AppStrings.cystatinCMgL),
        ),
        (GfrInput.height, sobh, context.tr(AppStrings.heightCm)),
        (GfrInput.weight, sobh, context.tr(AppStrings.weightKg)),
        (GfrInput.age, true, context.tr(AppStrings.age)),
      ])
        if (shown && _value(input).trim().isEmpty) label,
      if (asksSex && genderForm.isEmpty) context.tr(AppStrings.gender),
    ];
  }

  @override
  Future<void> close() {
    typed.dispose();
    for (final box in _boxes.values) {
      box.dispose();
    }
    return super.close();
  }

  /// `Male`, `Female` or empty until the doctor chooses: nothing is chosen
  /// for them, a wrong sex changes the result by about a third.
  String genderForm = '';
  String equationType = equationNkfEgfr;
  int changesCounter = 0;
  String nkfBiomarkerMode = nkfBiomarkerCreatinine;
  /// Stored as [unitMgDl] or [unitUmolL].
  String creatinineUnit = unitMgDl;
  List<GFRCalculatorHistoryModelResponse> gfrHistory = [];

  /// Sobh's formula has no sex in it.
  bool get asksSex => equationType != 'Sobh Equation';

  bool get isCreatinineUmol => creatinineUnit == unitUmolL;

  /// Why the typed value of a box cannot be used, or null when it can.
  String? inputProblem(BuildContext context, GfrInput input, String? text) {
    if (input == GfrInput.age && PatientApiSwitch.useV4) {
      final age = NumberNormalizer.parse(text ?? '');
      if (age != null && age < input.min) {
        return context.tr(
          'This calculator is for adults. For a child, open the patient file: it uses a children\'s formula.',
        );
      }
    }
    return input.problem(
        text,
        (key) => context.tr(key),
        perUnit: input == GfrInput.creatinine && isCreatinineUmol
            ? creatinineUmolPerMgDl
            : 1,
      );
  }

  String creatinineFieldTitle(BuildContext context) => context.tr(
        isCreatinineUmol
            ? AppStrings.creatinineUmolL
            : AppStrings.creatinineMgDl,
      );

  /// What was typed before the unit was changed, so that going back gives the
  /// same number and not one rounded twice.
  ({String text, String unit, String shown})? _beforeUnitChange;

  /// Turns the number already typed into the new unit.
  void changeCreatinineUnit(String unit) {
    final next = unit == unitUmolL ? unitUmolL : unitMgDl;
    if (next == creatinineUnit) return;
    final text = creatinineForm;
    final before = _beforeUnitChange;
    final value = NumberNormalizer.parse(text);
    if (before != null && before.unit == next && before.shown == text) {
      creatinineForm = before.text;
      _beforeUnitChange = null;
    } else if (value != null) {
      creatinineForm = next == unitUmolL
          ? (value * creatinineUmolPerMgDl).toStringAsFixed(0)
          : _plain(
              double.parse((value / creatinineUmolPerMgDl).toStringAsFixed(2)),
            );
      _beforeUnitChange = (
        text: text,
        unit: creatinineUnit,
        shown: creatinineForm,
      );
    }
    creatinineUnit = next;
    _changed();
  }

  Future<void> loadHistory() async {
    gfrHistory = await _historyStorage.load(_preferences);
    emit(GfrCalculatorState.initial(changesCounter += 1));
  }

  Future<void> _persistHistory() async {
    await _historyStorage.save(_preferences, gfrHistory);
    emit(GfrCalculatorState.initial(changesCounter += 1));
  }

  Future<void> _appendHistoryEntry(
    GFRCalculatorHistoryModelResponse entry,
  ) async {
    var updated = [...gfrHistory, entry];
    if (updated.length > GfrCalculatorHistoryStorage.maxEntries) {
      updated = updated.sublist(updated.length - GfrCalculatorHistoryStorage.maxEntries);
    }
    gfrHistory = updated;
    await _persistHistory();
  }

  Future<void> removeHistoryEntry(int index) async {
    if (index < 0 || index >= gfrHistory.length) return;
    gfrHistory = [...gfrHistory]..removeAt(index);
    await _persistHistory();
  }

  /// Puts back a line removed a moment ago.
  Future<void> restoreHistoryEntry(
    int index,
    GFRCalculatorHistoryModelResponse entry,
  ) async {
    gfrHistory = [...gfrHistory]
      ..insert(index.clamp(0, gfrHistory.length), entry);
    await _persistHistory();
  }

  /// Fills the form with a saved line. An older line may lack a value (the
  /// height and weight of Sobh); its box then stays empty and is asked for.
  void useHistoryEntry(GFRCalculatorHistoryModelResponse entry) {
    String text(String? saved) => saved == null || saved == '—' ? '' : saved;
    final creatinine = text(entry.creatinine);
    final cystatin = text(entry.cystatin);
    filledFrom = null;
    _beforeUnitChange = null;
    showProblems = false;
    formKey.currentState?.reset();
    equationType = switch (entry.equationType) {
      final type? when type == 'MDRD' || type == 'Sobh Equation' => type,
      _ => equationNkfEgfr,
    };
    nkfBiomarkerMode = switch ((creatinine.isEmpty, cystatin.isEmpty)) {
      (false, false) => nkfBiomarkerBoth,
      (true, false) => nkfBiomarkerCystatin,
      _ => nkfBiomarkerCreatinine,
    };
    creatinineUnit =
        entry.creatinineUnit == unitUmolL ? unitUmolL : unitMgDl;
    creatinineForm = creatinine;
    cystatinForm = cystatin;
    heightForm = text(entry.height);
    weightForm = text(entry.weight);
    ageForm = text(entry.age);
    genderForm = text(entry.gender);
    _changed();
  }

  Future<void> confirmClearAllHistory(
    BuildContext context, {
    Future<void> Function()? onConfirmed,
  }) async {
    if (gfrHistory.isEmpty) return;
    final sure = await askToDelete(
      context,
      title: context.tr('Delete all your results?'),
      message: context
          .tr('Results on this device: {count}. This cannot be undone.')
          .replaceAll('{count}', '${gfrHistory.length}'),
      yes: context.tr(AppStrings.gfrClearAllHistory),
    );
    if (sure && !isClosed) await (onConfirmed ?? clearAllHistory)();
  }

  Future<void> clearAllHistory() async {
    gfrHistory = [];
    await _historyStorage.clear(_preferences);
    emit(GfrCalculatorState.initial(changesCounter += 1));
  }

  changeGenderValue(String value) {
    genderForm = value;
    _changed();
  }

  changeEquationTypeValue(String value) {
    equationType = value;
    if (value == equationNkfEgfr) {
      nkfBiomarkerMode = nkfBiomarkerCreatinine;
      // Its box is not on the screen now: the value must not count unseen.
      cystatinForm = '';
    }
    _changed();
  }

  void changeNkfBiomarkerMode(String value) {
    nkfBiomarkerMode = value;
    if (value == nkfBiomarkerCreatinine) {
      cystatinForm = '';
    } else if (value == nkfBiomarkerCystatin) {
      creatinineForm = '';
    }
    _changed();
  }

  bool get showNkfCreatinineField =>
      nkfBiomarkerMode == nkfBiomarkerCreatinine ||
      nkfBiomarkerMode == nkfBiomarkerBoth;

  bool get showNkfCystatinField =>
      nkfBiomarkerMode == nkfBiomarkerCystatin ||
      nkfBiomarkerMode == nkfBiomarkerBoth;

  /// MDRD eGFR (Levey 2006, IDMS-standardized creatinine), without its old
  /// race factor.
  /// https://www.mdcalc.com/calc/76/mdrd-gfr-equation
  double calculateGFRForMDRD2006({
    required double scr,
    required int age,
    required bool isFemale,
  }) {
    return (175.0 *
            pow(scr, -1.154) *
            pow(age, -0.203) *
            (isFemale ? 0.742 : 1.0))
        .toDouble();
  }

  double calculateSobhCcr(
      int age, double weight, double height, double serumCreatinine) {
    return ((140 - age) / serumCreatinine) *
        pow(weight, 0.54) *
        pow(height, 0.40) *
        0.014;
  }

  double? _parseOptionalDouble(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return parseDouble(trimmed);
  }

  double parseDouble(String value) {
    final parsed = NumberNormalizer.parse(value);
    if (parsed == null) {
      throw const FormatException('Not one plain number');
    }
    return parsed;
  }

  String _equationLabel(BuildContext context) {
    switch (equationType) {
      case 'MDRD':
        return 'MDRD (2006)';
      case equationNkfEgfr:
        return context.tr(AppStrings.nkfEgfrCalculator);
      case 'CKD-EPI':
        return 'CKD-EPI (2021)';
      default:
        return equationType;
    }
  }

  /// "60 years"; an age that isn't a whole number (0.5) keeps its own digits.
  String _yearsText(BuildContext context, String age) {
    final whole = int.tryParse(age);
    return whole == null
        ? context.tr('{n} years').replaceAll('{n}', age)
        : context.trCount('{n} years', whole);
  }

  /// "Male · 60 years · Creatinine 1.8 mg/dL": what a result was worked out
  /// from, shown with it.
  String _inputsText(BuildContext context) {
    final nkf = equationType == equationNkfEgfr;
    final sobh = equationType == 'Sobh Equation';
    return [
      if (!sobh) context.tr(genderForm),
      _yearsText(context, ageForm.trim()),
      if (!nkf || showNkfCreatinineField)
        '${context.tr(AppStrings.nkfUseCreatinine)} ${creatinineForm.trim()} '
            '${context.tr(isCreatinineUmol ? AppStrings.creatinineUnitUmolL : AppStrings.creatinineUnitMgDl)}',
      if (nkf && showNkfCystatinField)
        '${context.tr(AppStrings.nkfUseCystatin)} ${cystatinForm.trim()} mg/L',
      if (sobh) '${heightForm.trim()} cm',
      if (sobh) '${weightForm.trim()} kg',
    ].map((part) => '\u2068$part\u2069').join(' · ');
  }

  Future<void> calculateGFR(BuildContext context) async {
    if (asksSex && genderForm.isEmpty) return;
    final valid = formKey.currentState?.validate() ?? false;
    if (showProblems == valid) {
      showProblems = !valid;
      emit(GfrCalculatorState.initial(changesCounter += 1));
    }
    if (valid) {
      final inputs = _inputsText(context);
      final data = GFRCalculatorModelResponse(
        age: ageForm,
        creatinine: creatinineForm,
        gender: genderForm,
        equationType: equationType,
        height: heightForm,
        weight: weightForm,
      );

      try {
        final age = int.parse(data.age!);
        final isFemale = data.gender == 'Female';
        final nkf = equationType == equationNkfEgfr;
        // Only what the doctor sees on the screen goes into the result.
        final rawCreatinine = !nkf || showNkfCreatinineField
            ? _parseOptionalDouble(creatinineForm)
            : null;
        final creatinine = rawCreatinine == null
            ? null
            : (creatinineUnit == unitUmolL
                ? rawCreatinine / creatinineUmolPerMgDl
                : rawCreatinine);
        final cystatin = nkf && showNkfCystatinField
            ? _parseOptionalDouble(cystatinForm)
            : null;

        // The form stops these; a zero from a box no longer on the screen would
        // print "Infinity".
        if ((creatinine ?? 1) <= 0 || (cystatin ?? 1) <= 0) {
          throw const FormatException('A marker must be above zero');
        }

        if (nkf) {
          if (creatinine == null && cystatin == null) {
            throw const FormatException('Missing biomarkers');
          }

          final results = computeNkfEgfrResults(
            age: age,
            isFemale: isFemale,
            scr: creatinine,
            scys: cystatin,
          );

          if (results.isEmpty) {
            throw const FormatException('No results');
          }

          await _appendHistoryEntry(
            GFRCalculatorHistoryModelResponse(
              age: age.toString(),
              creatinine: rawCreatinine == null ? '—' : _plain(rawCreatinine),
              creatinineUnit: creatinineUnit,
              cystatin: cystatin == null ? null : _plain(cystatin),
              gender: genderForm,
              result: encodeNkfHistoryResult(results),
              date: DateTime.now().toString(),
              equationType: equationType,
            ),
          );

          unawaited(
            AppAnalytics.track('egfr_calculated', {'equation': 'nkf'}),
          );
          if (!context.mounted) return;
          showGfrResultDialog(
            context: context,
            equationLabel: _equationLabel(context),
            inputs: inputs,
            nkfResults: results,
            source: gfrEquationSource(equationType, nkfResults: results),
          );
          return;
        }

        if (creatinine == null) {
          throw const FormatException('Creatinine required');
        }

        double height, weight;
        if (equationType == 'MDRD') {
          height = 0;
          weight = 0;
        } else {
          if (data.height!.isEmpty) {
            throw const FormatException('Height is required for Sobh formula');
          }
          if (data.weight!.isEmpty) {
            throw const FormatException('Weight is required for Sobh formula');
          }
          height = parseDouble(data.height!);
          weight = parseDouble(data.weight!);
        }

        final double gfr;
        if (equationType == 'MDRD') {
          gfr = calculateGFRForMDRD2006(
            scr: creatinine,
            age: age,
            isFemale: isFemale,
          );
        } else {
          gfr = calculateSobhCcr(age, weight, height, creatinine);
        }

        await _appendHistoryEntry(
          GFRCalculatorHistoryModelResponse(
            age: age.toString(),
            creatinine: _plain(rawCreatinine ?? creatinine),
            creatinineUnit: creatinineUnit,
            gender: asksSex ? genderForm : null,
            result: gfr.toStringAsFixed(3),
            date: DateTime.now().toString(),
            equationType: equationType,
            height: equationType == 'MDRD' ? null : heightForm.trim(),
            weight: equationType == 'MDRD' ? null : weightForm.trim(),
          ),
        );

        unawaited(
          AppAnalytics.track('egfr_calculated', {
            'equation': equationType == 'MDRD' ? 'mdrd' : 'sobh',
          }),
        );
        if (!context.mounted) return;
        showGfrResultDialog(
          context: context,
          equationLabel: _equationLabel(context),
          inputs: inputs,
          singleEgfr: gfr,
          indexed: equationType != 'Sobh Equation',
          source: gfrEquationSource(equationType),
        );
      } catch (e) {
        debugPrint('Error parsing input: $e');
        unawaited(
          AppAnalytics.track('egfr_input_invalid', {'source': 'calculator'}),
        );
        if (!context.mounted) return;
        showCustomDialog(
          context: context,
          title: context.tr(AppStrings.inputError),
          description: context.tr(AppStrings.pleaseEnterValidInputValues),
          coloredButtonText: context.tr(AppStrings.ok),
          coloredButtonOnTap: () => Navigator.of(context).pop(),
          isNoColorShow: false,
        );
      }
    }
  }

  void resetForm() {
    showProblems = false;
    // First: it puts each box back to what it opened with.
    formKey.currentState?.reset();
    for (final input in GfrInput.values) {
      _setValue(input, '');
    }
    genderForm = '';
    equationType = equationNkfEgfr;
    nkfBiomarkerMode = nkfBiomarkerCreatinine;
    creatinineUnit = unitMgDl;
    filledFrom = null;
    _beforeUnitChange = null;
    _changed();
  }
}
