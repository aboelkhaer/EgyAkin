import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/network/page_reads.dart';
import '../../../app/services/kept_form.dart';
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
    this.timed = const {},
    this.skipped = const {},
    this.medications = const {},
    this.stopDates = const {},
    this.applying = false,
    this.problem = AiReviewProblem.none,
    this.notSaved = const [],
    this.problemMessage,
  });

  final AiReviewPhase phase;
  final AiDraft? draft;

  /// Item ids the doctor accepted. For a conflict: take the new value.
  final Set<String> accepted;
  final Map<String, AiEdit> edited;

  /// Dates picked for "needs date" readings.
  final Map<String, DateTime> dates;

  /// Those of [dates] whose hour was given too.
  final Set<String> timed;

  /// "Needs date" readings the doctor left out for good.
  final Set<String> skipped;
  final Set<String> medications;

  /// The day a stopped medicine ended, given by the doctor.
  final Map<String, DateTime> stopDates;
  final bool applying;
  final AiReviewProblem problem;

  /// The server's own words about [problem].
  final String? problemMessage;

  /// Accepted items the server did not write.
  final List<AiNotSaved> notSaved;

  /// Values and medicines nobody accepted or left out: Apply loses them
  /// unless they are kept.
  int get restCount {
    final d = draft;
    if (d == null) return 0;
    return d.items
            .where((i) => i.state != AiItemState.duplicate)
            .where((i) => !accepted.contains(i.id) && !skipped.contains(i.id))
            .length +
        d.medications.where((m) => !medications.contains(m.id)).length;
  }

  int get acceptedCount => accepted.length + medications.length;

  /// The server would refuse it as it stands, and the doctor has not typed
  /// the right value yet.
  bool needsCorrection(AiDraftItem item) =>
      item.mustCorrect && !edited.containsKey(item.id);

  /// Still to be looked at by the doctor: a doubt nobody answered.
  bool isDoubt(AiDraftItem item) =>
      item.doubtful && !edited.containsKey(item.id);

  /// What "Accept all that need no check" would still tick.
  Set<String> get clean => {
    for (final i in draft?.items ?? const <AiDraftItem>[])
      if (!accepted.contains(i.id) && _isClean(i)) i.id,
  };

  /// The same for the medicines: those not stopped and not in the list.
  Set<String> get cleanMedications => {
    for (final m in draft?.medications ?? const <AiDraftMedication>[])
      if (!medications.contains(m.id) && !m.stopped && m.listed == null) m.id,
  };

  bool _isClean(AiDraftItem i) =>
      !isDoubt(i) &&
      switch (i.state) {
        AiItemState.filled => true,
        AiItemState.needsDate => dates.containsKey(i.id),
        _ => false,
      };

  /// The photos and files can stay on the patient with no value accepted.
  bool get canApply =>
      acceptedCount > 0 || (draft?.keptFiles.isNotEmpty ?? false);

  AiReviewState copyWith({
    AiReviewPhase? phase,
    AiDraft? draft,
    Set<String>? accepted,
    Map<String, AiEdit>? edited,
    Map<String, DateTime>? dates,
    Set<String>? timed,
    Set<String>? skipped,
    Set<String>? medications,
    Map<String, DateTime>? stopDates,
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
    timed: timed ?? this.timed,
    skipped: skipped ?? this.skipped,
    medications: medications ?? this.medications,
    stopDates: stopDates ?? this.stopDates,
    applying: applying ?? this.applying,
    problem: problem ?? this.problem,
    // Belongs to the last problem only.
    problemMessage: problemMessage,
    notSaved: notSaved ?? this.notSaved,
  );
}

/// Review of one AI draft (spec 4.2). Nothing is written before [apply]:
/// accepting, editing and dating only change this state.
class AiDraftReviewCubit extends Cubit<AiReviewState>
    with StopsReads<AiReviewState> {
  AiDraftReviewCubit(
    this._api,
    this.patientId, {
    PendingAiDraftStore? store,
    this.pollEvery = const Duration(seconds: 3),
    this.track = _noTrack,
    this.keepAs,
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

  /// Where the ticks and corrections of a draft wait while the review is
  /// closed; null keeps nothing.
  final KeptForm Function(String draftId)? keepAs;
  KeptForm? _kept;
  Timer? _poll;
  int _polls = 0;
  String? _requested;

  /// Asked this often at first, then seldom, then no more: a draft that
  /// sticks is not asked for as long as the page is open.
  static const _quickPolls = 60;
  static const _maxPolls = 120;

  /// Shows [draft] (just created) or loads [draftId].
  Future<void> open({AiDraft? draft, String? draftId}) async {
    if (draft != null) {
      await _store.write(patientId, draft.id);
      await _show(draft);
      return;
    }
    if (draftId == null) return;
    _requested = draftId;
    emit(state.copyWith(phase: AiReviewPhase.loading));
    await _fetch(draftId);
  }

  Future<void> _fetch(String id) async {
    try {
      final d = await reading(() => _api.draft(patientId, id));
      if (!isClosed) await _show(d);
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

  Future<void> _show(AiDraft d) async {
    _poll?.cancel();
    if (d.status == AiDraftStatus.processing) {
      if (++_polls > _maxPolls) {
        _requested = d.id;
        // No draft in it: the page then offers Try again.
        emit(const AiReviewState(phase: AiReviewPhase.failed));
        return;
      }
      emit(state.copyWith(phase: AiReviewPhase.working, draft: d));
      _poll = Timer(
        _polls > _quickPolls ? pollEvery * 5 : pollEvery,
        () => _fetch(d.id),
      );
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
    await _bringBack(d);
  }

  /// Shows [d] with what the doctor had ticked and typed before leaving it.
  Future<void> _bringBack(AiDraft d) async {
    final kept = _kept ??= keepAs?.call(d.id);
    final was = kept == null ? null : await kept.read();
    if (isClosed) return;
    final items = {for (final i in d.items) i.id};
    final medicines = {for (final m in d.medications) m.id};
    Set<String> ids(String name, Set<String> known) => {
      if (was?[name] case final List<dynamic> list)
        for (final id in list)
          if (known.contains(id)) '$id',
    };
    Map<String, T> values<T>(
      String name,
      Set<String> known,
      T? Function(Object? raw) read,
    ) => {
      if (was?[name] case final Map<dynamic, dynamic> map)
        for (final e in map.entries)
          if (known.contains(e.key)) '${e.key}': ?read(e.value),
    };
    DateTime? date(Object? raw) => DateTime.tryParse('$raw');
    emit(
      state.copyWith(
        phase: AiReviewPhase.ready,
        draft: d,
        accepted: ids('accepted', items),
        edited: values('edited', items, AiEdit.fromJson),
        dates: values('dates', items, date),
        timed: ids('timed', items),
        skipped: ids('skipped', items),
        medications: ids('medications', medicines),
        stopDates: values('stop_dates', medicines, date),
      ),
    );
  }

  @override
  void onChange(Change<AiReviewState> change) {
    super.onChange(change);
    final was = change.currentState;
    final now = change.nextState;
    if (was.phase != AiReviewPhase.ready || now.phase != AiReviewPhase.ready) {
      return;
    }
    if (now.applying || was.applying) return;
    _kept?.write(_toKeep(now));
  }

  /// Dates are written as the doctor picked them, with no time zone.
  static Map<String, dynamic> _toKeep(AiReviewState s) => {
    if (s.accepted.isNotEmpty) 'accepted': s.accepted.toList(),
    if (s.edited.isNotEmpty)
      'edited': {for (final e in s.edited.entries) e.key: e.value.toJson()},
    if (s.dates.isNotEmpty)
      'dates': {
        for (final e in s.dates.entries) e.key: e.value.toIso8601String(),
      },
    if (s.timed.isNotEmpty) 'timed': s.timed.toList(),
    if (s.skipped.isNotEmpty) 'skipped': s.skipped.toList(),
    if (s.medications.isNotEmpty) 'medications': s.medications.toList(),
    if (s.stopDates.isNotEmpty)
      'stop_dates': {
        for (final e in s.stopDates.entries) e.key: e.value.toIso8601String(),
      },
  };

  /// Retry after a failed load.
  Future<void> retry() async {
    final id = state.draft?.id ?? _requested ?? await _store.read(patientId);
    if (id == null) return;
    _polls = 0;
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
    // In another unit or outside what is possible: only the doctor's own
    // number over it is ever saved.
    if (on && state.needsCorrection(item)) return;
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
    final clean = state.clean;
    emit(
      state.copyWith(
        accepted: {
          ...state.accepted,
          for (final i in section.items)
            if (clean.contains(i.id)) i.id,
        },
      ),
    );
  }

  /// The same for every section and the medicines at once.
  void acceptAll() => emit(
    state.copyWith(
      accepted: {...state.accepted, ...state.clean},
      medications: {...state.medications, ...state.cleanMedications},
    ),
  );

  /// A conflict: true takes the value from the text, false keeps the saved.
  void chooseNew(String itemId, bool takeNew) => toggle(itemId, takeNew);

  /// The day of a reading, and its hour when [timed]. A value that still
  /// needs a correction gets its date but no tick.
  void setDate(String itemId, DateTime date, {bool timed = false}) {
    final item = _item(itemId);
    if (item == null) return;
    emit(
      state.copyWith(
        dates: {...state.dates, itemId: date},
        timed: timed
            ? {...state.timed, itemId}
            : ({...state.timed}..remove(itemId)),
        skipped: {...state.skipped}..remove(itemId),
        accepted: state.needsCorrection(item)
            ? null
            : {...state.accepted, itemId},
      ),
    );
  }

  /// "Skip" on a needs-date reading: it is not sent.
  void skipDate(String itemId) => emit(
    state.copyWith(
      dates: {...state.dates}..remove(itemId),
      timed: {...state.timed}..remove(itemId),
      skipped: {...state.skipped, itemId},
      accepted: {...state.accepted}..remove(itemId),
    ),
  );

  void undoSkip(String itemId) =>
      emit(state.copyWith(skipped: {...state.skipped}..remove(itemId)));

  /// The doctor's own value over the one that was read, typed in the
  /// question's unit; the value that was read takes the correction away.
  void edit(String itemId, Object value, {String? other}) {
    final item = _item(itemId);
    if (item == null || !item.editable) return;
    final typed = value is String ? value.trim() : value;
    if (item.isImpossible(typed)) return;
    final edit = AiEdit(typed, other: other);
    final edited = {...state.edited};
    if (edit.text.isEmpty ||
        edit.text == item.display ||
        edit.text == '${item.value}') {
      edited.remove(itemId);
    } else {
      edited[itemId] = edit;
    }
    final next = state.copyWith(edited: edited);
    // Typing the same number back does not make a refused value right, and
    // an undated reading still needs its day.
    final ok =
        !next.needsCorrection(item) &&
        (item.state != AiItemState.needsDate ||
            state.dates.containsKey(itemId));
    emit(
      next.copyWith(
        accepted: ok
            ? {...state.accepted, itemId}
            : ({...state.accepted}..remove(itemId)),
      ),
    );
  }

  /// Back to the value that was read.
  void restore(String itemId) {
    final item = _item(itemId);
    if (item == null) return;
    final next = state.copyWith(edited: {...state.edited}..remove(itemId));
    emit(
      next.needsCorrection(item)
          ? next.copyWith(accepted: {...state.accepted}..remove(itemId))
          : next,
    );
  }

  /// When a medicine that the text only calls stopped was stopped; null is
  /// "date unknown" again.
  void setStopDate(String id, DateTime? date) {
    final next = {...state.stopDates};
    date == null ? next.remove(id) : next[id] = date;
    emit(
      state.copyWith(
        stopDates: next,
        medications: date == null ? null : {...state.medications, id},
      ),
    );
  }

  void toggleMedication(String id, bool on) {
    final next = {...state.medications};
    on ? next.add(id) : next.remove(id);
    emit(state.copyWith(medications: next));
  }

  /// Writes what was accepted; false when it failed (nothing changed). With
  /// [keepRest] the draft stays with the values that were not accepted.
  Future<bool> apply({bool keepRest = false}) async {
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
      timed: state.timed.intersection(accepted),
      medications: state.medications,
      stopDates: {
        for (final e in state.stopDates.entries)
          if (state.medications.contains(e.key)) e.key: e.value,
      },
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
      keepRest: keepRest && state.restCount > 0,
    );
    try {
      final result = await _apply(d.id, decision);
      final notSaved = result.notSaved(d, decision);
      if (decision.keepRest) {
        final rest = state.copyWith(accepted: const {}, medications: const {});
        _kept?.write(_toKeep(rest));
        await _kept?.flush();
      } else {
        await _store.clear(patientId);
        await _kept?.remove();
      }
      final conflicts = d.items
          .where((i) => i.state == AiItemState.conflict)
          .where((i) => accepted.contains(i.id))
          .length;
      track('ai_draft_applied', {
        'accepted': decision.accepted.length + decision.medications.length,
        'edited': decision.edited.length,
        'conflicts_taken': conflicts,
        if (notSaved.isNotEmpty) 'not_saved': notSaved.length,
        if (decision.keepRest) 'kept': state.restCount,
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
      _mayBeApplied |= switch (e.failure) {
        PatientApiFailure.offline || PatientApiFailure.failed => true,
        _ => false,
      };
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

  /// An Apply went out and its answer never came.
  bool _mayBeApplied = false;

  /// A draft that is closed after a lost answer was applied by the first
  /// press: what that one wrote is read from the draft.
  Future<AiApplyResult> _apply(String draftId, AiDraftDecision decision) async {
    try {
      return await _api.apply(patientId, draftId, decision);
    } on PatientApiException catch (e) {
      if (!_mayBeApplied || e.failure != PatientApiFailure.duplicate) rethrow;
      final AiDraft draft;
      try {
        draft = await _api.draft(patientId, draftId);
      } catch (_) {
        throw e;
      }
      if (draft.status != AiDraftStatus.applied) rethrow;
      return draft.applied;
    }
  }

  /// Drops the draft; the server copy is discarded when it can be.
  Future<void> discard() async {
    final d = state.draft;
    _poll?.cancel();
    await _store.clear(patientId);
    await _kept?.remove();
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
    unawaited(_kept?.flush());
    return super.close();
  }
}
