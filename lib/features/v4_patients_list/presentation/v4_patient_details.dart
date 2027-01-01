import 'package:egy_akin/app/network/page_reads.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';

import '../../../exports.dart';
import '../../v4_patient_api/patient_api_models.dart';
import '../../v4_patient_api/patient_api_switch.dart';
import '../../v4_patient_api/patient_api_v4.dart';
import '../../v4_patient_file/presentation/registry_names.dart';
import 'patients_list_cubit.dart';

/// What a patients table needs from the v4 API: the rows on screen with
/// their v4 values, and the search typed above the table.
class V4PatientDetailsView {
  const V4PatientDetailsView({
    required this.rows,
    required this.registries,
    required this.marked,
    required this.searching,
    required this.loading,
    required this.total,
    required this.hasMore,
    required this.onLoadMore,
    required this.controller,
    required this.onSearchChanged,
    required this.onClearSearch,
  });

  final List<PatientHomeDataModel> rows;

  /// "CKD · G3b" per patient id.
  final Map<int, String> registries;

  /// Ids on the doctor's Marked list.
  final Set<int> marked;

  /// Rows are search results, not the list's own page.
  final bool searching;
  final bool loading;
  final int? total;
  final bool hasMore;
  final VoidCallback onLoadMore;
  final TextEditingController controller;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
}

/// The v4 loader of the patients tables; null keeps today's v3 table.
LoadPatientsPage? defaultV4PatientsLoader() {
  if (!PatientApiSwitch.useV4 || !sl.isRegistered<PatientApiV4>()) return null;
  final api = sl<PatientApiV4>();
  return (page, filters) => api.patients(page: page, filters: filters);
}

/// Fills the rows of a patients table from `GET v4/patients` (eGFR,
/// completeness, registries) and searches in place while the doctor types.
///
/// The lists themselves still come from the endpoints both versions share,
/// so filters, sort and export stay as they are; those endpoints have no v4
/// answers, which left the eGFR and Sections columns empty.
class V4PatientDetails extends StatefulWidget {
  const V4PatientDetails({
    super.key,
    required this.load,
    required this.patients,
    required this.builder,
    this.searchFilters = const {'scope': 'all'},
  });

  final LoadPatientsPage load;
  final List<PatientHomeDataModel> patients;
  final Widget Function(BuildContext context, V4PatientDetailsView view)
  builder;

  /// Where the search looks: `scope` or `marked` of the tab on screen.
  final Map<String, Object?> searchFilters;

  static const searchDelay = Duration(milliseconds: 350);

  /// One page of the endpoint.
  static const batch = 50;

  @override
  State<V4PatientDetails> createState() => _V4PatientDetailsState();
}

class _V4PatientDetailsState extends State<V4PatientDetails>
    with StopsPageReads<V4PatientDetails> {
  final _controller = TextEditingController();
  final Map<int, PatientListItem> _details = {};
  final Set<int> _asked = {};

  Timer? _timer;
  String _query = '';
  int _search = 0;
  List<PatientListItem> _found = const [];
  bool _loading = false;
  int? _total;
  int _page = 0;
  bool _hasMore = false;

  @override
  void initState() {
    super.initState();
    unawaited(_fill());
  }

  @override
  void didUpdateWidget(V4PatientDetails old) {
    super.didUpdateWidget(old);
    // Compared as written: the filters hold lists and ranges.
    if ('${old.searchFilters}' != '${widget.searchFilters}' &&
        _query.isNotEmpty) {
      unawaited(_run(1));
    }
    if (!identical(old.patients, widget.patients)) unawaited(_fill());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// A failed read leaves the row as it was.
  Future<void> _fill() async {
    final ids = [
      for (final p in widget.patients)
        if (p.id != null && !_asked.contains(p.id)) p.id!,
    ];
    _asked.addAll(ids);
    for (var i = 0; i < ids.length; i += V4PatientDetails.batch) {
      final part = ids.skip(i).take(V4PatientDetails.batch).toList();
      try {
        final page = await reading(
          () => widget.load(1, {
            'ids': part.join(','),
            'scope': 'all',
            'with_egfr': 1,
            'per_page': V4PatientDetails.batch,
          }),
        );
        if (!mounted) return;
        setState(() => _keep(page.items));
      } catch (_) {
        if (!mounted) return;
        _asked.removeAll(part);
      }
    }
  }

  void _keep(List<PatientListItem> items) {
    for (final item in items) {
      final id = int.tryParse(item.id);
      if (id != null) _details[id] = item;
    }
  }

  void _onSearchChanged(String text) {
    _timer?.cancel();
    final query = text.trim();
    if (query == _query) return;
    if (query.isEmpty) {
      _clear();
      return;
    }
    _timer = Timer(V4PatientDetails.searchDelay, () {
      if (!mounted) return;
      _query = query;
      unawaited(_run(1));
    });
  }

  void _clear() {
    _timer?.cancel();
    _controller.clear();
    _search++;
    setState(() {
      _query = '';
      _found = const [];
      _loading = false;
      _total = null;
      _hasMore = false;
    });
  }

  /// Only the last search typed may answer.
  Future<void> _run(int page) async {
    final search = ++_search;
    setState(() => _loading = true);
    try {
      final result = await reading(
        () => widget.load(page, {
          ...widget.searchFilters,
          'q': _query,
          'with_egfr': 1,
        }),
      );
      if (!mounted || search != _search) return;
      setState(() {
        _found = page == 1 ? result.items : [..._found, ...result.items];
        _keep(result.items);
        _total = result.meta.total;
        _page = result.meta.currentPage;
        _hasMore = result.meta.hasMore;
        _loading = false;
      });
    } catch (_) {
      if (!mounted || search != _search) return;
      setState(() {
        _loading = false;
        if (page == 1) {
          _found = const [];
          _total = 0;
          _hasMore = false;
        }
      });
    }
  }

  PatientHomeDataModel _merge(PatientHomeDataModel p) {
    final d = _details[p.id];
    if (d == null) return p;
    return p.copyWith(
      age: d.age ?? p.age,
      egfr: d.lastEgfr ?? p.egfr,
      completenessPercent: d.completeness?.percent ?? p.completenessPercent,
      missingCount: d.completeness?.missingCount ?? p.missingCount,
      minimumComplete: d.completeness?.minimumComplete ?? p.minimumComplete,
      nextSection: d.nextSectionId == null
          ? p.nextSection
          : NextSectionModel(id: d.nextSectionId),
    );
  }

  static PatientHomeDataModel _row(PatientListItem item) => PatientHomeDataModel(
    id: int.tryParse(item.id),
    name: item.name,
    hospital: item.hospital,
    age: item.age,
    egfr: item.lastEgfr,
    updatedAt: item.updatedAt?.toIso8601String(),
    doctor: item.ownerName == null
        ? null
        : DoctorModel(
            id: int.tryParse(item.ownerId ?? ''),
            firstName: item.ownerName,
          ),
    sections: SectionHomeDataModel(
      patientId: int.tryParse(item.id),
      submitStatus: item.submitted,
      outcomeStatus: item.hasOutcome,
      caseStatus: item.caseStatus,
      outcomeMissing: item.outcomeMissing,
    ),
    completenessPercent: item.completeness?.percent,
    missingCount: item.completeness?.missingCount,
    minimumComplete: item.completeness?.minimumComplete,
    nextSection: item.nextSectionId == null
        ? null
        : NextSectionModel(id: item.nextSectionId),
  );

  @override
  Widget build(BuildContext context) {
    final searching = _query.isNotEmpty;
    return widget.builder(
      context,
      V4PatientDetailsView(
        rows: searching
            ? [for (final item in _found) _row(item)]
            : [for (final p in widget.patients) _merge(p)],
        registries: {
          for (final e in _details.entries)
            if (e.value.episodes.isNotEmpty)
              e.key: e.value.episodes
                  .map((x) => registryWithStage(context, e.value.episodes, x))
                  .join(', '),
        },
        marked: {
          for (final e in _details.entries)
            if (e.value.isMarked) e.key,
        },
        searching: searching,
        loading: _loading,
        total: _total,
        hasMore: _hasMore,
        onLoadMore: () {
          if (!_loading) unawaited(_run(_page + 1));
        },
        controller: _controller,
        onSearchChanged: _onSearchChanged,
        onClearSearch: _clear,
      ),
    );
  }
}

/// The search box of the v4 patients table: filters the table as the
/// doctor types.
class V4PatientsSearchField extends StatelessWidget {
  const V4PatientsSearchField({super.key, required this.view});

  final V4PatientDetailsView view;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.control),
      borderSide: BorderSide(color: color),
    );
    return SizedBox(
      height: 40,
      child: TextField(
        key: const ValueKey('patients-search'),
        controller: view.controller,
        onChanged: view.onSearchChanged,
        // The server refuses a longer text.
        inputFormatters: [LengthLimitingTextInputFormatter(100)],
        style: AppText.table.copyWith(color: t.ink),
        textAlignVertical: TextAlignVertical.center,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: t.surface,
          contentPadding: EdgeInsets.zero,
          hintText: context.tr('Name, hospital, case number or ID'),
          hintStyle: AppText.table.copyWith(color: t.muted),
          prefixIcon: Icon(Icons.search_rounded, size: 18, color: t.muted),
          suffixIcon: view.searching
              ? IconButton(
                  key: const ValueKey('patients-search-clear'),
                  tooltip: context.tr(AppStrings.clear),
                  onPressed: view.onClearSearch,
                  icon: Icon(Icons.close_rounded, size: 18, color: t.muted),
                )
              : null,
          border: border(t.inputBorder),
          enabledBorder: border(t.inputBorder),
          focusedBorder: border(t.primary),
        ),
      ),
    );
  }
}
