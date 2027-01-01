import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../../app/shared/widgets/leave_guard.dart';
import '../../../app/shared/widgets/sheet_scroll_controller.dart';
import '../../v4_completeness/domain/completeness.dart' show ReviewWarning;
import '../../v4_insights/presentation/insights_widgets.dart' show InsightTile;
import '../../v4_labs/presentation/day_readings_look.dart'
    show DayEpisodeChoice;
import '../../v4_lookup/dictionary_lookup.dart';
import '../../v4_form/presentation/widgets/section_form_look.dart'
    show SectionFormLook;
import '../../v4_form/presentation/widgets/v4_question_field.dart'
    show LongOptionPicker;
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../../v4_patient_api/patient_api_models.dart' show DictionaryItem;
import '../data/medications_api.dart';
import '../domain/medication_models.dart';
import 'drug_card_sheet.dart';
import 'drug_picker_sheet.dart';
import 'medications_labels.dart';
import 'medicine_editor_look.dart';

/// Opens the medicine editor (spec 4.6). [save] sends the draft and
/// throws on failure (the sheet shows the error and stays open). [remove]
/// asks, then takes off a medicine added by mistake; null hides its button.
/// [forTemplate] leaves out what a template does not keep: setting and dates.
/// [episodes] are the open ones: a new medicine that is not taken at home
/// belongs to one of them.
Future<bool?> showMedicineEditor(
  BuildContext context, {
  required MedicationsApi api,
  required MedicationOptions options,
  required MedicationSetting setting,
  required Future<void> Function(MedicationDraft draft) save,
  Medication? initial,
  String? patientId,
  num? egfr,
  Set<String> registries = const {},
  List<({String id, String name})> episodes = const [],
  Future<bool> Function()? remove,
  bool dischargeClosed = false,
  bool forTemplate = false,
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
    registries: registries,
    episodes: episodes,
    remove: remove,
    dischargeClosed: dischargeClosed,
    forTemplate: forTemplate,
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
    this.registries = const {},
    this.episodes = const [],
    this.remove,
    this.dischargeClosed = false,
    this.forTemplate = false,
  });

  final MedicationsApi api;
  final MedicationOptions options;
  final MedicationSetting setting;
  final Future<void> Function(MedicationDraft draft) save;
  final Medication? initial;
  final String? patientId;

  /// The patient's latest eGFR, shown with the drug card link.
  final num? egfr;

  /// The keys of the open registries: some choices belong to one of them.
  final Set<String> registries;

  /// The open episodes, by id and name.
  final List<({String id, String name})> episodes;

  /// True once it is taken off.
  final Future<bool> Function()? remove;

  /// The discharge list of a submitted case takes nothing new.
  final bool dischargeClosed;
  final bool forTemplate;

  @override
  State<MedicineEditor> createState() => _MedicineEditorState();
}

/// What the editor asks before it saves.
enum _Ask { noDose, warned, alreadyListed }

class _MedicineEditorState extends State<MedicineEditor> {
  final _scroll = SheetScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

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
      (widget.initial == null ? _usualStart(_setting) : null);
  late DateTime? _end = widget.initial?.endDate;
  late bool _ongoing =
      widget.initial?.ongoing ?? widget.initial?.endDate == null;
  late String _indication = widget.initial?.indicationText ?? '';
  late String? _indicationCode = widget.initial?.indicationCode;
  late String? _adherence = widget.initial?.adherence;
  List<String> _strengths = const [];

  /// The episode chosen for a new medicine, when several are open.
  String? _episodeId;

  /// A home medicine belongs to the patient, and an edit leaves the episode
  /// as it is.
  bool get _hasEpisode =>
      widget.initial == null &&
      !widget.forTemplate &&
      _setting != MedicationSetting.current;

  bool get _asksEpisode => _hasEpisode && widget.episodes.length > 1;

  String? get _targetEpisode => !_hasEpisode
      ? null
      : _asksEpisode
      ? _episodeId
      : widget.episodes.firstOrNull?.id;

  /// The picked drug, to follow a change of strength.
  PickedDrug? _picked;

  /// The chosen directory drug's own form and route: accepted as they are.
  String? _drugForm;
  String? _drugRoute;
  bool _saving = false;
  String? _error;
  _Ask? _ask;
  late bool _endUnknown = widget.initial?.stoppedUndated ?? false;

  /// What the rules say about this medicine for this patient. Asked again when
  /// what they read changes; [_checking] is the latest question.
  List<ReviewWarning> _alerts = const [];
  Future<void>? _checking;
  int _checks = 0;

  /// Everything a doctor can set here, to see whether there is something to
  /// lose. The start date is ours until one is picked.
  Object get _choices => (
    _setting,
    _name,
    _drugId,
    _strength,
    _form,
    _route,
    _dose.trim(),
    _doseUnit,
    _frequency,
    _startPicked ? _start : null,
    _ongoing ? null : _end,
    _ongoing,
    _indication.trim(),
    _adherence,
    _endUnknown,
    _episodeId,
  );
  late final Object _opened;

  @override
  void initState() {
    super.initState();
    _opened = _choices;
    if (widget.initial != null) _check();
  }

  /// Not for a medicine that is over, nor in a template.
  void _check() {
    final patientId = widget.patientId;
    final name = _name;
    if (patientId == null || name == null || name.isEmpty) return;
    final asked = ++_checks;
    _checking = widget.api
        .check(
          patientId,
          MedicationDraft(
            setting: _setting,
            name: name,
            drugId: _drugId,
            genericId: _genericId,
            form: _form,
            route: _route,
            startDate: _start,
          ),
          medicationId: widget.initial?.id,
        )
        .timeout(const Duration(seconds: 6))
        .then((alerts) {
          if (mounted && asked == _checks) setState(() => _alerts = alerts);
        })
        // The check is a help: without it the medicine saves as before.
        .catchError((Object _) {
          if (mounted && asked == _checks) setState(() => _alerts = const []);
        });
  }

  /// The end is behind us (a single dose ends today, and is given today).
  bool get _isOver {
    if (_ongoing || _frequency == MedicationOptions.singleDose) return false;
    if (_endUnknown) return true;
    final end = _end;
    return end != null && end.isBefore(DateTime.now());
  }

  List<ReviewWarning> get _shownAlerts => _isOver ? const [] : _alerts;

  /// Asked before a new medicine, or another one in place of it, is saved:
  /// not each time the dose of a listed one changes.
  List<ReviewWarning> get _askedAlerts {
    final initial = widget.initial;
    final same =
        initial != null &&
        initial.isActive &&
        initial.name == _name &&
        initial.genericId == _genericId &&
        initial.route == _route;
    return [
      if (!same)
        for (final a in _shownAlerts)
          if (a.isCritical || a.severity == 'warning') a,
    ];
  }

  void _pickFrequency(String? value) => setState(() {
    _frequency = value;
    if (value != MedicationOptions.singleDose) return;
    // Given once: it ends on the day it starts.
    _ongoing = false;
    _endUnknown = false;
    _end = _start ??= DateTime.now();
  });

  final _askKey = GlobalKey();

  /// Asks in place of Save. The question is taller than the button, so its
  /// answers are scrolled into view.
  void _askFor(_Ask ask) {
    setState(() {
      _saving = false;
      _ask = ask;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final question = _askKey.currentContext;
      if (question == null || !question.mounted) return;
      Scrollable.ensureVisible(
        question,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: const Duration(milliseconds: 200),
      );
    });
  }

  /// The server's words of [_Ask.alreadyListed].
  String? _askText;

  /// A home medicine was started before today, on a day nobody may know.
  static DateTime? _usualStart(MedicationSetting setting) =>
      setting == MedicationSetting.current ? null : DateTime.now();

  void _pickSetting(MedicationSetting setting) => setState(() {
    // The date is ours until the doctor picks one.
    final ours = widget.initial == null && !_startPicked;
    _setting = setting;
    if (ours) _start = _usualStart(setting);
  });

  bool _startPicked = false;

  bool get _incomplete => _dose.trim().isEmpty || _frequency == null;

  /// Left out now, not on the row that was opened.
  bool get _asksForDose {
    final initial = widget.initial;
    return _incomplete &&
        (initial == null ||
            (initial.dose != null && initial.frequency != null));
  }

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
      _alerts = const [];
      if (_ask == _Ask.warned) _ask = null;
    });
    _check();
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
    _check();
  }

  Future<void> _pickDate({required bool start}) async {
    final now = DateTime.now();
    final d = await showMedicineDatePicker(
      context,
      initial: (start ? _start : _end) ?? now,
      // It can't end before it starts.
      from: start ? null : _start,
    );
    if (d == null || !mounted) return;
    setState(() {
      if (start) {
        _start = d;
        _startPicked = true;
        if (_frequency == MedicationOptions.singleDose) {
          _end = d;
        } else if (_end?.isBefore(d) ?? false) {
          _end = null;
        }
      } else {
        _end = d;
        _endUnknown = false;
      }
    });
    if (start) _check();
  }

  Future<void> _remove() async {
    final removed = await widget.remove!();
    if (removed && mounted) Navigator.of(context).pop(true);
  }

  Future<void> _save({
    bool noDose = false,
    bool warned = false,
    bool addAnyway = false,
  }) async {
    final name = _name;
    if (_saving || name == null || name.isEmpty) return;
    if (_asksEpisode && _episodeId == null) return;
    final dose = _dose.trim();
    // An old text on the row stays; the server keeps it too.
    if (dose.isNotEmpty && dose != widget.initial?.dose && !isDoseText(dose)) {
      setState(() {
        _ask = null;
        _error = null;
        _fieldErrors = {
          'dose': context.tr(
            'Write the dose as a number, such as 5, 1/2 or 5-10.',
          ),
        };
      });
      return;
    }
    if (_asksForDose && !noDose) {
      _askFor(_Ask.noDose);
      return;
    }
    setState(() {
      _saving = true;
      _ask = null;
      _error = null;
      _fieldErrors = const {};
    });
    if (!warned) {
      await _checking;
      if (!mounted) return;
      if (_askedAlerts.isNotEmpty) {
        _askFor(_Ask.warned);
        return;
      }
    }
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
          dose: dose.isEmpty ? null : dose,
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
          episodeId: initial == null ? _targetEpisode : initial.episodeId,
          addAnyway: addAnyway,
          stoppedUndated: _endUnknown,
        ),
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      if (e is PatientApiException && e.code == medicineAlreadyListed) {
        _askText = e.message;
        _askFor(_Ask.alreadyListed);
        return;
      }
      setState(() {
        _saving = false;
        _fieldErrors = {
          if (e is PatientApiException)
            for (final key in const [
              'dose',
              'form',
              'route',
              'start_date',
              'end_date',
            ])
              key: ?e.errors[key]?.firstOrNull,
        };
        _error = e is PatientApiException && e.message != null
            ? e.message
            : centersErrorText(context, e);
      });
    }
  }

  @override
  Widget build(BuildContext context) => LeaveGuard(
    unsaved: !_saving && _choices != _opened,
    message: context.tr('This medicine is not saved yet.'),
    child: SectionFormLook(child: NLSoftFields(child: _editor(context))),
  );

  Widget _editor(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    final o = widget.options;
    final dates = context.nlDates();

    Widget title(String t, {bool required = false}) => Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 6),
      child: NLFieldLabel(
        t,
        required: required,
        style: type.small.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: c.text.withValues(alpha: .75),
        ),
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
                soft: true,
                label: opt.labelFor(lang),
                selected: match == opt,
                onTap: () => onChanged(match == opt ? null : opt.value),
              ),
          ],
        ),
      );
    }

    Widget toggle({
      required String key,
      required IconData icon,
      required String label,
      required bool value,
      required ValueChanged<bool> onChanged,
    }) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Material(
        color: SectionFormLook.inset(c),
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: SwitchListTile.adaptive(
          key: ValueKey(key),
          contentPadding: const EdgeInsetsDirectional.only(start: 12, end: 8),
          dense: true,
          activeTrackColor: c.primary,
          activeThumbColor: c.onPrimary,
          secondary: Icon(icon, size: 20, color: value ? c.accent : c.muted),
          value: value,
          onChanged: onChanged,
          title: Text(
            label,
            style: type.small.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: c.text,
            ),
          ),
        ),
      ),
    );

    final settings = [
      for (final s in MedicationSetting.values)
        if (s != MedicationSetting.discharge ||
            !widget.dischargeClosed ||
            _setting == s)
          s,
    ];
    Widget settingTile(MedicationSetting s) => Expanded(
      child: MedicineSettingTile(
        key: ValueKey('med-setting-${s.value}'),
        icon: medicineSettingIcon(s),
        label: settingLabel(context, s),
        selected: _setting == s,
        onTap: () => _pickSetting(s),
      ),
    );
    final showsEnd = !_ongoing && !_endUnknown;

    return SingleChildScrollView(
      key: const ValueKey('medicine-editor'),
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MedicineEditorHead(
            title: widget.initial == null
                ? context.tr('Add medicine')
                : context.tr('Edit medicine'),
          ),
          if (!widget.forTemplate)
            MedicineGroup(
              icon: Icons.place_outlined,
              title: context.tr('Setting'),
              children: [
                for (var i = 0; i < settings.length; i += 2) ...[
                  SizedBox(height: i == 0 ? 12 : 8),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        settingTile(settings[i]),
                        const SizedBox(width: 8),
                        if (i + 1 < settings.length)
                          settingTile(settings[i + 1])
                        else
                          const Spacer(),
                      ],
                    ),
                  ),
                ],
                if (_asksEpisode) ...[
                  title(
                    context.tr('Which admission is this medicine for?'),
                    required: true,
                  ),
                  for (final e in widget.episodes)
                    DayEpisodeChoice(
                      key: ValueKey('med-episode-${e.id}'),
                      title: e.name,
                      selected: _episodeId == e.id,
                      onTap: () => setState(() => _episodeId = e.id),
                    ),
                ],
              ],
            ),
          MedicineGroup(
            icon: Icons.medical_services_outlined,
            title: context.tr('Medicine'),
            children: [
              title(context.tr('Drug'), required: true),
              InkWell(
                key: const ValueKey('med-drug'),
                onTap: _pickDrug,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: c.accent.withValues(alpha: c.isDark ? .1 : .04),
                    border: Border.all(
                      color: c.accent.withValues(
                        alpha: _name == null ? .25 : .45,
                      ),
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          Icons.medication_outlined,
                          size: 20,
                          color: c.accent,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _name ?? context.tr('Search a drug'),
                          style: type.label.copyWith(
                            fontWeight: _name == null
                                ? FontWeight.w500
                                : FontWeight.w700,
                            color: _name == null ? c.muted : c.text,
                          ),
                        ),
                      ),
                      Icon(
                        _name == null
                            ? Icons.search_rounded
                            : Icons.swap_horiz_rounded,
                        size: 21,
                        color: c.accent,
                      ),
                      const SizedBox(width: 4),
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
                        fontSize: 13.5,
                        weight: FontWeight.w600,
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
              for (final alert in _shownAlerts) ...[
                const SizedBox(height: 8),
                InsightTile(
                  key: ValueKey('med-alert-${alert.rule}'),
                  insight: alert,
                  open: !alert.isInfo,
                ),
              ],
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
                        soft: true,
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
                  onChanged: (v) => setState(
                    () => _strength = v.trim().isEmpty ? null : v.trim(),
                  ),
                ),
            ],
          ),
          MedicineGroup(
            icon: Icons.vaccines_outlined,
            title: context.tr('Dosage'),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 110,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        title(context.tr('Dose')),
                        NLTextField(
                          key: const ValueKey('med-dose'),
                          label: '',
                          hint: '1/2',
                          initialValue: _dose,
                          ltr: true,
                          // A part or a range needs "/" and "-".
                          keyboardType: TextInputType.datetime,
                          onChanged: (v) => setState(() => _dose = v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        title(context.tr('Unit')),
                        options(
                          'unit',
                          o.doseUnits,
                          _doseUnit,
                          (v) => setState(() => _doseUnit = v),
                          freeLabel: '',
                          stored: widget.initial?.doseUnit,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_fieldErrors['dose'] case final text?)
                NLFieldMessage(key: const ValueKey('med-dose-error'), text: text),
              title(context.tr('Form')),
              options(
                'form',
                o.forms,
                _form,
                (v) {
                  setState(() => _form = v);
                  _check();
                },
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
                (v) {
                  setState(() => _route = v);
                  _check();
                },
                stored: widget.initial?.route,
                own: _drugRoute,
              ),
              if (_fieldErrors['route'] case final text?)
                NLFieldMessage(key: const ValueKey('med-route-error'), text: text),
              title(context.tr('Frequency')),
              options(
                'frequency',
                o.frequenciesFor(widget.registries, chosen: _frequency),
                _frequency,
                _pickFrequency,
                stored: widget.initial?.frequency,
              ),
            ],
          ),
          MedicineGroup(
            icon: Icons.date_range_outlined,
            title: context.tr('Treatment period'),
            children: [
              if (!widget.forTemplate) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: MedicineDateBox(
                        key: const ValueKey('med-start'),
                        label: context.tr('Start date'),
                        value: _start == null ? null : dates.format(_start!),
                        onTap: () => _pickDate(start: true),
                      ),
                    ),
                    if (_start != null)
                      IconButton(
                        key: const ValueKey('med-start-clear'),
                        tooltip: context.tr('Clear the start date'),
                        onPressed: () => setState(() {
                          _start = null;
                          _startPicked = true;
                        }),
                        icon: Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: c.muted,
                        ),
                      )
                    else if (showsEnd)
                      const SizedBox(width: 8),
                    if (showsEnd)
                      Expanded(
                        child: MedicineDateBox(
                          key: const ValueKey('med-end'),
                          label: context.tr('End date'),
                          value: _end == null ? null : dates.format(_end!),
                          onTap: () => _pickDate(start: false),
                        ),
                      ),
                  ],
                ),
                for (final key in const ['start_date', 'end_date'])
                  if (_fieldErrors[key] case final text?)
                    NLFieldMessage(key: ValueKey('med-$key-error'), text: text),
              ],
              toggle(
                key: 'med-ongoing',
                icon: Icons.all_inclusive_rounded,
                label: context.tr('Ongoing'),
                value: _ongoing,
                onChanged: (v) => setState(() {
                  _ongoing = v;
                  if (v) _endUnknown = false;
                }),
              ),
              if (!_ongoing && !widget.forTemplate)
                toggle(
                  key: 'med-end-unknown',
                  icon: Icons.event_busy_outlined,
                  label: context.tr('Stopped, date unknown'),
                  value: _endUnknown,
                  onChanged: (v) => setState(() {
                    _endUnknown = v;
                    if (v) _end = null;
                  }),
                ),
            ],
          ),
          MedicineGroup(
            icon: Icons.assignment_outlined,
            title: context.tr('Clinical details'),
            children: [
              title(context.tr('Indication')),
              DictionaryLookupField(
                key: const ValueKey('med-indication-icd10'),
                dictionaryKey: 'icd10',
                label: '',
                hint: context.tr('Search, or write it in your words'),
                freeText: true,
                values: [
                  if (_indicationCode case final code?)
                    DictionaryItem(
                      code: code,
                      label: code == widget.initial?.indicationCode
                          ? widget.initial?.indicationLabel ?? code
                          : code,
                    )
                  else if (_indication.isNotEmpty)
                    DictionaryItem(code: '', label: _indication),
                ],
                onChanged: (items) => setState(() {
                  final item = items.firstOrNull;
                  final coded = item != null && item.code.isNotEmpty;
                  _indicationCode = coded ? item.code : null;
                  _indication = item == null || coded ? '' : item.label;
                }),
              ),
              // An old row may hold a code and the doctor's own words.
              if (_indicationCode != null && _indication.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: NLOwnText(
                    _indication,
                    key: const ValueKey('med-indication-words'),
                    style: type.small.copyWith(color: c.muted),
                  ),
                ),
              // Whether they take it at home; staff give it anywhere else.
              if (_setting == MedicationSetting.current || _adherence != null) ...[
                title(context.tr('Adherence')),
                options(
                  'adherence',
                  o.adherence,
                  _adherence,
                  (v) => setState(() => _adherence = v),
                  stored: widget.initial?.adherence,
                  freeLabel: '',
                ),
              ],
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 4),
            NLNotice(
              text: _error!,
              kind: NLNoticeKind.danger,
              icon: Icons.error_outline_rounded,
            ),
          ],
          const SizedBox(height: 8),
          KeyedSubtree(key: _askKey, child: switch (_ask) {
            _Ask.noDose => MedicineQuestion(
              key: const ValueKey('med-ask-dose'),
              text: context.tr(
                'The dose or how often it is taken is empty. Save without it?',
              ),
              confirmLabel: context.tr('Save anyway'),
              cancelLabel: context.tr('Go back'),
              confirmIcon: Icons.check_rounded,
              onConfirm: () => _save(noDose: true),
              onCancel: () => setState(() => _ask = null),
            ),
            _Ask.warned => MedicineQuestion(
              key: const ValueKey('med-ask-warned'),
              text: [
                for (final a in _askedAlerts)
                  a.title == null || a.title == a.message
                      ? a.message
                      : '${a.title}\n${a.message}',
              ].join('\n\n'),
              confirmLabel: context.tr('Save anyway'),
              cancelLabel: context.tr('Go back'),
              confirmIcon: Icons.check_rounded,
              onConfirm: () => _save(noDose: true, warned: true),
              onCancel: () => setState(() => _ask = null),
            ),
            _Ask.alreadyListed => MedicineQuestion(
              key: const ValueKey('med-ask-listed'),
              text: _askText ?? context.tr('Already in the list'),
              confirmLabel: context.tr('Add anyway'),
              cancelLabel: context.tr('Go back'),
              confirmIcon: Icons.add_rounded,
              onConfirm: () =>
                  _save(noDose: true, warned: true, addAnyway: true),
              onCancel: () => setState(() => _ask = null),
            ),
            null => NLPrimaryButton(
              key: const ValueKey('med-save'),
              icon: Icons.check_rounded,
              label: context.tr('Save'),
              loading: _saving,
              missing: [
                if (_asksEpisode && _episodeId == null) context.tr('Episode'),
                if ((_name ?? '').isEmpty) context.tr('Drug'),
              ],
              onPressed: _save,
            ),
          }),
          if (widget.remove != null) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              key: const ValueKey('med-remove'),
              onPressed: _saving ? null : _remove,
              style: TextButton.styleFrom(
                foregroundColor: c.danger,
                minimumSize: const Size(44, 44),
              ),
              icon: const Icon(Icons.delete_outline_rounded, size: 20),
              label: Text(context.tr('Added by mistake? Remove it')),
            ),
          ],
        ],
      ),
    );
  }
}

/// A question in place of the button that asked it.
class MedicineQuestion extends StatelessWidget {
  const MedicineQuestion({
    super.key,
    required this.text,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.confirmIcon,
    required this.onConfirm,
    required this.onCancel,
    this.cancelIcon = Icons.arrow_back_rounded,
    this.busy = false,
  });

  final String text;
  final String confirmLabel;
  final String cancelLabel;
  final IconData confirmIcon;
  final IconData cancelIcon;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  final bool busy;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      NLNotice(
        text: text,
        kind: NLNoticeKind.warning,
        icon: Icons.help_outline_rounded,
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            flex: 4,
            child: NLSecondaryButton(
              key: const ValueKey('med-ask-cancel'),
              icon: cancelIcon,
              label: cancelLabel,
              onPressed: busy ? null : onCancel,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            // "Save anyway" is long in Arabic, and was cut on a phone.
            flex: 5,
            child: NLPrimaryButton(
              key: const ValueKey('med-ask-confirm'),
              icon: confirmIcon,
              label: confirmLabel,
              arrow: false,
              loading: busy,
              onPressed: busy ? null : onConfirm,
            ),
          ),
        ],
      ),
    ],
  );
}

/// A small selectable pill.
class OptionPill extends StatelessWidget {
  const OptionPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.soft = false,
  });

  /// A rounded box filled in wine when chosen, as in the medicine editor.
  final bool soft;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    if (soft) {
      final radius = BorderRadius.circular(12);
      return Semantics(
        button: true,
        selected: selected,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: AnimatedContainer(
            duration: NewLookMetrics.reduceMotion(context)
                ? Duration.zero
                : NewLookMetrics.tap,
            constraints: const BoxConstraints(minHeight: 38),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? c.primary : SectionFormLook.inset(c),
              borderRadius: radius,
              border: Border.all(color: selected ? c.primary : c.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected) ...[
                  Icon(Icons.check_rounded, size: 15, color: c.onPrimary),
                  const SizedBox(width: 5),
                ],
                Flexible(
                  child: NLOwnText(
                    label,
                    style: context.nlType.small.copyWith(
                      fontSize: 13.5,
                      color: selected ? c.onPrimary : c.text,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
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
            border: Border.all(
              color: selected ? context.nlSelected.line : c.border,
            ),
          ),
          child: NLOwnText(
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
