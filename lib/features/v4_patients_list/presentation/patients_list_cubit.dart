import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/network/page_reads.dart';
import '../../v4_patient_api/patient_api_models.dart';

/// One page of `GET v4/patients` with the given filters.
typedef LoadPatientsPage =
    Future<PatientListPage> Function(int page, Map<String, Object?> filters);

class PatientsListState {
  const PatientsListState({
    this.items = const [],
    this.loading = true,
    this.loadingMore = false,
    this.failed = false,
    this.moreFailed = false,
    this.page = 0,
    this.hasMore = false,
    this.total,
    this.filters = const {},
  });

  final List<PatientListItem> items;
  final bool loading;
  final bool loadingMore;
  final bool failed;

  /// "Show more" got no answer; the patients on screen stay.
  final bool moreFailed;
  final int page;
  final bool hasMore;
  final int? total;

  /// Query parameters sent with every page (e.g. `follow_up_due=1`).
  final Map<String, Object?> filters;

  PatientsListState copyWith({
    List<PatientListItem>? items,
    bool? loading,
    bool? loadingMore,
    bool? failed,
    bool? moreFailed,
    int? page,
    bool? hasMore,
    int? total,
    Map<String, Object?>? filters,
  }) => PatientsListState(
    items: items ?? this.items,
    loading: loading ?? this.loading,
    loadingMore: loadingMore ?? this.loadingMore,
    failed: failed ?? this.failed,
    moreFailed: moreFailed ?? this.moreFailed,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    total: total ?? this.total,
    filters: filters ?? this.filters,
  );
}

class PatientsListCubit extends Cubit<PatientsListState>
    with StopsReads<PatientsListState> {
  PatientsListCubit(this._load, {Map<String, Object?> filters = const {}})
    : super(PatientsListState(filters: filters));

  final LoadPatientsPage _load;

  /// Grows with each new list, so a slow answer for older filters is dropped.
  int _listCall = 0;

  bool _isOld(int call) => isClosed || call != _listCall;

  Future<void> load() async {
    final call = ++_listCall;
    emit(PatientsListState(filters: state.filters));
    try {
      final page = await reading(() => _load(1, state.filters));
      if (_isOld(call)) return;
      emit(
        state.copyWith(
          items: page.items,
          loading: false,
          page: page.meta.currentPage,
          hasMore: page.meta.hasMore,
          total: page.meta.total,
        ),
      );
    } catch (_) {
      if (_isOld(call)) return;
      emit(state.copyWith(loading: false, failed: true));
    }
  }

  Future<void> loadMore() async {
    if (state.loading || state.loadingMore || !state.hasMore) return;
    final call = _listCall;
    emit(state.copyWith(loadingMore: true, moreFailed: false));
    try {
      final page = await reading(
        () => _load(state.page + 1, state.filters),
      );
      if (_isOld(call)) return;
      emit(
        state.copyWith(
          items: [...state.items, ...page.items],
          loadingMore: false,
          page: page.meta.currentPage,
          hasMore: page.meta.hasMore,
        ),
      );
    } catch (_) {
      if (_isOld(call)) return;
      emit(state.copyWith(loadingMore: false, moreFailed: true));
    }
  }

  /// New filters; reloads from page 1.
  Future<void> setFilters(Map<String, Object?> filters) async {
    emit(PatientsListState(filters: filters));
    await load();
  }
}
