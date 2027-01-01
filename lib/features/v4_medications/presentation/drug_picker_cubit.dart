import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/network/page_reads.dart';
import '../data/medications_api.dart';
import '../domain/medication_models.dart';

enum DrugSearchStatus { idle, searching, done, failed }

class DrugPickerState {
  const DrugPickerState({
    this.query = '',
    this.status = DrugSearchStatus.idle,
    this.result = const DrugSearchResult(),
    this.adding = false,
  });

  final String query;
  final DrugSearchStatus status;
  final DrugSearchResult result;
  final bool adding;

  DrugPickerState copyWith({
    String? query,
    DrugSearchStatus? status,
    DrugSearchResult? result,
    bool? adding,
  }) => DrugPickerState(
    query: query ?? this.query,
    status: status ?? this.status,
    result: result ?? this.result,
    adding: adding ?? this.adding,
  );
}

/// Drug search (spec 4.5): 2 letters at least, debounced; "Not found? Add
/// it" sends a pending drug.
class DrugPickerCubit extends Cubit<DrugPickerState>
    with StopsReads<DrugPickerState> {
  DrugPickerCubit(
    this._api, {
    this.debounce = const Duration(milliseconds: 350),
    void Function(String event, Map<String, Object> props)? track,
  }) : _track = track ?? ((_, _) {}),
       super(const DrugPickerState());

  final MedicationsApi _api;
  final Duration debounce;
  final void Function(String event, Map<String, Object> props) _track;
  Timer? _timer;
  int _seq = 0;

  void setQuery(String text) {
    final q = text.trim();
    _timer?.cancel();
    // An answer to the older text is out of date from here on.
    _seq++;
    if (q.length < 2) {
      emit(DrugPickerState(query: text));
      return;
    }
    emit(state.copyWith(query: text, status: DrugSearchStatus.searching));
    _timer = Timer(debounce, () => _search(q));
  }

  Future<void> retry() => _search(state.query.trim());

  Future<void> _search(String q) async {
    final seq = ++_seq;
    emit(state.copyWith(status: DrugSearchStatus.searching));
    try {
      final result = await reading(() => _api.searchDrugs(q));
      if (isClosed || seq != _seq) return;
      emit(state.copyWith(status: DrugSearchStatus.done, result: result));
      _track('drug_search', {'has_result': !result.isEmpty});
    } catch (_) {
      if (!isClosed && seq == _seq) {
        emit(state.copyWith(status: DrugSearchStatus.failed));
      }
    }
  }

  /// Adds the doctor's own drug; returns it (pending) for the editor.
  Future<DrugProduct?> addDrug({
    required String name,
    String? strength,
    String? form,
    String? route,
  }) async {
    emit(state.copyWith(adding: true));
    try {
      final p = await _api.addDrug({
        'trade_name_en': name.trim(),
        if (strength != null && strength.trim().isNotEmpty)
          'strength': strength.trim(),
        if (form != null && form.trim().isNotEmpty) 'form': form.trim(),
        'route': ?route,
      });
      _track('drug_added_by_doctor', const {});
      return p;
    } finally {
      if (!isClosed) emit(state.copyWith(adding: false));
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
