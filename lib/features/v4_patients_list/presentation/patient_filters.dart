import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart' hide Center;
import '../../all_doctors_patients/domain/patient_filter_text.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_form/presentation/widgets/latin_digits_formatter.dart';
import '../../v4_form/presentation/widgets/v4_question_field.dart'
    show LongOptionPicker;
import '../../v4_lookup/dictionary_lookup.dart';
import '../../v4_lookup/lookup_cubit.dart';
import '../../v4_medications/presentation/medicine_editor_sheet.dart'
    show OptionPill;
import '../../v4_patient_api/patient_api_models.dart';
import '../../v4_patient_api/patient_api_v4.dart';
import '../../v4_research/data/research_api.dart';
import '../../v4_research/presentation/saved_filters.dart';
import 'patients_list_cubit.dart';

/// The filters of the v4 patients list (spec 2.14). Query names are the
/// planned P2-L11 ones: classification, stage (comma list of recorded
/// stages, `none` for a file with no stage), icd10 (comma list),
/// center_id, study_id, sheet (sex, age and last eGFR, by the ids of the
/// Patients page's filters), minimum_complete=0, follow_up_due=1; country and
/// nationality are comma lists of two-letter codes, region of [regions].
class PatientFilters {
  const PatientFilters({
    this.registry,
    this.stages = const [],
    this.sex,
    this.age = const FilterRange(),
    this.egfr = const FilterRange(),
    this.icd10 = const [],
    this.center,
    this.study,
    this.belowMinimum = false,
    this.followUpDue = false,
    this.countries = const [],
    this.nationalities = const [],
    this.regions = const [],
  });

  /// The patient's Country and Nationality (`countries` dictionary).
  final List<DictionaryItem> countries;
  final List<DictionaryItem> nationalities;

  /// Keys of [regionNames]: where the patient's Country is.
  final List<String> regions;

  static const regionNames = {
    'arab': 'Arab countries',
    'africa': 'Africa',
    'asia': 'Asia',
    'europe': 'Europe',
    'north_america': 'North America',
    'south_america': 'South America',
    'oceania': 'Oceania',
  };

  final ClassificationNode? registry;

  /// Recorded stages, any of them; [noStage] stands for a file with none.
  final List<ClassificationNode> stages;

  /// `Male` / `Female`, as the server keeps it.
  final String? sex;
  final FilterRange age;
  final FilterRange egfr;

  static const noStage = ClassificationNode(
    id: 'none',
    key: 'none',
    name: 'No stage',
  );

  /// Filter ids of the server's sheet.
  static const _ageId = '7';
  static const _sexId = '8';
  static const _egfrId = '9906';
  final List<DictionaryItem> icd10;
  final Center? center;
  final Study? study;
  final bool belowMinimum;
  final bool followUpDue;

  static const none = PatientFilters();

  bool get isEmpty =>
      registry == null &&
      stages.isEmpty &&
      sex == null &&
      age.isEmpty &&
      egfr.isEmpty &&
      icd10.isEmpty &&
      center == null &&
      study == null &&
      !belowMinimum &&
      !followUpDue &&
      countries.isEmpty &&
      nationalities.isEmpty &&
      regions.isEmpty;

  static Map<String, Object?> _ends(FilterRange range) => {
        'from': ?range.from,
        'to': ?range.to,
      };

  Map<String, Object?> get _sheet => {
        _ageId: ?(age.isEmpty ? null : _ends(age)),
        _sexId: ?sex,
        _egfrId: ?(egfr.isEmpty ? null : _ends(egfr)),
      };

  Map<String, Object?> toQuery() => {
        if (registry != null) 'classification': registry!.key,
        if (stages.isNotEmpty) 'stage': stages.map((s) => s.key).join(','),
        if (_sheet.isNotEmpty) 'sheet': _sheet,
        if (icd10.isNotEmpty) 'icd10': icd10.map((i) => i.code).join(','),
        if (center != null) 'center_id': center!.id,
        if (study != null) 'study_id': study!.id,
        if (belowMinimum) 'minimum_complete': 0,
        if (followUpDue) 'follow_up_due': 1,
        if (countries.isNotEmpty)
          'country': countries.map((i) => i.code).join(','),
        if (nationalities.isNotEmpty)
          'nationality': nationalities.map((i) => i.code).join(','),
        if (regions.isNotEmpty) 'region': regions.join(','),
      };

  /// Names of the groups in use, for `patients_filter_used`.
  List<String> get used => [
        if (registry != null) 'registry',
        if (stages.isNotEmpty) 'stage',
        if (sex != null) 'sex',
        if (!age.isEmpty) 'age',
        if (!egfr.isEmpty) 'egfr',
        if (icd10.isNotEmpty) 'icd10',
        if (center != null) 'center',
        if (study != null) 'study',
        if (belowMinimum) 'below_minimum',
        if (followUpDue) 'follow_up_due',
        if (countries.isNotEmpty) 'country',
        if (nationalities.isNotEmpty) 'nationality',
        if (regions.isNotEmpty) 'region',
      ];

  PatientFilters copyWith({
    ClassificationNode? Function()? registry,
    List<ClassificationNode>? stages,
    String? Function()? sex,
    FilterRange? age,
    FilterRange? egfr,
    List<DictionaryItem>? icd10,
    Center? Function()? center,
    Study? Function()? study,
    bool? belowMinimum,
    bool? followUpDue,
    List<DictionaryItem>? countries,
    List<DictionaryItem>? nationalities,
    List<String>? regions,
  }) =>
      PatientFilters(
        registry: registry == null ? this.registry : registry(),
        stages: stages ?? this.stages,
        sex: sex == null ? this.sex : sex(),
        age: age ?? this.age,
        egfr: egfr ?? this.egfr,
        icd10: icd10 ?? this.icd10,
        center: center == null ? this.center : center(),
        study: study == null ? this.study : study(),
        belowMinimum: belowMinimum ?? this.belowMinimum,
        followUpDue: followUpDue ?? this.followUpDue,
        countries: countries ?? this.countries,
        nationalities: nationalities ?? this.nationalities,
        regions: regions ?? this.regions,
      );
}

/// Where the sheet's choices come from (the API unless a test says).
class PatientFilterSources {
  const PatientFilterSources({
    required this.registries,
    required this.centers,
    required this.studies,
    this.search,
  });

  factory PatientFilterSources.api(PatientApiV4 api) => PatientFilterSources(
        registries: api.classifications,
        centers: () async => (await api.myCenters()).centers,
        studies: api.studies,
        search: (key, text) => api.dictionaryItems(key, search: text),
      );

  final Future<List<ClassificationNode>> Function() registries;
  final Future<List<Center>> Function() centers;
  final Future<List<Study>> Function() studies;
  final DictionarySearch? search;
}

/// Filter button and the active filters as chips, above the list. Keeps
/// the list's own [base] filters (e.g. follow-up due) and adds the chosen
/// ones.
class PatientFiltersBar extends StatefulWidget {
  const PatientFiltersBar({
    super.key,
    this.base = const {},
    this.sources,
    this.hideFollowUpDue = false,
    this.savedFilters,
    this.registry,
    this.initial = PatientFilters.none,
  });

  final Map<String, Object?> base;

  /// The registry this list is of: it can't be changed here, and its stages
  /// are ready to pick.
  final String? registry;

  /// Already on the list when it opens (a stage picked on a registry card).
  final PatientFilters initial;
  final PatientFilterSources? sources;

  /// Saved filters (spec 5.5, `v4/cohorts`); null hides them.
  final ResearchApi? savedFilters;

  /// The list is already "follow-up due".
  final bool hideFollowUpDue;

  @override
  State<PatientFiltersBar> createState() => PatientFiltersBarState();
}

class PatientFiltersBarState extends State<PatientFiltersBar> {
  late PatientFilters _filters = widget.initial;
  final _search = TextEditingController();
  Timer? _searchTimer;
  String _query = '';
  PatientsListSort? _sort;
  List<SavedFilter> _saved = const [];
  SavedFilter? _active;

  @override
  void initState() {
    super.initState();
    widget.savedFilters?.savedFilters().then((v) {
      if (mounted) setState(() => _saved = v);
    }, onError: (Object _) {});
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _search.dispose();
    super.dispose();
  }

  /// The list with the filters, the search and the sort chosen here.
  void _load() => context.read<PatientsListCubit>().setFilters({
        ...widget.base,
        ...(_active?.definition ?? _filters.toQuery()),
        if (_query.isNotEmpty) 'q': _query,
        if (_sort case final sort?) ...{
          'sort': sort.key,
          'direction': sort.direction,
        },
      });

  /// Takes the filters and the search off ("Clear filters").
  void clear() {
    _searchTimer?.cancel();
    _search.clear();
    _query = '';
    apply(PatientFilters.none);
  }

  void _onSearch(String text) {
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 350), () {
      if (!mounted || text.trim() == _query) return;
      _query = text.trim();
      _load();
    });
  }

  void apply(PatientFilters f) {
    setState(() {
      _filters = f;
      _active = null;
    });
    _load();
    for (final name in f.used) {
      unawaited(AppAnalytics.track('patients_filter_used', {'filter': name}));
    }
  }

  void _applySaved(SavedFilter f) {
    if (_active?.id == f.id) {
      apply(PatientFilters.none);
      return;
    }
    if (!f.canOpen) {
      _snack(
        context.tr(
          "This filter can't be opened in the app. Open it on the website.",
        ),
      );
      return;
    }
    setState(() {
      _filters = PatientFilters.none;
      _active = f;
    });
    _load();
  }

  /// A saved filter of another registry has nothing in this one's list.
  bool _fits(SavedFilter f) {
    final registry = f.definition['classification'];
    return widget.registry == null ||
        registry == null ||
        registry == widget.registry;
  }

  void _snack(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  /// From the sheet: name it, save it, then it is the active filter.
  Future<bool> _save(PatientFilters f) async {
    final api = widget.savedFilters;
    if (api == null) return false;
    final name = await askFilterName(context);
    if (name == null || !mounted) return false;
    final failed = context.tr("Couldn't save. Try again.");
    try {
      final saved = await api.saveFilter(name, {
        'classification': ?widget.registry,
        ...f.toQuery(),
      });
      unawaited(AppAnalytics.track('filter_saved', const {}));
      if (saved != null && mounted) {
        setState(() => _saved = [..._saved, saved]);
      }
      return true;
    } catch (_) {
      if (mounted) _snack(failed);
      return false;
    }
  }

  Future<bool> _confirmDelete(SavedFilter f) async {
    final delete = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black54,
      transitionBuilder: nlDialogTransition,
      pageBuilder: (dialogContext, _, _) => NewLookTheme(
        child: Builder(
          builder: (dialogContext) => NLDialog(
            key: const ValueKey('filter-delete-dialog'),
            title: dialogContext.tr('Delete this filter?'),
            message: f.name,
            icon: Icons.delete_outline_rounded,
            tone: NLDialogTone.warning,
            primaryKey: const ValueKey('filter-delete-yes'),
            primaryLabel: dialogContext.tr('Delete'),
            primaryDestructive: true,
            onPrimary: () => Navigator.of(dialogContext).pop(true),
            secondaryLabel: dialogContext.tr('Cancel'),
            onSecondary: () => Navigator.of(dialogContext).pop(false),
          ),
        ),
      ),
    );
    return delete == true;
  }

  Future<void> _savedAction(SavedFilter f, SavedFilterAction action) async {
    final api = widget.savedFilters!;
    final failed = context.tr("Couldn't save. Try again.");
    try {
      if (action == SavedFilterAction.delete) {
        if (!await _confirmDelete(f) || !mounted) return;
        await api.deleteFilter(f.id);
        if (!mounted) return;
        if (_active?.id == f.id) apply(PatientFilters.none);
        setState(() => _saved = [..._saved.where((s) => s.id != f.id)]);
      } else {
        final name = await askFilterName(context, initial: f.name);
        if (name == null || name == f.name) return;
        await api.renameFilter(f.id, name);
        if (!mounted) return;
        setState(() {
          _saved = [
            for (final s in _saved) s.id == f.id ? s.copyWith(name: name) : s,
          ];
          if (_active?.id == f.id) _active = _active!.copyWith(name: name);
        });
      }
    } catch (_) {
      if (mounted) _snack(failed);
    }
  }

  Future<void> _open() async {
    final sources =
        widget.sources ?? PatientFilterSources.api(sl<PatientApiV4>());
    final picked = await showCentersSheet<PatientFilters>(
      context,
      builder: (_) => PatientFiltersSheet(
        initial: _filters,
        sources: sources,
        hideFollowUpDue: widget.hideFollowUpDue,
        registry: widget.registry,
        onSave: widget.savedFilters == null ? null : _save,
      ),
    );
    if (picked != null && mounted) apply(picked);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    final f = _filters;
    Widget chip(String key, String label, PatientFilters without) => InputChip(
          key: ValueKey('filter-chip-$key'),
          label: Text(label, style: type.small.copyWith(fontSize: 12)),
          onDeleted: () => apply(without),
          backgroundColor: c.segmentTrack,
          side: BorderSide.none,
          shape: const StadiumBorder(),
        );
    // A list with no patients at all has nothing to search or to group.
    final nothing = context.select<PatientsListCubit, bool>(
      (cubit) => cubit.state.total == 0 && cubit.state.items.isEmpty,
    );
    final untouched = f.isEmpty && _active == null && _query.isEmpty;
    if (nothing && untouched) return const SizedBox.shrink();
    final saved = [..._saved.where(_fits)];
    final range = {
      if (!f.age.isEmpty)
        'age': (context.tr('Age'), f.age, f.copyWith(age: const FilterRange())),
      if (!f.egfr.isEmpty)
        'egfr': (
          context.tr('Last eGFR'),
          f.egfr,
          f.copyWith(egfr: const FilterRange()),
        ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (saved.isNotEmpty)
          SavedFiltersRow(
            filters: saved,
            activeId: _active?.id,
            activeCount: _active == null
                ? null
                : context.select<PatientsListCubit, int?>(
                    (cubit) => cubit.state.loading ? null : cubit.state.total,
                  ),
            onTap: _applySaved,
            onAction: _savedAction,
          ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: TextField(
                key: const ValueKey('patients-list-search'),
                controller: _search,
                onChanged: _onSearch,
                // The server refuses a longer text.
                inputFormatters: [LengthLimitingTextInputFormatter(100)],
                style: type.small.copyWith(color: c.text),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: context.tr('Name, hospital, case number or ID'),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 18,
                    color: c.muted,
                  ),
                ),
              ),
            ),
            PopupMenuButton<PatientsListSort>(
              key: const ValueKey('patients-sort'),
              tooltip: context.tr('Sort'),
              onSelected: (sort) {
                setState(() => _sort = sort);
                _load();
              },
              itemBuilder: (menu) => [
                for (final sort in PatientsListSort.values)
                  PopupMenuItem(
                    key: ValueKey('patients-sort-${sort.name}'),
                    value: sort,
                    child: Text(menu.tr(sort.label)),
                  ),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.sort_rounded, size: 18, color: c.accent),
                    const SizedBox(width: 8),
                    Text(
                      _sort == null
                          ? context.tr('Sort')
                          : '${context.tr('Sort')}: '
                              '${context.tr(_sort!.label)}',
                      style: type.label.copyWith(
                        fontSize: 14,
                        color: c.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            TextButton.icon(
              key: const ValueKey('patients-filter'),
              onPressed: _open,
              style: TextButton.styleFrom(foregroundColor: c.accent),
              icon: const Icon(Icons.tune_rounded, size: 18),
              label: Text(context.tr('Filter')),
            ),
          ],
        ),
        if (!f.isEmpty)
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              if (f.registry != null)
                chip(
                  'registry',
                  f.registry!.nameFor(lang),
                  f.copyWith(registry: () => null, stages: const []),
                ),
              for (final stage in f.stages)
                chip(
                  'stage-${stage.key}',
                  stage.key == PatientFilters.noStage.key
                      ? context.tr(stage.name)
                      : stage.nameFor(lang),
                  f.copyWith(
                    stages: [
                      for (final o in f.stages)
                        if (o.key != stage.key) o,
                    ],
                  ),
                ),
              if (f.sex != null)
                chip('sex', context.tr(f.sex!), f.copyWith(sex: () => null)),
              for (final MapEntry(:key, value: (name, ends, without))
                  in range.entries)
                chip(
                  key,
                  '$name: ${filterValueText(
                    null,
                    ends.raw,
                    tr: context.tr,
                    date: context.nlDates().format,
                  )}',
                  without,
                ),
              for (final i in f.icd10)
                chip(
                  'icd10-${i.code}',
                  i.code,
                  f.copyWith(
                    icd10: [
                      for (final o in f.icd10)
                        if (o.code != i.code) o,
                    ],
                  ),
                ),
              if (f.center != null)
                chip(
                  'center',
                  lang == 'ar' && f.center!.nameAr != null
                      ? f.center!.nameAr!
                      : f.center!.name,
                  f.copyWith(center: () => null),
                ),
              if (f.study != null)
                chip('study', f.study!.name, f.copyWith(study: () => null)),
              if (f.belowMinimum)
                chip(
                  'below-minimum',
                  context.tr('Below minimum'),
                  f.copyWith(belowMinimum: false),
                ),
              if (f.followUpDue)
                chip(
                  'follow-up-due',
                  context.tr('Follow-up due'),
                  f.copyWith(followUpDue: false),
                ),
              for (final i in f.countries)
                chip(
                  'country-${i.code}',
                  dictionaryItemText('countries', i, lang),
                  f.copyWith(countries: _without(f.countries, i)),
                ),
              for (final i in f.nationalities)
                chip(
                  'nationality-${i.code}',
                  '${context.tr('Nationality')}: '
                      '${dictionaryItemText('countries', i, lang)}',
                  f.copyWith(nationalities: _without(f.nationalities, i)),
                ),
              for (final r in f.regions)
                chip(
                  'region-$r',
                  context.tr(PatientFilters.regionNames[r] ?? r),
                  f.copyWith(
                    regions: [
                      for (final o in f.regions)
                        if (o != r) o,
                    ],
                  ),
                ),
            ],
          ),
      ],
    );
  }
}

List<DictionaryItem> _without(List<DictionaryItem> list, DictionaryItem item) =>
    [
      for (final o in list)
        if (o.code != item.code) o,
    ];

/// How the list may be ordered (`sort` of GET v4/patients).
enum PatientsListSort {
  updated('Last updated', 'updated_at', 'desc'),
  added('Date added', 'created_at', 'desc'),
  name('Name', 'name', 'asc'),
  age('Age', 'age', 'asc'),
  hospital('Hospital', 'hospital', 'asc');

  const PatientsListSort(this.label, this.key, this.direction);

  final String label;
  final String key;
  final String direction;
}

/// Bottom sheet with the filter groups, Apply and Clear.
class PatientFiltersSheet extends StatefulWidget {
  const PatientFiltersSheet({
    super.key,
    required this.initial,
    required this.sources,
    this.hideFollowUpDue = false,
    this.onSave,
    this.registry,
  });

  /// The list is of this registry already: only its stages are offered.
  final String? registry;

  final PatientFilters initial;
  final PatientFilterSources sources;
  final bool hideFollowUpDue;

  /// "Save this filter" (spec 5.5); true once saved. Null hides it.
  final Future<bool> Function(PatientFilters)? onSave;

  @override
  State<PatientFiltersSheet> createState() => _PatientFiltersSheetState();
}

class _PatientFiltersSheetState extends State<PatientFiltersSheet> {
  late PatientFilters _f = widget.initial;
  List<ClassificationNode> _registries = const [];
  List<Center> _centers = const [];
  List<Study> _studies = const [];

  /// The server knows the list of countries. An older one does not, and it
  /// would leave these filters out without saying so.
  bool _hasCountries = false;

  late final _boxes = {
    'age-from': TextEditingController(text: _f.age.from),
    'age-to': TextEditingController(text: _f.age.to),
    'egfr-from': TextEditingController(text: _f.egfr.from),
    'egfr-to': TextEditingController(text: _f.egfr.to),
  };

  @override
  void dispose() {
    for (final box in _boxes.values) {
      box.dispose();
    }
    super.dispose();
  }

  FilterRange _typed(String name) {
    String? end(String key) {
      final text = _boxes[key]!.text.trim();
      return text.isEmpty ? null : text;
    }

    return FilterRange(from: end('$name-from'), to: end('$name-to'));
  }

  @override
  void initState() {
    super.initState();
    // Each group is optional: a failed list just hides its group.
    widget.sources.registries().then((v) {
      if (mounted) setState(() => _registries = v);
    }, onError: (Object _) {});
    widget.sources.centers().then((v) {
      if (mounted) setState(() => _centers = v);
    }, onError: (Object _) {});
    widget.sources.studies().then((v) {
      if (mounted) setState(() => _studies = v);
    }, onError: (Object _) {});
    widget.sources.search?.call('countries', 'egypt').then((v) {
      if (mounted && v.isNotEmpty) setState(() => _hasCountries = true);
    }, onError: (Object _) {});
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    Widget title(String t) => Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 6),
          child: Text(t, style: type.small.copyWith(color: c.muted)),
        );
    Widget pills<T>(
      String key,
      List<T> list,
      String Function(T) id,
      String Function(T) label,
      T? selected,
      ValueChanged<T?> onChanged,
    ) =>
        list.length > LongOptionPicker.threshold
            ? LongOptionPicker(
                key: ValueKey('filter-$key-picker'),
                pickerId: 'filter-$key',
                labels: [for (final item in list) label(item)],
                selected: {if (selected != null) label(selected)},
                onPick: (l) {
                  for (final item in list) {
                    if (label(item) == l) onChanged(item);
                  }
                },
              )
            : Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final item in list)
                    OptionPill(
                      key: ValueKey('filter-$key-${id(item)}'),
                      label: label(item),
                      selected: selected != null && id(selected) == id(item),
                      onTap: () => onChanged(
                        selected != null && id(selected) == id(item)
                            ? null
                            : item,
                      ),
                    ),
                ],
              );
    final registries = [
      for (final r in _registries)
        if (r.kind == null || r.kind == 'registry') r,
    ];
    final registry = widget.registry == null
        ? _f.registry
        : registries.where((r) => r.key == widget.registry).firstOrNull;
    final stages = [
      ...?registry?.children,
      if (registry?.key == 'ckd' && registry!.children.isNotEmpty)
        PatientFilters.noStage,
    ];
    Widget numbers(String name, void Function(FilterRange) keep) => Row(
          children: [
            for (final (i, (end, label)) in const [
              ('from', 'From'),
              ('to', 'To'),
            ].indexed) ...[
              if (i > 0) const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  key: ValueKey('filter-$name-$end'),
                  controller: _boxes['$name-$end'],
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    const LatinDigitsFormatter(),
                    LengthLimitingTextInputFormatter(3),
                  ],
                  decoration: InputDecoration(
                    isDense: true,
                    labelText: context.tr(label),
                  ),
                  onChanged: (_) => setState(() => keep(_typed(name))),
                ),
              ),
            ],
          ],
        );
    final body = SingleChildScrollView(
      key: const ValueKey('patient-filters-sheet'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('Filter'),
            style: type.label.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          if (registries.isNotEmpty && widget.registry == null) ...[
            title(context.tr('Registry')),
            pills<ClassificationNode>(
              'registry',
              registries,
              (r) => r.key,
              (r) => r.nameFor(lang),
              _f.registry,
              (r) => setState(
                () => _f = _f.copyWith(registry: () => r, stages: const []),
              ),
            ),
          ],
          if (stages.isNotEmpty) ...[
            title(context.tr('Stage')),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final stage in stages)
                  OptionPill(
                    key: ValueKey('filter-stage-${stage.key}'),
                    label: stage.key == PatientFilters.noStage.key
                        ? context.tr(stage.name)
                        : stage.nameFor(lang),
                    selected: _f.stages.any((s) => s.key == stage.key),
                    onTap: () => setState(
                      () => _f = _f.copyWith(
                        stages: _f.stages.any((s) => s.key == stage.key)
                            ? [
                                for (final o in _f.stages)
                                  if (o.key != stage.key) o,
                              ]
                            : [..._f.stages, stage],
                      ),
                    ),
                  ),
              ],
            ),
          ],
          title(context.tr('Last eGFR')),
          numbers('egfr', (r) => _f = _f.copyWith(egfr: r)),
          title(context.tr('Sex')),
          pills<String>(
            'sex',
            const ['Male', 'Female'],
            (x) => x,
            context.tr,
            _f.sex,
            (x) => setState(() => _f = _f.copyWith(sex: () => x)),
          ),
          title(context.tr('Age')),
          numbers('age', (r) => _f = _f.copyWith(age: r)),
          title('ICD-10'),
          DictionaryLookupField(
            key: const ValueKey('filter-icd10'),
            dictionaryKey: 'icd10',
            label: '',
            multiple: true,
            values: _f.icd10,
            search: widget.sources.search,
            onChanged: (v) => setState(() => _f = _f.copyWith(icd10: v)),
          ),
          if (_centers.isNotEmpty) ...[
            title(context.tr('Center')),
            pills<Center>(
              'center',
              _centers,
              (x) => x.id,
              (x) => lang == 'ar' && x.nameAr != null ? x.nameAr! : x.name,
              _f.center,
              (x) => setState(() => _f = _f.copyWith(center: () => x)),
            ),
          ],
          if (_studies.isNotEmpty) ...[
            title(context.tr('Study')),
            pills<Study>(
              'study',
              _studies,
              (x) => x.id,
              (x) => x.name,
              _f.study,
              (x) => setState(() => _f = _f.copyWith(study: () => x)),
            ),
          ],
          if (_hasCountries) ...[
            title(context.tr('Country')),
            DictionaryLookupField(
              key: const ValueKey('filter-country'),
              dictionaryKey: 'countries',
              label: '',
              hint: context.tr('Search countries'),
              multiple: true,
              values: _f.countries,
              search: widget.sources.search,
              onChanged: (v) =>
                  setState(() => _f = _f.copyWith(countries: v)),
            ),
            title(context.tr('Nationality')),
            DictionaryLookupField(
              key: const ValueKey('filter-nationality'),
              dictionaryKey: 'countries',
              label: '',
              hint: context.tr('Search countries'),
              multiple: true,
              values: _f.nationalities,
              search: widget.sources.search,
              onChanged: (v) =>
                  setState(() => _f = _f.copyWith(nationalities: v)),
            ),
            title(context.tr('Region')),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in PatientFilters.regionNames.entries)
                  OptionPill(
                    key: ValueKey('filter-region-${r.key}'),
                    label: context.tr(r.value),
                    selected: _f.regions.contains(r.key),
                    onTap: () => setState(
                      () => _f = _f.copyWith(
                        regions: _f.regions.contains(r.key)
                            ? [
                                for (final o in _f.regions)
                                  if (o != r.key) o,
                              ]
                            : [..._f.regions, r.key],
                      ),
                    ),
                  ),
              ],
            ),
          ],
          title(context.tr('Completeness')),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OptionPill(
                key: const ValueKey('filter-below-minimum'),
                label: context.tr('Below minimum'),
                selected: _f.belowMinimum,
                onTap: () => setState(
                  () => _f = _f.copyWith(belowMinimum: !_f.belowMinimum),
                ),
              ),
              if (!widget.hideFollowUpDue)
                OptionPill(
                  key: const ValueKey('filter-follow-up-due'),
                  label: context.tr('Follow-up due'),
                  selected: _f.followUpDue,
                  onTap: () => setState(
                    () => _f = _f.copyWith(followUpDue: !_f.followUpDue),
                  ),
                ),
            ],
          ),
          if (widget.onSave != null && !_f.isEmpty) ...[
            const SizedBox(height: 14),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                key: const ValueKey('filter-save'),
                onPressed: () async {
                  final f = _f;
                  final nav = Navigator.of(context);
                  if (await widget.onSave!(f)) nav.pop(f);
                },
                style: TextButton.styleFrom(foregroundColor: c.accent),
                icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                label: Text(context.tr('Save this filter')),
              ),
            ),
          ],
        ],
      ),
    );
    // The buttons stay in sight however long the groups are.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(child: body),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: NLSecondaryButton(
                  key: const ValueKey('filter-clear'),
                  label: context.tr('Clear'),
                  onPressed: () =>
                      Navigator.of(context).pop(PatientFilters.none),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: NLPrimaryButton(
                  key: const ValueKey('filter-apply'),
                  label: context.tr('Apply'),
                  onPressed: () => Navigator.of(context).pop(_f),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
