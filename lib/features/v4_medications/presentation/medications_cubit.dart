import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/medications_api.dart';
import '../domain/medication_models.dart';

enum MedicationsFilter { all, active, stopped }

class MedicationsState {
  const MedicationsState({
    this.items = const [],
    this.options = MedicationOptions.empty,
    this.loading = true,
    this.failed = false,
    this.filter = MedicationsFilter.all,
    this.busy = false,
  });

  final List<Medication> items;
  final MedicationOptions options;
  final bool loading;
  final bool failed;
  final MedicationsFilter filter;

  /// A save, stop or delete is on its way.
  final bool busy;

  /// The discharge medicines in use, whatever the filter shows: what a
  /// template is made of.
  List<Medication> get activeDischarge => [
    for (final m in items)
      if (m.setting == MedicationSetting.discharge && m.isActive) m,
  ];

  List<Medication> inSetting(MedicationSetting s) => [
    for (final m in items)
      if (m.setting == s &&
          switch (filter) {
            MedicationsFilter.all => true,
            MedicationsFilter.active => m.isActive,
            MedicationsFilter.stopped => !m.isActive,
          })
        m,
  ];

  int get activeCount => items.where((m) => m.isActive).length;

  MedicationsState copyWith({
    List<Medication>? items,
    MedicationOptions? options,
    bool? loading,
    bool? failed,
    MedicationsFilter? filter,
    bool? busy,
  }) => MedicationsState(
    items: items ?? this.items,
    options: options ?? this.options,
    loading: loading ?? this.loading,
    failed: failed ?? this.failed,
    filter: filter ?? this.filter,
    busy: busy ?? this.busy,
  );
}

/// The Medications tab of one patient (spec 4.4).
class MedicationsCubit extends Cubit<MedicationsState> {
  MedicationsCubit(
    this._api,
    this.patientId, {
    void Function(String event, Map<String, Object> props)? track,
  }) : _track = track ?? ((_, _) {}),
       super(const MedicationsState());

  final MedicationsApi _api;
  final String patientId;
  final void Function(String event, Map<String, Object> props) _track;

  Future<void> load() async {
    emit(state.copyWith(loading: true, failed: false));
    // The lists are a helper: the tab opens without them.
    final options = _api.options().catchError(
      (Object _) => MedicationOptions.empty,
    );
    try {
      final items = await _api.medications(patientId);
      final opts = await options;
      if (isClosed) return;
      emit(state.copyWith(items: items, options: opts, loading: false));
    } catch (_) {
      if (!isClosed) emit(state.copyWith(loading: false, failed: true));
    }
  }

  void setFilter(MedicationsFilter f) => emit(state.copyWith(filter: f));

  /// Throws the API error so the sheet can show it; the list is untouched
  /// on failure.
  Future<void> add(MedicationDraft draft, {String source = 'manual'}) async {
    emit(state.copyWith(busy: true));
    try {
      final saved = await _api.add(patientId, draft);
      if (isClosed) return;
      emit(state.copyWith(items: [...state.items, ?saved], busy: false));
      _track('medication_added', {
        'setting': draft.setting.value,
        'source': source,
      });
      if (saved == null) await _reload();
    } catch (_) {
      if (!isClosed) emit(state.copyWith(busy: false));
      rethrow;
    }
  }

  /// The editor has no episode to choose, so an edit leaves it as it is.
  Future<void> edit(String id, MedicationDraft draft) =>
      _update(id, draft.toJson()..remove('patient_classification_id'));

  /// Stop with a date (default today) and a reason from the options.
  Future<void> stop(String id, DateTime date, String? reason) async {
    await _update(id, {
      'end_date':
          '${date.year.toString().padLeft(4, '0')}-'
          '${date.month.toString().padLeft(2, '0')}-'
          '${date.day.toString().padLeft(2, '0')}',
      'stop_reason': reason,
      'ongoing': false,
    });
    _track('medication_stopped', {'reason': reason ?? ''});
  }

  Future<void> delete(String id) async {
    emit(state.copyWith(busy: true));
    try {
      await _api.delete(patientId, id);
      if (isClosed) return;
      emit(
        state.copyWith(
          items: state.items.where((m) => m.id != id).toList(),
          busy: false,
        ),
      );
    } catch (_) {
      if (!isClosed) emit(state.copyWith(busy: false));
      rethrow;
    }
  }

  Future<void> _update(String id, Map<String, dynamic> body) async {
    emit(state.copyWith(busy: true));
    try {
      final saved = await _api.update(patientId, id, body);
      if (isClosed) return;
      if (saved == null) {
        emit(state.copyWith(busy: false));
        await _reload();
        return;
      }
      emit(
        state.copyWith(
          items: [for (final m in state.items) m.id == id ? saved : m],
          busy: false,
        ),
      );
    } catch (_) {
      if (!isClosed) emit(state.copyWith(busy: false));
      rethrow;
    }
  }

  Future<void> _reload() async {
    try {
      final items = await _api.medications(patientId);
      if (!isClosed) emit(state.copyWith(items: items));
    } catch (_) {
      // Keep what is shown.
    }
  }
}
