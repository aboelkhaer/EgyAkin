import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../v4_form/domain/form_models.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../domain/event_record.dart';

enum RecordsLoad { loading, ready, failed }

class EventRecordsState {
  const EventRecordsState({
    this.load = RecordsLoad.loading,
    this.records = const [],
    this.pendingDelete,
    this.saving = false,
    this.error,
    this.refused = const {},
  });

  final RecordsLoad load;

  /// Newest first; a record waiting for its Undo window is left out.
  final List<EventRecord> records;
  final EventRecord? pendingDelete;
  final bool saving;

  /// Why the last save failed: offline, failed or invalid.
  final String? error;

  /// Question id → the server's refusal (422).
  final Map<String, String> refused;

  EventRecordsState copyWith({
    RecordsLoad? load,
    List<EventRecord>? records,
    Object? pendingDelete = _keep,
    bool? saving,
    Object? error = _keep,
    Map<String, String>? refused,
  }) => EventRecordsState(
    load: load ?? this.load,
    records: records ?? this.records,
    pendingDelete: identical(pendingDelete, _keep)
        ? this.pendingDelete
        : pendingDelete as EventRecord?,
    saving: saving ?? this.saving,
    error: identical(error, _keep) ? this.error : error as String?,
    refused: refused ?? this.refused,
  );
}

const _keep = Object();

/// Records of one repeating section in one episode (spec 3.2): list, add,
/// edit (date + answers), delete with a 5 s Undo.
class EventRecordsCubit extends Cubit<EventRecordsState> {
  EventRecordsCubit({
    required this.api,
    required this.episodeId,
    required this.section,
    this.undoWindow = const Duration(seconds: 5),
    this.track,
    this.onChanged,
  }) : super(const EventRecordsState());

  final EventRecordsApi api;
  final String episodeId;
  final FormSection section;
  final Duration undoWindow;
  final void Function(String event, Map<String, Object> props)? track;

  /// After any saved change (e.g. reload the forms for completeness).
  final void Function()? onChanged;

  Timer? _deleteTimer;

  static List<EventRecord> _sorted(Iterable<EventRecord> list) {
    final out = [...list];
    out.sort((a, b) {
      final da = a.occurredAt, db = b.occurredAt;
      if (da == null || db == null) return b.sort.compareTo(a.sort);
      return db.compareTo(da);
    });
    return out;
  }

  Future<void> load() async {
    emit(state.copyWith(load: RecordsLoad.loading));
    try {
      final list = await api.records(episodeId, section.id);
      if (isClosed) return;
      emit(state.copyWith(load: RecordsLoad.ready, records: _sorted(list)));
    } catch (_) {
      if (!isClosed) emit(state.copyWith(load: RecordsLoad.failed));
    }
  }

  /// Saves a new record ([record] null) or an edited one. [answers] holds
  /// only the questions the doctor changed (null clears one). Returns true
  /// when saved.
  Future<bool> save({
    EventRecord? record,
    required DateTime occurredAt,
    required Map<String, FormAnswer?> answers,
  }) async {
    emit(state.copyWith(saving: true, error: null, refused: const {}));
    try {
      var saved = record;
      if (saved == null) {
        saved = await api.addRecord(episodeId, section.id, occurredAt);
        if (saved == null) throw StateError('no record');
      } else if (saved.occurredAt == null ||
          !_sameDay(saved.occurredAt!, occurredAt)) {
        await api.updateRecord(saved.id, occurredAt);
      }
      final items = [
        for (final e in answers.entries)
          {
            'question_id': e.key,
            'episode_id': episodeId,
            'instance_id': saved.id,
            ...switch (e.value) {
              null => {'value': null},
              final a when a.isPickedState => {'state': a.state},
              final a => {
                'value': a.value,
                if (a.other != null) 'other': a.other,
              },
            },
            'source': 'manual',
          },
      ];
      if (items.isNotEmpty) await api.saveAnswers(items);
      final merged = EventRecord(
        id: saved.id,
        occurredAt: occurredAt,
        sort: saved.sort,
        answers: {
          ...saved.answers,
          for (final e in answers.entries)
            if (e.value != null) e.key: e.value!,
        }..removeWhere((k, _) => answers.containsKey(k) && answers[k] == null),
      );
      if (isClosed) return true;
      emit(
        state.copyWith(
          saving: false,
          records: _sorted([
            for (final r in state.records)
              if (r.id != merged.id) r,
            merged,
          ]),
        ),
      );
      if (record == null) {
        track?.call('event_record_added', {
          'section': section.key ?? section.id,
        });
      }
      onChanged?.call();
      return true;
    } catch (e) {
      if (isClosed) return false;
      final failure = e is PatientApiException ? e.failure : null;
      emit(
        state.copyWith(
          saving: false,
          error: switch (failure) {
            PatientApiFailure.offline => 'offline',
            PatientApiFailure.invalid => 'invalid',
            _ => 'failed',
          },
          refused: e is PatientApiException
              ? {
                  for (final en in e.errors.entries)
                    if (en.value.isNotEmpty) en.key: en.value.first,
                }
              : const {},
        ),
      );
      return false;
    }
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// Hides the record now and deletes it after the Undo window.
  void delete(EventRecord record) {
    _commitPendingDelete();
    emit(
      state.copyWith(
        records: [
          for (final r in state.records)
            if (r.id != record.id) r,
        ],
        pendingDelete: record,
      ),
    );
    _deleteTimer = Timer(undoWindow, _commitPendingDelete);
  }

  void undoDelete() {
    final record = state.pendingDelete;
    if (record == null) return;
    _deleteTimer?.cancel();
    emit(
      state.copyWith(
        records: _sorted([...state.records, record]),
        pendingDelete: null,
      ),
    );
  }

  Future<void> _commitPendingDelete() async {
    _deleteTimer?.cancel();
    final record = state.pendingDelete;
    if (record == null) return;
    if (!isClosed) emit(state.copyWith(pendingDelete: null));
    try {
      await api.deleteRecord(record.id);
      track?.call('event_record_deleted', {});
      onChanged?.call();
    } catch (_) {
      // Not deleted on the server: show it again.
      if (!isClosed) {
        emit(state.copyWith(records: _sorted([...state.records, record])));
      }
    }
  }

  @override
  Future<void> close() async {
    // Leaving the screen within the Undo window still deletes.
    if (state.pendingDelete != null) await _commitPendingDelete();
    return super.close();
  }
}
