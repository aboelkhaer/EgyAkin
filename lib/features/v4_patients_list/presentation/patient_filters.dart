import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart' hide Center;
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_lookup/dictionary_lookup.dart';
import '../../v4_lookup/lookup_cubit.dart';
import '../../v4_medications/presentation/medicine_editor_sheet.dart'
    show OptionPill;
import '../../v4_patient_api/patient_api_models.dart';
import '../../v4_patient_api/patient_api_v4.dart';
import 'patients_list_cubit.dart';

/// The filters of the v4 patients list (spec 2.14). Query names are the
/// planned P2-L11 ones: classification, stage, icd10 (comma list),
/// center_id, study_id, minimum_complete=0, follow_up_due=1.
class PatientFilters {
  const PatientFilters({
    this.registry,
    this.stage,
    this.icd10 = const [],
    this.center,
    this.study,
    this.belowMinimum = false,
    this.followUpDue = false,
  });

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
      !followUpDue;

  Map<String, Object?> toQuery() => {
    if (registry != null) 'classification': registry!.key,
    if (stage != null) 'stage': stage!.key,
    if (icd10.isNotEmpty) 'icd10': icd10.map((i) => i.code).join(','),
    if (center != null) 'center_id': center!.id,
    if (study != null) 'study_id': study!.id,
    if (belowMinimum) 'minimum_complete': 0,
    if (followUpDue) 'follow_up_due': 1,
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
  ];

  PatientFilters copyWith({
    ClassificationNode? Function()? registry,
    ClassificationNode? Function()? stage,
    List<DictionaryItem>? icd10,
    Center? Function()? center,
    Study? Function()? study,
    bool? belowMinimum,
    bool? followUpDue,
  }) => PatientFilters(
    registry: registry == null ? this.registry : registry(),
    stage: stage == null ? this.stage : stage(),
    icd10: icd10 ?? this.icd10,
    center: center == null ? this.center : center(),
    study: study == null ? this.study : study(),
    belowMinimum: belowMinimum ?? this.belowMinimum,
    followUpDue: followUpDue ?? this.followUpDue,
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
  });

  final Map<String, Object?> base;
  final PatientFilterSources? sources;

  /// The list is already "follow-up due".
  final bool hideFollowUpDue;

  @override
  State<PatientFiltersBar> createState() => PatientFiltersBarState();
}

class PatientFiltersBarState extends State<PatientFiltersBar> {
  PatientFilters _filters = PatientFilters.none;

  void apply(PatientFilters f) {
    setState(() => _filters = f);
    context.read<PatientsListCubit>().setFilters({
      ...widget.base,
      ...f.toQuery(),
    });
    for (final name in f.used) {
      unawaited(AppAnalytics.track('patients_filter_used', {'filter': name}));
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
            ],
          ),
      ],
    );
  }
}

/// Bottom sheet with the filter groups, Apply and Clear.
class PatientFiltersSheet extends StatefulWidget {
  const PatientFiltersSheet({
    super.key,
    required this.initial,
    required this.sources,
    this.hideFollowUpDue = false,
  });

  final PatientFilters initial;
  final PatientFilterSources sources;
  final bool hideFollowUpDue;

  @override
  State<PatientFiltersSheet> createState() => _PatientFiltersSheetState();
}

class _PatientFiltersSheetState extends State<PatientFiltersSheet> {
  late PatientFilters _f = widget.initial;
  List<ClassificationNode> _registries = const [];
  List<Center> _centers = const [];
  List<Study> _studies = const [];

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
    ) => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in list)
          OptionPill(
            key: ValueKey('filter-$key-${id(item)}'),
            label: label(item),
            selected: selected != null && id(selected) == id(item),
            onTap: () => onChanged(
              selected != null && id(selected) == id(item) ? null : item,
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
