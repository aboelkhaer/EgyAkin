import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../v4_patient_api/patient_api_exception.dart';
import '../data/ai_draft_api.dart';
import '../data/pending_ai_draft.dart';
import '../domain/ai_draft.dart';

typedef AiTrack = void Function(String event, Map<String, Object> props);

void _noTrack(String event, Map<String, Object> props) {}

enum AiReviewPhase {
  loading,
  working,
  ready,
  expired,
  failed,
  applied,

  /// Applied, but the server left out some accepted items
  /// ([AiReviewState.notSaved]).
  partlyApplied,
  discarded,
}

enum AiReviewProblem { none, applyFailed }

class AiReviewState {
  const AiReviewState({
    this.phase = AiReviewPhase.loading,
    this.draft,
    this.accepted = const {},
    this.edited = const {},
    this.dates = const {},
    this.medications = const {},
    this.applying = false,
    this.problem = AiReviewProblem.none,
    this.notSaved = const [],
    this.problemMessage,
  });

  final AiReviewPhase phase;
  final AiDraft? draft;

  /// Item ids the doctor accepted. For a conflict: take the new value.
  final Set<String> accepted;
  final Map<String, String> edited;

  /// Dates picked for "needs date" readings.
  final Map<String, DateTime> dates;
  final Set<String> medications;
  final bool applying;
  final AiReviewProblem problem;

  /// The server's own words about [problem].
  final String? problemMessage;

  /// Accepted items the server did not write.
  final List<AiNotSaved> notSaved;

  int get acceptedCount => accepted.length + medications.length;

  /// The photos and files can stay on the patient with no value accepted.
  bool get canApply =>
      acceptedCount > 0 || (draft?.keptFiles.isNotEmpty ?? false);

  AiReviewState copyWith({
    AiReviewPhase? phase,
    AiDraft? draft,
    Set<String>? accepted,
    Map<String, String>? edited,
    Map<String, DateTime>? dates,
    Set<String>? medications,
    bool? applying,
    AiReviewProblem? problem,
    String? problemMessage,
    List<AiNotSaved>? notSaved,
  }) => AiReviewState(
    phase: phase ?? this.phase,
    draft: draft ?? this.draft,
    accepted: accepted ?? this.accepted,
    edited: edited ?? this.edited,
    dates: dates ?? this.dates,
    medications: medications ?? this.medications,
    applying: applying ?? this.applying,
    problem: problem ?? this.problem,
    // Belongs to the last problem only.
    problemMessage: problemMessage,
    notSaved: notSaved ?? this.notSaved,
  );
}

/// Review of one AI draft (spec 4.2). Nothing is written before [apply]:
/// accepting, editing and dating only change this state.
class AiDraftReviewCubit extends Cubit<AiReviewState> {
  AiDraftReviewCubit(
    this._api,
    this.patientId, {
    PendingAiDraftStore? store,
    this.pollEvery = const Duration(seconds: 3),
    this.track = _noTrack,
    DateTime Function()? now,
  }) : _store = store ?? MemoryPendingAiDraftStore(),
       _now = now ?? DateTime.now,
       super(const AiReviewState());

  final AiDraftApi _api;
  final String patientId;
  final PendingAiDraftStore _store;
  final Duration pollEvery;
  final AiTrack track;
  final DateTime Function() _now;
  Timer? _poll;
  String? _requested;

  /// Shows [draft] (just created) or loads [draftId].
  Future<void> open({AiDraft? draft, String? draftId}) async {
    if (draft != null) {
      await _store.write(patientId, draft.id);
      _show(draft);
      return;
    }
    if (draftId == null) return;
    _requested = draftId;
    emit(state.copyWith(phase: AiReviewPhase.loading));
    await _fetch(draftId);
  }

  Future<void> _fetch(String id) async {
    try {
      final d = await _api.draft(patientId, id);
      if (!isClosed) _show(d);
    } on PatientApiException catch (e) {
      if (isClosed) return;
      if (e.failure == PatientApiFailure.notFound) {
        await _store.clear(patientId);
        if (!isClosed) emit(state.copyWith(phase: AiReviewPhase.expired));
      } else {
        emit(state.copyWith(phase: AiReviewPhase.failed));
      }
    } catch (_) {
      if (!isClosed) emit(state.copyWith(phase: AiReviewPhase.failed));
    }
  }

  void _show(AiDraft d) {
    _poll?.cancel();
    if (d.status == AiDraftStatus.processing) {
      emit(state.copyWith(phase: AiReviewPhase.working, draft: d));
      _poll = Timer(pollEvery, () => _fetch(d.id));
      return;
    }
    if (d.status == AiDraftStatus.failed) {
      unawaited(_store.clear(patientId));
      emit(state.copyWith(phase: AiReviewPhase.failed, draft: d));
      return;
    }
    if (d.status.isFinal || d.expiredAt(_now())) {
      unawaited(_store.clear(patientId));
      emit(state.copyWith(phase: AiReviewPhase.expired, draft: d));
      return;
    }
    // Nothing in it to come back for: the file stops asking for a review.
    if (d.isEmpty && d.keptFiles.isEmpty) unawaited(_store.clear(patientId));
    emit(state.copyWith(phase: AiReviewPhase.ready, draft: d));
  }

  /// Retry after a failed load.
  Future<void> retry() async {
    final id = state.draft?.id ?? _requested ?? await _store.read(patientId);
    if (id == null) return;
    emit(state.copyWith(phase: AiReviewPhase.loading));
    await _fetch(id);
  }

  AiDraftItem? _item(String id) {
    for (final i in state.draft?.items ?? const <AiDraftItem>[]) {
      if (i.id == id) return i;
    }
    return null;
  }

  /// Accept or leave one item. A "needs date" item is accepted only with a
  /// date; a duplicate never.
  void toggle(String itemId, bool on) {
    final item = _item(itemId);
    if (item == null || item.state == AiItemState.duplicate) return;
    if (on &&
        item.state == AiItemState.needsDate &&
        !state.dates.containsKey(itemId)) {
      return;
    }
    // A value in another unit is never saved as it stands: only the
    // doctor's own number over it is.
    if (on && item.wrongUnit && !state.edited.containsKey(itemId)) return;
    final next = {...state.accepted};
    on ? next.add(itemId) : next.remove(itemId);
    emit(state.copyWith(accepted: next));
  }

  /// "Accept section": every filled field and dated reading. Conflicts stay
  /// on the saved value unless picked one by one, and so does a value the
  /// server doubts (out of range, far from the nearby readings, a date or a
  /// unit to check): the doctor ticks each of those after looking at it.
  void acceptSection(String sectionId) {
    final section = state.draft?.sections
        .where((s) => s.id == sectionId)
        .firstOrNull;
    if (section == null) return;
    final next = {...state.accepted};
    for (final i in section.items) {
      final ok =
          !i.doubtful &&
          switch (i.state) {
            AiItemState.filled => true,
            AiItemState.needsDate => state.dates.containsKey(i.id),
            _ => false,
          };
      if (ok) next.add(i.id);
    }
    emit(state.copyWith(accepted: next));
  }

  /// A conflict: true takes the value from the text, false keeps the saved.
  void chooseNew(String itemId, bool takeNew) => toggle(itemId, takeNew);

  void setDate(String itemId, DateTime date) => emit(
    state.copyWith(
      dates: {...state.dates, itemId: date},
      accepted: {...state.accepted, itemId},
    ),
  );

  /// "Skip" on a needs-date reading: it is not sent.
  void skipDate(String itemId) => emit(
    state.copyWith(
      dates: {...state.dates}..remove(itemId),
      accepted: {...state.accepted}..remove(itemId),
    ),
  );

  void edit(String itemId, String value) {
    final item = _item(itemId);
    if (item == null || !item.editable) return;
    final v = value.trim();
    final edited = {...state.edited};
    if (v.isEmpty || v == item.display || v == '${item.value}') {
      edited.remove(itemId);
    } else {
      edited[itemId] = v;
    }
    // Typing the same number back does not make a wrong-unit value right.
    final accepted = item.wrongUnit && !edited.containsKey(itemId)
        ? ({...state.accepted}..remove(itemId))
        : {...state.accepted, itemId};
    emit(state.copyWith(edited: edited, accepted: accepted));
  }

  void toggleMedication(String id, bool on) {
    final next = {...state.medications};
    on ? next.add(id) : next.remove(id);
    emit(state.copyWith(medications: next));
  }

  /// Writes what was accepted; false when it failed (nothing changed).
  Future<bool> apply() async {
    final d = state.draft;
    if (d == null || state.applying || !state.canApply) return false;
    emit(state.copyWith(applying: true, problem: AiReviewProblem.none));
    final accepted = {...state.accepted};
    final decision = AiDraftDecision(
      accepted: accepted,
      edited: {
        for (final e in state.edited.entries)
          if (accepted.contains(e.key)) e.key: e.value,
      },
      dates: {
        for (final e in state.dates.entries)
          if (accepted.contains(e.key)) e.key: e.value,
      },
      medications: state.medications,
      // The text says it was stopped and it is in the list: stop that one.
      stopListed: {
        for (final m in d.medications)
          if (m.stopped && m.listed != null && state.medications.contains(m.id))
            m.id,
      },
      // A conflict the doctor accepted takes the new value.
      replace: {
        for (final i in d.items)
          if (i.state == AiItemState.conflict && accepted.contains(i.id)) i.id,
      },
      // The files were sent to be kept (save_files); keep them all.
      files: d.keptFiles,
    );
    try {
      final result = await _api.apply(patientId, d.id, decision);
      final notSaved = result.notSaved(d, decision);
      await _store.clear(patientId);
      final conflicts = d.items
          .where((i) => i.state == AiItemState.conflict)
          .where((i) => accepted.contains(i.id))
          .length;
      track('ai_draft_applied', {
        'accepted': decision.accepted.length + decision.medications.length,
        'edited': decision.edited.length,
        'conflicts_taken': conflicts,
        if (notSaved.isNotEmpty) 'not_saved': notSaved.length,
      });
      if (!isClosed) {
        emit(
          state.copyWith(
            applying: false,
            notSaved: notSaved,
            phase: notSaved.isEmpty
                ? AiReviewPhase.applied
                : AiReviewPhase.partlyApplied,
          ),
        );
      }
      return true;
    } on PatientApiException catch (e) {
      if (isClosed) return false;
      // 404 gone, 409 draft_closed (applied, discarded or expired).
      if (e.failure == PatientApiFailure.notFound ||
          e.failure == PatientApiFailure.duplicate) {
        await _store.clear(patientId);
        if (!isClosed) {
          emit(state.copyWith(applying: false, phase: AiReviewPhase.expired));
        }
      } else {
        emit(
          state.copyWith(
            applying: false,
            problem: AiReviewProblem.applyFailed,
            problemMessage: e.failure == PatientApiFailure.invalid
                ? e.message
                : null,
          ),
        );
      }
      return false;
    } catch (_) {
      if (!isClosed) {
        emit(
          state.copyWith(applying: false, problem: AiReviewProblem.applyFailed),
        );
      }
      return false;
    }
  }

  /// Drops the draft; the server copy is discarded when it can be.
  Future<void> discard() async {
    final d = state.draft;
    _poll?.cancel();
    await _store.clear(patientId);
    if (d != null) {
      try {
        await _api.discard(patientId, d.id);
      } catch (_) {
        // Expires on its own.
      }
    }
    track('ai_draft_discarded', const {});
    if (!isClosed) emit(state.copyWith(phase: AiReviewPhase.discarded));
  }

  @override
  Future<void> close() {
    _poll?.cancel();
    return super.close();
  }
}
