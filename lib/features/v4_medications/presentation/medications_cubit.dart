import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/network/page_reads.dart';
import '../../v4_completeness/domain/completeness.dart' show ReviewWarning;
import '../data/medications_api.dart';
import '../domain/medication_models.dart';

enum MedicationsFilter { all, active, stopped }

class MedicationsState {
  const MedicationsState({
    this.items = const [],
    this.removed = const [],
    this.canRemove = false,
    this.dischargeClosed = false,
    this.options = MedicationOptions.empty,
    this.loading = true,
    this.failed = false,
    this.filter = MedicationsFilter.all,
    this.busy = false,
    this.alerts = const [],
  });

  final List<Medication> items;

  /// Taken off as added by mistake, newest first.
  final List<RemovedMedicine> removed;

  /// This doctor may take one off.
  final bool canRemove;

  /// Nothing can be added to the discharge list.
  final bool dischargeClosed;
  final MedicationOptions options;
  final bool loading;
  final bool failed;
  final MedicationsFilter filter;

  /// A save, stop or delete is on its way.
  final bool busy;

  /// What the rules say about medicines of the list, worst first.
  final List<ReviewWarning> alerts;

  /// The ones that name the medicine [m].
  List<ReviewWarning> alertsOf(Medication m) => [
    for (final a in alerts)
      if (a.medicineIds.contains(int.tryParse(m.id))) a,
  ];

  /// The discharge medicines in use, whatever the filter shows: what a
  /// template is made of.
  List<Medication> get activeDischarge => activeIn(MedicationSetting.discharge);

  List<Medication> activeIn(MedicationSetting setting) => [
    for (final m in items)
      if (m.setting == setting && m.isActive) m,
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
  int get stoppedCount => items.length - activeCount;

  MedicationsState copyWith({
    List<Medication>? items,
    List<RemovedMedicine>? removed,
    bool? canRemove,
    bool? dischargeClosed,
    MedicationOptions? options,
    bool? loading,
    bool? failed,
    MedicationsFilter? filter,
    bool? busy,
    List<ReviewWarning>? alerts,
  }) => MedicationsState(
    items: items ?? this.items,
    removed: removed ?? this.removed,
    canRemove: canRemove ?? this.canRemove,
    dischargeClosed: dischargeClosed ?? this.dischargeClosed,
    options: options ?? this.options,
    loading: loading ?? this.loading,
    failed: failed ?? this.failed,
    filter: filter ?? this.filter,
    busy: busy ?? this.busy,
    alerts: alerts ?? this.alerts,
  );
}

/// The Medications tab of one patient (spec 4.4).
class MedicationsCubit extends Cubit<MedicationsState>
    with StopsReads<MedicationsState> {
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
    final options = reading(_api.options).catchError(
      (Object _) => MedicationOptions.empty,
    );
    try {
      final list = await reading(() => _api.medications(patientId));
      final opts = await options;
      if (isClosed) return;
      emit(_with(list).copyWith(options: opts, loading: false));
    } catch (_) {
      if (!isClosed) emit(state.copyWith(loading: false, failed: true));
    }
  }

  MedicationsState _with(MedicationList list) => state.copyWith(
    items: list.items,
    removed: list.removed,
    canRemove: list.canRemove,
    dischargeClosed: list.dischargeClosed,
    alerts: list.alerts,
  );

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
      saved == null ? await _reload() : unawaited(_readAlerts());
    } catch (_) {
      if (!isClosed) emit(state.copyWith(busy: false));
      rethrow;
    }
  }

  /// The editor has no episode to choose, so an edit leaves it as it is.
  Future<void> edit(String id, MedicationDraft draft) =>
      _update(id, draft.toJson()..remove('patient_classification_id'));

  /// Stop with a date (default today) and a reason from the options.
  /// A null [date] is one that nobody knows.
  Future<void> stop(String id, DateTime? date, String? reason) async {
    await _update(id, {
      if (date == null) ...{
        'end_date': null,
        'stopped_undated': true,
      } else
        'end_date':
            '${date.year.toString().padLeft(4, '0')}-'
            '${date.month.toString().padLeft(2, '0')}-'
            '${date.day.toString().padLeft(2, '0')}',
      'stop_reason': reason,
      'ongoing': false,
    });
    _track('medication_stopped', {'reason': reason ?? ''});
  }

  /// Takes off a medicine added by mistake, then reads the list again for its
  /// trace. Throws the API error.
  Future<void> delete(String id) async {
    emit(state.copyWith(busy: true));
    try {
      await _api.delete(patientId, id);
      _track('medication_removed', const {});
      if (isClosed) return;
      emit(
        state.copyWith(
          items: state.items.where((m) => m.id != id).toList(),
          busy: false,
        ),
      );
      await _reload();
    } catch (_) {
      if (!isClosed) emit(state.copyWith(busy: false));
      rethrow;
    }
  }

  /// Copies [medicines] into the list [to]. Throws the API error.
  Future<CopiedMedicines> copy(
    List<Medication> medicines,
    MedicationSetting to,
  ) async {
    emit(state.copyWith(busy: true));
    try {
      final copied = await _api.copy(patientId, [
        for (final m in medicines) m.id,
      ], to);
      if (!isClosed) {
        emit(
          state.copyWith(items: [...state.items, ...copied.added], busy: false),
        );
      }
      if (copied.added.isNotEmpty) {
        _track('medication_copied', {
          'setting': to.value,
          'count': copied.added.length,
        });
        unawaited(_readAlerts());
      }
      return copied;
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
      unawaited(_readAlerts());
    } catch (_) {
      if (!isClosed) emit(state.copyWith(busy: false));
      rethrow;
    }
  }

  /// The alerts after a change; the medicines on the screen stay as they are.
  Future<void> _readAlerts() async {
    try {
      final list = await _api.medications(patientId);
      if (!isClosed) emit(state.copyWith(alerts: list.alerts));
    } catch (_) {
      // Keep what is shown.
    }
  }

  Future<void> _reload() async {
    try {
      final list = await _api.medications(patientId);
      if (!isClosed) emit(_with(list));
    } catch (_) {
      // Keep what is shown.
    }
  }
}
