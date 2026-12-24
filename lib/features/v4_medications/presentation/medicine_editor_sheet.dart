import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_lookup/dictionary_lookup.dart';
import '../../v4_form/presentation/widgets/v4_question_field.dart'
    show LongOptionPicker;
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/medications_api.dart';
import '../domain/medication_models.dart';
import 'drug_card_sheet.dart';
import 'drug_picker_sheet.dart';
import 'medications_labels.dart';

/// Opens the medicine editor (spec 4.6). [save] sends the draft and
/// throws on failure (the sheet shows the error and stays open).
Future<bool?> showMedicineEditor(
  BuildContext context, {
  required MedicationsApi api,
  required MedicationOptions options,
  required MedicationSetting setting,
  required Future<void> Function(MedicationDraft draft) save,
  Medication? initial,
  String? patientId,
  num? egfr,
}) => showCentersSheet<bool>(
  context,
  builder: (_) => MedicineEditor(
    api: api,
    options: options,
    setting: setting,
    save: save,
    initial: initial,
    patientId: patientId,
    egfr: egfr,
  ),
);

class MedicineEditor extends StatefulWidget {
  const MedicineEditor({
    super.key,
    required this.api,
    required this.options,
    required this.setting,
    required this.save,
    this.initial,
    this.patientId,
    this.egfr,
  });

  final MedicationsApi api;
  final MedicationOptions options;
  final MedicationSetting setting;
  final Future<void> Function(MedicationDraft draft) save;
  final Medication? initial;
  final String? patientId;

  /// The patient's latest eGFR, shown with the drug card link.
  final num? egfr;

  @override
  State<MedicineEditor> createState() => _MedicineEditorState();
}

class _MedicineEditorState extends State<MedicineEditor> {
  late MedicationSetting _setting = widget.initial?.setting ?? widget.setting;
  late String? _name = widget.initial?.name;
  late String? _drugId = widget.initial?.drugId;
  late String? _genericId = widget.initial?.genericId;
  late String? _strength = widget.initial?.strength;
  late String? _form = widget.initial?.form;
  late String? _route = widget.initial?.route;
  late String _dose = widget.initial?.dose ?? '';
  late String? _doseUnit = widget.initial?.doseUnit;
  late String? _frequency = widget.initial?.frequency;
  late DateTime? _start =
      widget.initial?.startDate ??
      (widget.initial == null ? DateTime.now() : null);
  late DateTime? _end = widget.initial?.endDate;
  late bool _ongoing =
      widget.initial?.ongoing ?? widget.initial?.endDate == null;
  late String _indication = widget.initial?.indicationText ?? '';
  late String? _indicationCode = widget.initial?.indicationCode;
  late String? _adherence = widget.initial?.adherence;
  List<String> _strengths = const [];

  /// The picked drug, to follow a change of strength.
  PickedDrug? _picked;

  /// The chosen directory drug's own form and route: accepted as they are.
  String? _drugForm;
  String? _drugRoute;
  bool _saving = false;
  String? _error;

  /// 422 lines under the fields, by the server's key (`form`, `route`).
  Map<String, String> _fieldErrors = const {};

  Future<void> _pickDrug() async {
    final picked = await showDrugPicker(
      context,
      api: widget.api,
      patientId: widget.patientId,
    );
    if (picked == null || !mounted) return;
    setState(() {
      // What describes the old drug goes with it; before the first pick it
      // is what the doctor typed.
      if (_name != null) _strength = _form = _route = null;
      _picked = picked;
      _name = picked.name;
      final p = picked.product;
      _drugId = p == null || p.id.isEmpty ? null : p.id;
      _genericId = picked.genericId;
      _strength = p?.strength ?? _strength;
      _form = p?.form ?? _form;
      _route = p?.route ?? _route;
      _drugForm = _drugId == null ? null : p?.form;
      _drugRoute = _drugId == null ? null : p?.route;
      _strengths = {
        for (final q in picked.generic?.products ?? const <DrugProduct>[])
          ?q.strength,
      }.toList();
    });
  }

  /// Another strength is another product: its own name and link, or the
  /// generic when the directory has none.
  void _pickStrength(String s) {
    final generic = _picked?.generic;
    final lang = context.currentLocale?.languageCode ?? 'en';
    setState(() {
      _strength = s;
      if (generic == null) return;
      final current = generic.products
          .where((p) => p.id == _drugId)
          .firstOrNull;
      if (current?.strength == s) return;
      // The generic alone was picked: no product to correct.
      if (_drugId == null && _name == generic.nameFor(lang)) return;
      final same = generic.products
          .where((p) => p.strength == s && p.nameFor(lang) == _name)
          .firstOrNull;
      _drugId = same?.id;
      if (same == null) _name = generic.nameFor(lang);
      _form = same?.form ?? _form;
      _route = same?.route ?? _route;
      _drugForm = same?.form;
      _drugRoute = same?.route;
    });
  }

  Future<void> _pickDate({required bool start}) async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: (start ? _start : _end) ?? now,
      firstDate: DateTime(now.year - 30),
      lastDate: DateTime(now.year + 2),
    );
    if (d == null || !mounted) return;
    setState(() => start ? _start = d : _end = d);
  }

  Future<void> _save() async {
    final name = _name;
    if (name == null || name.isEmpty) return;
    setState(() {
      _saving = true;
      _error = null;
      _fieldErrors = const {};
    });
    final o = widget.options;
    final initial = widget.initial;
    try {
      await widget.save(
        MedicationDraft(
          setting: _setting,
          name: name,
          drugId: _drugId,
          genericId: _genericId,
          strength: _strength,
          form: MedicationOptions.allowed(
            o.forms,
            _form,
            stored: initial?.form,
            own: _drugForm,
          ),
          route: MedicationOptions.allowed(
            o.routes,
            _route,
            stored: initial?.route,
            own: _drugRoute,
          ),
          dose: _dose.trim().isEmpty ? null : _dose.trim(),
          doseUnit: _doseUnit,
          frequency: _frequency,
          startDate: _start,
          endDate: _ongoing ? null : _end,
          ongoing: _ongoing,
          indicationText: _indication.trim().isEmpty
              ? null
              : _indication.trim(),
          indicationCode: _indicationCode,
          adherence: _adherence,
          episodeId: initial?.episodeId,
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _fieldErrors = {
          if (e is PatientApiException)
            for (final key in const ['form', 'route'])
              key: ?e.errors[key]?.firstOrNull,
        };
        _error = e is PatientApiException && e.message != null
            ? e.message
            : centersErrorText(context, e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    final o = widget.options;
    final dates = context.nlDates();

    Widget title(String t, {bool required = false}) => Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 6),
      child: NLFieldLabel(
        t,
        required: required,
        style: type.small.copyWith(color: c.muted),
      ),
    );

    Widget options(
      String key,
      List<MedicationOption> list,
      String? value,
      ValueChanged<String?> onChanged, {
      String? freeLabel,
      String? stored,
      String? own,
    }) {
      if (list.isEmpty) {
        return NLTextField(
          key: ValueKey('med-$key'),
          label: freeLabel ?? '',
          initialValue: value,
          onChanged: (v) => onChanged(v.trim().isEmpty ? null : v.trim()),
        );
      }
      final match = MedicationOptions.find(list, value);
      // Known from the drug or an old row, but not one of the options.
      Widget withOther(Widget child) => value == null || match != null
          ? child
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  key: ValueKey('med-$key-other'),
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    MedicationOptions.allowed(
                              list,
                              value,
                              stored: stored,
                              own: own,
                            ) ==
                            null
                        ? context
                              .tr(
                                '“{value}” is not in the list and will not be saved. Choose the closest one.',
                              )
                              .replaceAll('{value}', value)
                        : value,
                    style: type.small.copyWith(color: c.text),
                  ),
                ),
                child,
              ],
            );
      if (list.length > LongOptionPicker.threshold) {
        final labels = [for (final opt in list) opt.labelFor(lang)];
        final current = match?.labelFor(lang);
        return withOther(
          LongOptionPicker(
            key: ValueKey('med-$key-picker'),
            pickerId: 'med-$key',
            labels: labels,
            selected: {?current},
            onPick: (label) {
              for (final opt in list) {
                if (opt.labelFor(lang) == label) onChanged(opt.value);
              }
            },
          ),
        );
      }
      return withOther(
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final opt in list)
              OptionPill(
                key: ValueKey('med-$key-${opt.value}'),
                label: opt.labelFor(lang),
                selected: match == opt,
                onTap: () => onChanged(match == opt ? null : opt.value),
              ),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      key: const ValueKey('medicine-editor'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.initial == null
                ? context.tr('Add medicine')
                : context.tr('Edit medicine'),
            style: type.label.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          title(context.tr('Setting')),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in MedicationSetting.values)
                OptionPill(
                  key: ValueKey('med-setting-${s.value}'),
                  label: settingLabel(context, s),
                  selected: _setting == s,
                  onTap: () => setState(() => _setting = s),
                ),
            ],
          ),
          title(context.tr('Drug'), required: true),
          InkWell(
            key: const ValueKey('med-drug'),
            onTap: _pickDrug,
            borderRadius: BorderRadius.circular(NewLookMetrics.radius),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                border: Border.all(color: c.border),
                borderRadius: BorderRadius.circular(NewLookMetrics.radius),
              ),
              child: Row(
                children: [
                  Icon(Icons.medication_outlined, color: c.accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _name ?? context.tr('Search a drug'),
                      style: type.label.copyWith(
                        color: _name == null ? c.muted : c.text,
                      ),
                    ),
                  ),
                  Icon(Icons.search_rounded, color: c.muted),
                ],
              ),
            ),
          ),
          if (_genericId != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  if (widget.egfr != null)
                    Expanded(
                      child: Text(
                        context
                            .tr('eGFR {value}')
                            .replaceAll('{value}', '${widget.egfr}'),
                        style: type.small.copyWith(color: c.muted),
                      ),
                    )
                  else
                    const Spacer(),
                  NLLink(
                    key: const ValueKey('med-drug-card'),
                    icon: Icons.medication_outlined,
                    label: context.tr('Drug card'),
                    onTap: () => showDrugCard(
                      context,
                      api: widget.api,
                      genericId: _genericId!,
                      patientId: widget.patientId,
                    ),
                  ),
                ],
              ),
            ),
          title(context.tr('Strength')),
          if (_strengths.length > LongOptionPicker.threshold)
            LongOptionPicker(
              key: const ValueKey('med-strength-picker'),
              pickerId: 'med-strength',
              labels: _strengths,
              selected: {?_strength},
              onPick: _pickStrength,
            )
          else if (_strengths.length > 1)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in _strengths)
                  OptionPill(
                    key: ValueKey('med-strength-$s'),
                    label: s,
                    selected: _strength == s,
                    onTap: () => _pickStrength(s),
                  ),
              ],
            )
          else
            NLTextField(
              key: ValueKey('med-strength-${_name ?? ''}'),
              label: '',
              initialValue: _strength,
              ltr: true,
              onChanged: (v) => _strength = v.trim().isEmpty ? null : v.trim(),
            ),
          title(context.tr('Dose')),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 110,
                child: NLTextField(
                  key: const ValueKey('med-dose'),
                  label: '',
                  initialValue: _dose,
                  ltr: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (v) => _dose = v,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: options(
                  'unit',
                  o.doseUnits,
                  _doseUnit,
                  (v) => setState(() => _doseUnit = v),
                  freeLabel: context.tr('Unit'),
                  stored: widget.initial?.doseUnit,
                ),
              ),
            ],
          ),
          title(context.tr('Form')),
          options(
            'form',
            o.forms,
            _form,
            (v) => setState(() => _form = v),
            stored: widget.initial?.form,
            own: _drugForm,
          ),
          if (_fieldErrors['form'] case final text?)
            NLFieldMessage(key: const ValueKey('med-form-error'), text: text),
          title(context.tr('Route')),
          options(
            'route',
            o.routes,
            _route,
            (v) => setState(() => _route = v),
            stored: widget.initial?.route,
            own: _drugRoute,
          ),
          if (_fieldErrors['route'] case final text?)
            NLFieldMessage(key: const ValueKey('med-route-error'), text: text),
          title(context.tr('Frequency')),
          options(
            'frequency',
            o.frequencies,
            _frequency,
            (v) => setState(() => _frequency = v),
            stored: widget.initial?.frequency,
          ),
          title(context.tr('Dates')),
          Row(
            children: [
              Expanded(
                child: NLSecondaryButton(
                  key: const ValueKey('med-start'),
                  icon: Icons.event_rounded,
                  label: _start == null
                      ? context.tr('Start date')
                      : dates.format(_start!),
                  height: NewLookMetrics.denseButtonHeight,
                  fontSize: 14,
                  onPressed: () => _pickDate(start: true),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _ongoing
                    ? OptionPill(
                        key: const ValueKey('med-ongoing'),
                        label: context.tr('Ongoing'),
                        selected: true,
                        onTap: () => setState(() => _ongoing = false),
                      )
                    : NLSecondaryButton(
                        key: const ValueKey('med-end'),
                        icon: Icons.event_rounded,
                        label: _end == null
                            ? context.tr('End date')
                            : dates.format(_end!),
                        height: NewLookMetrics.denseButtonHeight,
                        fontSize: 14,
                        onPressed: () => _pickDate(start: false),
                      ),
              ),
            ],
          ),
          if (!_ongoing)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const ValueKey('med-make-ongoing'),
                onPressed: () => setState(() => _ongoing = true),
                icon: const Icon(Icons.all_inclusive_rounded, size: 18),
                label: Text(context.tr('Ongoing')),
              ),
            ),
          title(context.tr('Indication')),
          DictionaryLookupField(
            key: const ValueKey('med-indication-icd10'),
            dictionaryKey: 'icd10',
            label: '',
            values: [
              if (_indicationCode != null) dictionaryItemFor(_indicationCode!),
            ],
            onChanged: (items) =>
                setState(() => _indicationCode = items.firstOrNull?.code),
          ),
          const SizedBox(height: 8),
          NLTextField(
            key: const ValueKey('med-indication'),
            label: '',
            hint: context.tr('e.g. Hypertension'),
            initialValue: _indication,
            onChanged: (v) => _indication = v,
          ),
          title(context.tr('Adherence')),
          options(
            'adherence',
            o.adherence,
            _adherence,
            (v) => setState(() => _adherence = v),
            stored: widget.initial?.adherence,
            freeLabel: '',
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            NLNotice(
              text: _error!,
              kind: NLNoticeKind.danger,
              icon: Icons.error_outline_rounded,
            ),
          ],
          const SizedBox(height: 16),
          NLPrimaryButton(
            key: const ValueKey('med-save'),
            icon: Icons.check_rounded,
            label: context.tr('Save'),
            loading: _saving,
            missing: [if ((_name ?? '').isEmpty) context.tr('Drug')],
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}

/// A small selectable pill.
class OptionPill extends StatelessWidget {
  const OptionPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(99),
        child: Container(
          constraints: const BoxConstraints(minHeight: 36),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? context.nlSelected.fill : c.surface,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: selected ? context.nlSelected.line : c.border),
          ),
          child: Text(
            label,
            style: context.nlType.small.copyWith(
              color: selected ? context.nlSelected.line : c.text,
              fontWeight: selected ? FontWeight.w600 : null,
            ),
          ),
        ),
      ),
    );
  }
}
