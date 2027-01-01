import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/network/page_reads.dart';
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
    this.deleteFailure,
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

  /// The record whose deletion failed, so it is in [records] again.
  final ({EventRecord record, bool signedOut})? deleteFailure;

  EventRecordsState copyWith({
    RecordsLoad? load,
    List<EventRecord>? records,
    Object? pendingDelete = _keep,
    bool? saving,
    Object? error = _keep,
    Map<String, String>? refused,
    Object? deleteFailure = _keep,
  }) => EventRecordsState(
    load: load ?? this.load,
    records: records ?? this.records,
    pendingDelete: identical(pendingDelete, _keep)
        ? this.pendingDelete
        : pendingDelete as EventRecord?,
    saving: saving ?? this.saving,
    error: identical(error, _keep) ? this.error : error as String?,
    refused: refused ?? this.refused,
    deleteFailure: identical(deleteFailure, _keep)
        ? this.deleteFailure
        : deleteFailure as ({EventRecord record, bool signedOut})?,
  );
}

const _keep = Object();

/// Records of one repeating section in one episode (spec 3.2): list, add,
/// edit (date + answers), delete with a 5 s Undo.
class EventRecordsCubit extends Cubit<EventRecordsState>
    with StopsReads<EventRecordsState> {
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

  /// The record the last [save] added; set also when its answers were then
  /// not (all) saved, so trying again edits it instead of adding another.
  EventRecord? get created => _created;
  EventRecord? _created;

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
      final list = await reading(() => api.records(episodeId, section.id));
      if (isClosed) return;
      emit(state.copyWith(load: RecordsLoad.ready, records: _sorted(list)));
    } catch (_) {
      if (!isClosed) emit(state.copyWith(load: RecordsLoad.failed));
    }
  }

  /// Saves a new record ([record] null) or an edited one. [answers] holds
  /// only the questions the doctor changed (null clears one). Returns true
  /// when everything was saved; answers the server left out are [refused].
  Future<bool> save({
    EventRecord? record,
    required DateTime occurredAt,
    required Map<String, FormAnswer?> answers,
  }) async {
    emit(state.copyWith(saving: true, error: null, refused: const {}));
    _created = null;
    try {
      var saved = record;
      if (saved == null) {
        saved = await api.addRecord(episodeId, section.id, occurredAt);
        if (saved == null) throw StateError('no record');
        _created = saved;
        track?.call('event_record_added', {
          'section': section.key ?? section.id,
        });
      } else if (saved.occurredAt == null ||
          !_sameDay(saved.occurredAt!, occurredAt)) {
        await api.updateRecord(saved.id, occurredAt);
      }
      final questions = {for (final q in section.allQuestions) q.id: q};
      final items = [
        for (final e in answers.entries)
          {
            'question_id': e.key,
            'episode_id': episodeId,
            'instance_id': saved.id,
            ...FormAnswer.saveBody(questions[e.key], e.value),
            'source': 'manual',
          },
      ];
      final result = items.isEmpty
          ? const AnswersSaveResult()
          : await api.saveAnswers(items);
      final skipped = {
        for (final i in items)
          if (!result.wrote(i) &&
              // Clearing an answer that was never stored loses nothing.
              (answers[i['question_id']] != null ||
                  saved.answers.containsKey(i['question_id'])))
            '${i['question_id']}',
      };
      final merged = EventRecord(
        id: saved.id,
        occurredAt: occurredAt,
        sort: saved.sort,
        answers: {
          ...saved.answers,
          for (final e in answers.entries)
            if (e.value != null && !skipped.contains(e.key)) e.key: e.value!,
        }..removeWhere(
            (k, _) =>
                answers.containsKey(k) &&
                answers[k] == null &&
                !skipped.contains(k),
          ),
      );
      if (_created != null) _created = merged;
      if (isClosed) return true;
      emit(
        state.copyWith(
          saving: false,
          error: skipped.isEmpty ? null : 'invalid',
          refused: {for (final id in skipped) id: answerNotSavedMessage},
          records: _sorted([
            for (final r in state.records)
              if (r.id != merged.id) r,
            merged,
          ]),
        ),
      );
      onChanged?.call();
      return skipped.isEmpty;
    } catch (e) {
      if (isClosed) return false;
      final failure = e is PatientApiException ? e.failure : null;
      final added = _created;
      emit(
        state.copyWith(
          saving: false,
          // The record is on the server even when its answers failed.
          records: added == null
              ? null
              : _sorted([
                  for (final r in state.records)
                    if (r.id != added.id) r,
                  added,
                ]),
          error: switch (failure) {
            PatientApiFailure.offline => 'offline',
            PatientApiFailure.signedOut => 'signedOut',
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
        deleteFailure: null,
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
    } catch (e) {
      final failure = e is PatientApiException ? e.failure : null;
      // Gone already, for example when the answer to an earlier try was lost.
      if (failure == PatientApiFailure.notFound) {
        onChanged?.call();
        return;
      }
      if (isClosed) return;
      // Not deleted on the server: show it again and say so.
      emit(
        state.copyWith(
          records: _sorted([
            for (final r in state.records)
              if (r.id != record.id) r,
            record,
          ]),
          deleteFailure: (
            record: record,
            signedOut: failure == PatientApiFailure.signedOut,
          ),
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    // Leaving the screen within the Undo window still deletes.
    if (state.pendingDelete != null) await _commitPendingDelete();
    return super.close();
  }
}
