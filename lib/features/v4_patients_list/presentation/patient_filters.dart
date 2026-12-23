import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart' hide Center;
import '../../v4_centers/presentation/widgets/choice_row.dart';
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
/// planned P2-L11 ones: classification, stage, icd10 (comma list),
/// center_id, study_id, minimum_complete=0, follow_up_due=1; country and
/// nationality are comma lists of two-letter codes, region of [regions].
class PatientFilters {
  const PatientFilters({
    this.registry,
    this.stage,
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
  final ClassificationNode? stage;
  final List<DictionaryItem> icd10;
  final Center? center;
  final Study? study;
  final bool belowMinimum;
  final bool followUpDue;

  static const none = PatientFilters();

  bool get isEmpty =>
      registry == null &&
      stage == null &&
      icd10.isEmpty &&
      center == null &&
      study == null &&
      !belowMinimum &&
      !followUpDue &&
      countries.isEmpty &&
      nationalities.isEmpty &&
      regions.isEmpty;

  Map<String, Object?> toQuery() => {
        if (registry != null) 'classification': registry!.key,
        if (stage != null) 'stage': stage!.key,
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
        if (stage != null) 'stage',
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
    ClassificationNode? Function()? stage,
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
        stage: stage == null ? this.stage : stage(),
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
  });

  final Map<String, Object?> base;
  final PatientFilterSources? sources;

  /// Saved filters (spec 5.5, `v4/cohorts`); null hides them.
  final ResearchApi? savedFilters;

  /// The list is already "follow-up due".
  final bool hideFollowUpDue;

  @override
  State<PatientFiltersBar> createState() => PatientFiltersBarState();
}

class PatientFiltersBarState extends State<PatientFiltersBar> {
  PatientFilters _filters = PatientFilters.none;
  List<SavedFilter> _saved = const [];
  SavedFilter? _active;

  @override
  void initState() {
    super.initState();
    widget.savedFilters?.savedFilters().then((v) {
      if (mounted) setState(() => _saved = v);
    }, onError: (Object _) {});
  }

  void apply(PatientFilters f) {
    setState(() {
      _filters = f;
      _active = null;
    });
    context.read<PatientsListCubit>().setFilters({
      ...widget.base,
      ...f.toQuery(),
    });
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
    context.read<PatientsListCubit>().setFilters({
      ...widget.base,
      ...f.definition,
    });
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
      final saved = await api.saveFilter(name, f.toQuery());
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
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_saved.isNotEmpty)
          SavedFiltersRow(
            filters: _saved,
            activeId: _active?.id,
            activeCount: _active == null
                ? null
                : context.select<PatientsListCubit, int?>(
                    (cubit) => cubit.state.loading ? null : cubit.state.total,
                  ),
            onTap: _applySaved,
            onAction: _savedAction,
          ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            key: const ValueKey('patients-filter'),
            onPressed: _open,
            style: TextButton.styleFrom(foregroundColor: c.accent),
            icon: const Icon(Icons.tune_rounded, size: 18),
            label: Text(context.tr('Filter')),
          ),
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
                  f.copyWith(registry: () => null, stage: () => null),
                ),
              if (f.stage != null)
                chip(
                  'stage',
                  f.stage!.nameFor(lang),
                  f.copyWith(stage: () => null),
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

/// Bottom sheet with the filter groups, Apply and Clear.
class PatientFiltersSheet extends StatefulWidget {
  const PatientFiltersSheet({
    super.key,
    required this.initial,
    required this.sources,
    this.hideFollowUpDue = false,
    this.onSave,
  });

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
    final stages = _f.registry?.children ?? const <ClassificationNode>[];
    return SingleChildScrollView(
      key: const ValueKey('patient-filters-sheet'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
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
          if (registries.isNotEmpty) ...[
            title(context.tr('Registry')),
            pills<ClassificationNode>(
              'registry',
              registries,
              (r) => r.key,
              (r) => r.nameFor(lang),
              _f.registry,
              (r) => setState(
                () => _f = _f.copyWith(registry: () => r, stage: () => null),
              ),
            ),
          ],
          if (stages.isNotEmpty) ...[
            title(context.tr('Stage')),
            pills<ClassificationNode>(
              'stage',
              stages,
              (r) => r.key,
              (r) => r.nameFor(lang),
              _f.stage,
              (r) => setState(() => _f = _f.copyWith(stage: () => r)),
            ),
          ],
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
          const SizedBox(height: 20),
          Row(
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
        ],
      ),
    );
  }
}
