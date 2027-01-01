import 'dart:async';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart' show BuildContext, ValueNotifier;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/network/page_reads.dart';
import '../../v4_events/domain/event_record.dart';
import '../../v4_files/presentation/report_files_controller.dart';
import '../../v4_lookup/dictionary_lookup.dart' show rememberDictionaryItem;
import '../../v4_patient_api/patient_api_exception.dart';
import '../../v4_patient_api/patient_api_models.dart'
    show DictionaryItem, Observation, PatientCard;
import '../../v4_research/data/my_research_api.dart' show AnswerRevision;
import '../../v4_labs/domain/readings_api.dart';
import '../domain/form_models.dart';
import '../domain/form_status.dart';
import '../domain/reading_moment.dart';

/// One episode card on the Data tab.
class DataEpisode {
  const DataEpisode({
    required this.id,
    required this.name,
    this.isOpen = true,
    this.percent,
    this.classificationKey,
    this.canRequestReopen = false,
    this.reopenRequestedAt,
  });

  final String id;
  final String name;
  final bool isOpen;

  /// How complete its data is, 0 to 100; null when the server did not say.
  final int? percent;
  final String? classificationKey;

  /// After the final submit: the doctor may ask the administrator to open it
  /// again, or already did.
  final bool canRequestReopen;
  final DateTime? reopenRequestedAt;
}

enum DataFilter { all, missing, toConfirm, aiFilled }

sealed class EpisodeFormLoad {
  const EpisodeFormLoad();
}

class EpisodeFormLoading extends EpisodeFormLoad {
  const EpisodeFormLoading();
}

class EpisodeFormReady extends EpisodeFormLoad {
  const EpisodeFormReady(this.form);
  final PatientForm form;
}

class EpisodeFormFailed extends EpisodeFormLoad {
  const EpisodeFormFailed([this.refusal]);

  /// Null when the form only did not load.
  final PatientRefusal? refusal;
}

/// A server line under one field: a soft range warning (value kept) or a
/// refusal (value not saved).
class FieldMessage {
  const FieldMessage(
    this.text, {
    this.refused = false,
    this.saveFirst,
    this.changed = false,
  });

  final String text;
  final bool refused;

  /// The section whose unsaved answer shows this question: the server left
  /// this one out because it has not seen that answer yet.
  final FormSection? saveFirst;

  /// The stored answer is someone else's newer one: the doctor chooses.
  final bool changed;
}

enum SectionSaveError {
  offline,
  signedOut,
  failed,
  invalid,
  locked,

  /// 403 that is not the lock: a blocked account, or the right to the case
  /// ended. The server says which, see [DataTabState.refusals].
  refused,

  /// 409: the national ID belongs to another file, see
  /// [DataTabState.otherFiles].
  duplicate,

  /// 429: too many tries in a short time.
  throttled,

  /// 404: the file or this registry was deleted.
  gone,
}

class DataTabState {
  const DataTabState({
    this.episodes = const [],
    this.forms = const {},
    this.drafts = const {},
    this.filter = DataFilter.all,
    this.query = '',
    this.saving = const {},
    this.messages = const {},
    this.saveErrors = const {},
    this.refusals = const {},
    this.otherFiles = const {},
    this.patientEpisodeId,
    this.focusEpisodeId,
  });

  /// Open episodes first, then submitted ones.
  final List<DataEpisode> episodes;
  final Map<String, EpisodeFormLoad> forms;

  /// Episode id → question id → edited answer (null = cleared).
  final Map<String, Map<String, FormAnswer?>> drafts;
  final DataFilter filter;
  final String query;

  /// `episodeId:sectionId` of sections being saved.
  final Set<String> saving;

  /// Episode id → question id → line under the field.
  final Map<String, Map<String, FieldMessage>> messages;

  /// `episodeId:sectionId` → why the last save failed.
  final Map<String, SectionSaveError> saveErrors;

  /// Same key → the server's words for a [SectionSaveError.refused].
  final Map<String, String> refusals;

  /// Same key → the file that has the national ID of a
  /// [SectionSaveError.duplicate] already.
  final Map<String, PatientCard> otherFiles;

  static String sectionKey(String episodeId, String sectionId) =>
      '$episodeId:$sectionId';

  PatientForm? formOf(String episodeId) => switch (forms[episodeId]) {
    EpisodeFormReady(:final form) => form,
    _ => null,
  };

  /// The registry the doctor came for: its card is opened and scrolled to.
  final String? focusEpisodeId;

  /// Whose form keeps showing the patient-level sections after the episodes
  /// changed, so edits in them stay in place.
  final String? patientEpisodeId;

  /// Patient-level sections are read once, from the first loaded form.
  String? get patientLevelEpisodeId {
    final kept = patientEpisodeId;
    if (kept != null && formOf(kept) != null) return kept;
    for (final e in episodes) {
      if (formOf(e.id) != null) return e.id;
    }
    return null;
  }

  bool get isLoading =>
      episodes.isNotEmpty &&
      episodes.every((e) => forms[e.id] is EpisodeFormLoading);

  bool get allFailed =>
      episodes.isNotEmpty &&
      episodes.every((e) => forms[e.id] is EpisodeFormFailed);

  /// Why no form can be read any more, e.g. the doctor was taken off the
  /// case while its file was open.
  PatientRefusal? get refusal => allFailed
      ? (forms[episodes.first.id] as EpisodeFormFailed).refusal
      : null;

  DataTabState copyWith({
    List<DataEpisode>? episodes,
    Map<String, EpisodeFormLoad>? forms,
    Map<String, Map<String, FormAnswer?>>? drafts,
    DataFilter? filter,
    String? query,
    Set<String>? saving,
    Map<String, Map<String, FieldMessage>>? messages,
    Map<String, SectionSaveError>? saveErrors,
    Map<String, String>? refusals,
    Map<String, PatientCard>? otherFiles,
    String? Function()? patientEpisodeId,
    String? Function()? focusEpisodeId,
  }) => DataTabState(
    episodes: episodes ?? this.episodes,
    forms: forms ?? this.forms,
    drafts: drafts ?? this.drafts,
    filter: filter ?? this.filter,
    query: query ?? this.query,
    saving: saving ?? this.saving,
    messages: messages ?? this.messages,
    saveErrors: saveErrors ?? this.saveErrors,
    refusals: refusals ?? this.refusals,
    otherFiles: otherFiles ?? this.otherFiles,
    patientEpisodeId: patientEpisodeId == null
        ? this.patientEpisodeId
        : patientEpisodeId(),
    focusEpisodeId: focusEpisodeId == null
        ? this.focusEpisodeId
        : focusEpisodeId(),
  );
}

typedef FormLoader = Future<PatientForm> Function(String episodeId);

/// `PUT v4/patients/{id}/answers` with the batch items.
typedef AnswersSaver =
    Future<AnswersSaveResult> Function(List<Map<String, dynamic>> answers);

/// `POST v4/patients/{id}/observations`: one reading, saved at once.
typedef ReadingSaver =
    Future<Observation?> Function(Map<String, dynamic> reading);

/// `POST v4/patients/{id}/observations/day`: the readings of one day, saved
/// together or not at all.
typedef DayReadingsSaver =
    Future<List<Observation>> Function(Map<String, dynamic> day);

/// The kidney diagnoses list, which the server adds codes to.
const kidneyDiagnosesCode = 'shared_kidney_diagnoses';

/// Under a field whose edit came too late: the case was submitted first.
const answerLockedMessage =
    'Your change was not saved: the case was submitted first.';

/// Draft marker for a carried answer the doctor confirmed as it is.
const carriedConfirmSource = 'carried_confirmed';

typedef DataTrack = void Function(String event, Map<String, Object> props);

/// Loads every episode's form for the Data tab (spec 2.6) and keeps the
/// doctor's edits until they are saved (save: P2-F4).
class DataTabCubit extends Cubit<DataTabState> with StopsReads<DataTabState> {
  DataTabCubit({
    required FormLoader loadForm,
    required List<DataEpisode> episodes,
    Set<String> activeClassifications = const {},
    AnswersSaver? saveAnswers,
    this.onSaved,
    DataTrack? track,
    this.canSeeIdentity = true,
    this.recordsApi,
    this.answerHistory,
    this.saveReading,
    this.saveDay,
    this.readingsApi,
    this.askReopen,
    this.openFile,
    this.reportFiles,
    Stream<bool>? online,
  }) : _loadForm = loadForm,
       _saveAnswers = saveAnswers,
       _track = track,
       _activeClassifications = activeClassifications,
       super(DataTabState(episodes: _openFirst(episodes))) {
    _online = online?.listen((back) {
      if (back) unawaited(_saveWaiting());
    }, onError: (_) {});
  }

  StreamSubscription<bool>? _online;

  /// `episodeId:sectionId` of the section the doctor is writing in; it tells
  /// itself what is not saved, so the page above need not.
  final ValueNotifier<String?> onScreen = ValueNotifier(null);

  @override
  Future<void> close() async {
    _closing = true;
    onScreen.dispose();
    await _online?.cancel();
    return super.close();
  }

  bool _closing = false;

  /// [key] is the section on screen, or no longer is.
  void sectionShown(String key, {required bool shown}) {
    if (_closing) return;
    if (shown) {
      onScreen.value = key;
    } else if (onScreen.value == key) {
      onScreen.value = null;
    }
  }

  static List<DataEpisode> _openFirst(List<DataEpisode> episodes) => [
    ...episodes.where((e) => e.isOpen),
    ...episodes.where((e) => !e.isOpen),
  ];

  final FormLoader _loadForm;
  final AnswersSaver? _saveAnswers;
  final DataTrack? _track;

  /// After a save, e.g. to refresh the file's completeness.
  final void Function(AnswersSaveResult result)? onSaved;

  bool get canSave => _saveAnswers != null;

  /// Saves one dated number with its unit; null keeps readings in the
  /// section's own save.
  final ReadingSaver? saveReading;

  /// Null hides "Add session" and the readings of one day.
  final DayReadingsSaver? saveDay;

  /// Corrects and deletes saved readings; null hides it.
  final ReadingsApi? readingsApi;

  /// A saved reading was corrected or deleted.
  Future<void> readingsChanged() async {
    onSaved?.call(const AnswersSaveResult());
    await _refreshForms();
  }

  /// Adds and removes the files of a "files" question; null only counts them.
  final ReportFilesController? reportFiles;

  /// Files were added to or removed from this question on the server.
  Future<void> reportFilesChanged(String episodeId, String questionId) async {
    if (isClosed) return;
    discard(episodeId, [questionId]);
    onSaved?.call(const AnswersSaveResult());
    await _refreshForms();
  }

  /// Asks the administrator to open a submitted episode again; null hides it.
  final void Function(BuildContext context, String episodeId)? askReopen;

  /// Opens another patient's file: the one that has the national ID already.
  final void Function(String patientId)? openFile;

  /// Whose answers these are, for the pages of single sections. The page
  /// that owns the file keeps it up to date.
  ({String name, int? age})? patient;

  DataEpisode? episodeOf(String id) =>
      state.episodes.where((e) => e.id == id).firstOrNull;

  /// An answer's changes (spec 5.3); null hides History.
  final Future<List<AnswerRevision>> Function(String questionId)? answerHistory;

  /// False for a non-owner: identity answers are masked, read-only and
  /// never sent.
  final bool canSeeIdentity;

  /// Event records of repeating sections (P3-F1); null shows them as plain
  /// questions.
  final EventRecordsApi? recordsApi;

  bool isEditable(FormQuestion q) =>
      !q.locked && (canSeeIdentity || !q.isIdentity);

  /// Keys of the patient's active classifications (`has_classification`).
  Set<String> get activeClassifications => _activeClassifications;
  Set<String> _activeClassifications;

  /// The file's episodes changed (one added, submitted, removed, a new
  /// stage): loads the new ones, reads the others again, drops the removed
  /// ones. Edits stay. Nothing happens when nothing changed.
  Future<void> updateEpisodes(
    List<DataEpisode> episodes, {
    required Set<String> activeClassifications,
  }) async {
    final next = _openFirst(episodes);
    String signature(List<DataEpisode> list) => [
      for (final e in list)
        '${e.id}|${e.name}|${e.isOpen}|${e.classificationKey}'
            '|${e.canRequestReopen}|${e.reopenRequestedAt}',
    ].join('\n');
    final sameKeys =
        activeClassifications.length == _activeClassifications.length &&
        activeClassifications.containsAll(_activeClassifications);
    if (sameKeys && signature(next) == signature(state.episodes)) {
      // Only how complete they are: the forms stay as they are.
      if (!listEquals(
        [for (final e in next) e.percent],
        [for (final e in state.episodes) e.percent],
      )) {
        emit(state.copyWith(episodes: next));
      }
      return;
    }
    _activeClassifications = activeClassifications;

    final ids = {for (final e in next) e.id};
    final added = ids.where((id) => !state.forms.containsKey(id)).toList();
    final drafts = {
      for (final d in state.drafts.entries)
        if (ids.contains(d.key)) d.key: d.value,
    };
    // Patient-level edits belong to the patient, not to the episode whose
    // form showed them.
    var owner = state.patientLevelEpisodeId;
    if (owner != null && !ids.contains(owner)) {
      final patientLevel = {
        for (final s in state.formOf(owner)!.sections)
          if (s.isPatientLevel)
            for (final q in s.allQuestions) q.id,
      };
      final moved = {...?state.drafts[owner]}
        ..removeWhere((id, _) => !patientLevel.contains(id));
      owner =
          next.where((e) => state.formOf(e.id) != null).firstOrNull?.id ??
          next.firstOrNull?.id;
      if (owner != null && moved.isNotEmpty) {
        // With the stored answers they were typed over.
        final seen = _seen[state.patientLevelEpisodeId];
        for (final id in moved.keys) {
          if (drafts[owner]?.containsKey(id) ?? false) continue;
          if (seen != null && seen.containsKey(id)) {
            (_seen[owner] ??= {})[id] = seen[id];
          } else {
            _seen[owner]?.remove(id);
          }
        }
        drafts[owner] = {...moved, ...?drafts[owner]};
      }
    }
    _seen.removeWhere((id, _) => !ids.contains(id));
    emit(
      state.copyWith(
        episodes: next,
        forms: {
          for (final f in state.forms.entries)
            if (ids.contains(f.key)) f.key: f.value,
          for (final id in added) id: const EpisodeFormLoading(),
        },
        drafts: drafts,
        messages: {
          for (final m in state.messages.entries)
            if (ids.contains(m.key)) m.key: m.value,
        },
        patientEpisodeId: () => owner,
      ),
    );
    await Future.wait([_refreshForms(), ...added.map(_loadOne)]);
  }

  Future<void> load() async {
    emit(
      state.copyWith(
        forms: {
          for (final e in state.episodes) e.id: const EpisodeFormLoading(),
        },
      ),
    );
    await Future.wait(state.episodes.map((e) => _loadOne(e.id)));
  }

  Future<void> retry(String episodeId) async {
    emit(
      state.copyWith(
        forms: {...state.forms, episodeId: const EpisodeFormLoading()},
      ),
    );
    await _loadOne(episodeId);
  }

  /// Forms are asked for in turns: an answer that comes after a newer one of
  /// the same episode is out of date and is not shown.
  int _formTurn = 0;
  final Map<String, int> _formShown = {};

  Future<void> _loadOne(String episodeId) async {
    final turn = ++_formTurn;
    EpisodeFormLoad result;
    try {
      result = EpisodeFormReady(await reading(() => _loadForm(episodeId)));
    } catch (e) {
      result = EpisodeFormFailed(PatientRefusal.of(e));
    }
    // Closed, or the episode was removed meanwhile.
    if (isClosed || !state.episodes.any((e) => e.id == episodeId)) return;
    if (turn < (_formShown[episodeId] ?? 0)) return;
    if (result is EpisodeFormReady) _formShown[episodeId] = turn;
    emit(state.copyWith(forms: {...state.forms, episodeId: result}));
  }

  void setFilter(DataFilter filter) => emit(state.copyWith(filter: filter));

  /// Shows one registry's card, with [filter]; a search would hide it.
  void showEpisode(String id, {DataFilter filter = DataFilter.all}) => emit(
    state.copyWith(filter: filter, query: '', focusEpisodeId: () => id),
  );

  void episodeShown() => emit(state.copyWith(focusEpisodeId: () => null));

  void setQuery(String query) => emit(state.copyWith(query: query));

  /// Episode → question → when the stored answer was saved that the doctor
  /// saw when the edit began (null: there was none). An edit without an entry
  /// is saved whatever is stored.
  final Map<String, Map<String, DateTime?>> _seen = {};

  /// Questions whose stored answer the loaded form does not know, because it
  /// could not be read again after they were saved.
  final Set<String> _unread = {};

  ({DateTime? at})? seenOf(String episodeId, String questionId) {
    final seen = _seen[episodeId];
    return seen == null || !seen.containsKey(questionId)
        ? null
        : (at: seen[questionId]);
  }

  /// Edits kept from an earlier visit were typed over these answers.
  void setSeen(String episodeId, Map<String, DateTime?> seen) =>
      (_seen[episodeId] ??= {}).addAll(seen);

  void _see(String episodeId, Iterable<String> questionIds) {
    final drafts = state.drafts[episodeId] ?? const <String, FormAnswer?>{};
    final fresh = {
      for (final id in questionIds)
        if (!drafts.containsKey(id)) id,
    };
    if (fresh.isEmpty) return;
    _seeStored(episodeId, fresh);
  }

  void _seeStored(String episodeId, Set<String> questionIds) {
    final questions = state.formOf(episodeId)?.allQuestions;
    final seen = _seen[episodeId] ??= {};
    questionIds.forEach(seen.remove);
    for (final q in questions ?? const <FormQuestion>[]) {
      if (questionIds.contains(q.id) &&
          !_unread.contains('$episodeId:${q.id}')) {
        seen[q.id] = q.answer?.updatedAt;
      }
    }
  }

  /// The answer someone else saved meanwhile stays, and the edit goes.
  void useStored(String episodeId, String questionId) {
    discard(episodeId, [questionId]);
    _answered(episodeId, questionId);
  }

  /// The edit goes over the answer someone else saved meanwhile.
  Future<void> keepMine(String episodeId, String questionId) async {
    _seeStored(episodeId, {questionId});
    _answered(episodeId, questionId);
    final section = sectionWithQuestion(episodeId, questionId);
    if (section != null) await saveSection(episodeId, section.id);
  }

  /// Takes the message under a question away, and the one under its section
  /// when it was the last.
  void _answered(String episodeId, String questionId) {
    final messages = {...?state.messages[episodeId]}..remove(questionId);
    final section = sectionWithQuestion(episodeId, questionId);
    final done =
        section != null &&
        !section.allQuestions.any((q) => messages[q.id]?.refused ?? false);
    emit(
      state.copyWith(
        messages: {...state.messages, episodeId: messages},
        saveErrors: done
            ? ({...state.saveErrors}
                ..remove(DataTabState.sectionKey(episodeId, section.id)))
            : null,
      ),
    );
  }

  /// Edits one answer (null clears it). An edit drops the AI tag. A new
  /// Country clears the Governorate that was picked for the old one.
  void setAnswer(String episodeId, String questionId, FormAnswer? answer) {
    final episodeDrafts = {
      ...?state.drafts[episodeId],
      questionId: answer,
      for (final id in _staleDependents(episodeId, questionId, answer))
        id: null,
    };
    _see(episodeId, episodeDrafts.keys);
    emit(state.copyWith(drafts: {...state.drafts, episodeId: episodeDrafts}));
  }

  /// Several answers at once ("All normal"), or clears them (Undo).
  void setAnswers(String episodeId, Map<String, FormAnswer?> answers) {
    final episodeDrafts = {...?state.drafts[episodeId], ...answers};
    _see(episodeId, answers.keys);
    emit(state.copyWith(drafts: {...state.drafts, episodeId: episodeDrafts}));
  }

  /// Drops the edits of these questions (back to the server's answers).
  void discard(String episodeId, Iterable<String> questionIds) {
    final episodeDrafts = {...?state.drafts[episodeId]};
    for (final id in questionIds) {
      episodeDrafts.remove(id);
    }
    emit(state.copyWith(drafts: {...state.drafts, episodeId: episodeDrafts}));
  }

  Iterable<String> _staleDependents(
    String episodeId,
    String questionId,
    FormAnswer? answer,
  ) sync* {
    final reader = readerFor(episodeId);
    if (reader == null) return;
    final questions = reader.form.allQuestions;
    final dependents = [
      for (final q in questions)
        if (q.dependsOnQuestionId == questionId) q,
    ];
    if (dependents.isEmpty) return;
    final parent = questions.where((q) => q.id == questionId).firstOrNull;
    final before = parent == null ? null : reader.answerOf(parent)?.value;
    if ('$before' == '${answer?.value}') return;
    for (final q in dependents) {
      if (reader.answerOf(q) != null) yield q.id;
    }
  }

  /// Where a question is answered: the section row of the loaded form that
  /// shows it (patient-level ones in the form that owns them). Alerts and
  /// missing lists can name another section for it, so [sectionId] only
  /// counts when no loaded form has the question.
  ({String episodeId, FormSection section})? placeOf(
    String episodeId,
    String? questionId, {
    String? sectionId,
  }) {
    final patient = state.patientLevelEpisodeId;
    ({String episodeId, FormSection section})? find(
      FormSection? Function(String episodeId) sectionIn,
    ) {
      final own = sectionIn(episodeId);
      if (own != null && !own.isPatientLevel) {
        return (episodeId: episodeId, section: own);
      }
      final shared = patient == null ? null : sectionIn(patient);
      if (shared != null) return (episodeId: patient!, section: shared);
      return own == null ? null : (episodeId: episodeId, section: own);
    }

    return (questionId == null
            ? null
            : find((id) => sectionWithQuestion(id, questionId))) ??
        (sectionId == null ? null : find((id) => sectionOf(id, sectionId)));
  }

  /// Where to answer a question: in [episodeId]'s form (or its patient-level
  /// section), else in another episode's. A question that another answer
  /// still hides gives the place of that other one, as `answerFirst`.
  ({
    String episodeId,
    FormSection section,
    String questionId,
    FormQuestion? answerFirst,
  })?
  fieldFor(String? episodeId, String questionId) {
    final episodes = {?episodeId, for (final e in state.episodes) e.id};
    for (final id in episodes) {
      final place = placeOf(id, questionId);
      if (place == null) continue;
      final first = readerFor(place.episodeId)?.hiddenBy(questionId);
      final at = first == null ? null : placeOf(place.episodeId, first.id);
      return (
        episodeId: at?.episodeId ?? place.episodeId,
        section: at?.section ?? place.section,
        questionId: at == null ? questionId : first!.id,
        answerFirst: at == null ? null : first,
      );
    }
    return null;
  }

  /// The top section of this episode's form with the question in it or in
  /// one of its sub-sections.
  FormSection? sectionWithQuestion(String episodeId, String questionId) => state
      .formOf(episodeId)
      ?.sections
      .where((s) => s.allQuestions.any((q) => q.id == questionId))
      .firstOrNull;

  FormReader? readerFor(String episodeId) {
    final form = state.formOf(episodeId);
    if (form == null) return null;
    return FormReader(
      form,
      drafts: state.drafts[episodeId] ?? const {},
      activeClassifications: activeClassifications,
    );
  }

  // Saving (P2-F4)

  FormSection? sectionOf(String episodeId, String sectionId) {
    final form = state.formOf(episodeId);
    if (form == null) return null;
    FormSection? find(List<FormSection> list) {
      for (final s in list) {
        if (s.id == sectionId) return s;
        final hit = find(s.children);
        if (hit != null) return hit;
      }
      return null;
    }

    return find(form.sections);
  }

  /// Whether the doctor may still edit this section. Only the server knows:
  /// after the final submit the outcome, patient-level sections and the ones
  /// an administrator opened again stay editable, and an ended episode that
  /// was never submitted is not locked at all.
  bool canEditSection(String episodeId, String sectionId) =>
      !(sectionOf(episodeId, sectionId)?.locked ?? false);

  /// Whether the submit closed any of the episode's own sections.
  bool isEpisodeLocked(String episodeId) =>
      state
          .formOf(episodeId)
          ?.sections
          .any((s) => !s.isPatientLevel && s.locked) ??
      false;

  /// The batch items this section would save now. Hidden questions and
  /// carried pre-fills not yet confirmed are never sent.
  List<Map<String, dynamic>> pendingItems(String episodeId, String sectionId) {
    final section = sectionOf(episodeId, sectionId);
    final reader = readerFor(episodeId);
    final drafts = state.drafts[episodeId];
    if (section == null || reader == null || drafts == null) return const [];
    // The server refuses writes to a locked section (422).
    if (section.locked) return const [];
    // Always the form being edited; the server routes patient-level and
    // shared answers itself.
    final episode = episodeId;
    final items = <Map<String, dynamic>>[];
    for (final q in section.allQuestions) {
      if (!drafts.containsKey(q.id)) continue;
      if (!isEditable(q)) continue;
      if (reader.statusOf(q) == QuestionStatus.notApplicable) continue;
      final a = drafts[q.id];
      if (a != null && a.isCarriedUnconfirmed) continue;
      final item = <String, dynamic>{
        'question_id': q.id,
        'episode_id': episode,
        // The server fills a confirmed carried answer itself.
        ...FormAnswer.saveBody(a?.source == carriedConfirmSource ? null : q, a),
      };
      // A carried answer confirmed as it is says so; anything the doctor
      // typed or set with "All normal" is manual.
      if (a?.source == carriedConfirmSource) {
        item['confirmed'] = true;
      } else {
        item['source'] = 'manual';
      }
      items.add(item);
    }
    return items;
  }

  /// The sections holding edits a save would send. With [forEpisode], only
  /// what its final submit would lock or needs: its own sections and the
  /// patient-level ones.
  Iterable<({String episodeId, String sectionId})> unsavedSections({
    String? forEpisode,
  }) sync* {
    if (!canSave) return;
    for (final e in state.drafts.entries) {
      if (e.value.isEmpty) continue;
      for (final s
          in state.formOf(e.key)?.sections ?? const <FormSection>[]) {
        if (forEpisode != null && e.key != forEpisode && !s.isPatientLevel) {
          continue;
        }
        if (!s.allQuestions.any((q) => e.value.containsKey(q.id))) continue;
        if (pendingItems(e.key, s.id).isNotEmpty) {
          yield (episodeId: e.key, sectionId: s.id);
        }
      }
    }
  }

  /// Whether any section holds edits a save would send.
  bool get hasUnsaved => unsavedSections().isNotEmpty;

  /// The section to save before [questionId] (in [sectionId]) can be saved:
  /// an unsaved answer there is what shows the question, and the server
  /// only knows saved answers. Null when no other section is behind it.
  FormSection? _sectionToSaveFirst(
    String episodeId,
    String sectionId,
    String questionId,
  ) {
    final form = state.formOf(episodeId);
    final drafts = state.drafts[episodeId];
    if (form == null || drafts == null) return null;
    final own = {
      for (final q
          in sectionOf(episodeId, sectionId)?.allQuestions ??
              const <FormQuestion>[])
        q.id,
    };
    bool shownWith(Map<String, FormAnswer?> answers) => FormReader(
      form,
      drafts: answers,
      activeClassifications: activeClassifications,
    ).evaluator.isQuestionVisible(questionId);

    if (!shownWith(drafts)) return null;
    for (final s in form.sections) {
      final ids = {
        for (final q in s.allQuestions)
          if (!own.contains(q.id) && drafts.containsKey(q.id)) q.id,
      };
      if (ids.isEmpty || pendingItems(episodeId, s.id).isEmpty) continue;
      if (!shownWith({...drafts}..removeWhere((id, _) => ids.contains(id)))) {
        return s;
      }
    }
    return null;
  }

  /// [sections] with the ones whose answers show questions of others first.
  List<({String episodeId, String sectionId})> _inSaveOrder(
    Iterable<({String episodeId, String sectionId})> sections,
  ) {
    final ordered = <({String episodeId, String sectionId})>[];
    final open = <({String episodeId, String sectionId})>{};
    void place(({String episodeId, String sectionId}) s) {
      // Two sections that show questions of each other: as they come.
      if (ordered.contains(s) || !open.add(s)) return;
      for (final item in pendingItems(s.episodeId, s.sectionId)) {
        final first = _sectionToSaveFirst(
          s.episodeId,
          s.sectionId,
          '${item['question_id']}',
        );
        if (first != null) {
          place((episodeId: s.episodeId, sectionId: first.id));
        }
      }
      ordered.add(s);
    }

    sections.forEach(place);
    return ordered;
  }

  /// Saves every section with edits, one after the other (each save reads
  /// the forms again). Returns true when nothing was left unsaved.
  Future<bool> saveAll({String? forEpisode}) async {
    for (final s in _inSaveOrder(unsavedSections(forEpisode: forEpisode))) {
      final key = DataTabState.sectionKey(s.episodeId, s.sectionId);
      if (state.saving.contains(key)) {
        // Its own Save is on its way.
        await stream.firstWhere(
          (state) => !state.saving.contains(key),
          orElse: () => state,
        );
      }
      if (isClosed) return false;
      if (pendingItems(s.episodeId, s.sectionId).isNotEmpty) {
        await saveSection(s.episodeId, s.sectionId);
      }
      if (isClosed) return false;
    }
    return unsavedSections(forEpisode: forEpisode).isEmpty;
  }

  /// Confirms every carried pre-fill shown in the section ("Confirm all
  /// unchanged"). Returns how many were confirmed; saved with [saveSection].
  int confirmAll(String episodeId, String sectionId) {
    final section = sectionOf(episodeId, sectionId);
    final reader = readerFor(episodeId);
    if (section == null || reader == null) return 0;
    final confirmed = <String, FormAnswer?>{};
    for (final q in section.allQuestions) {
      if (reader.statusOf(q) != QuestionStatus.toConfirm) continue;
      if (q.locked) continue;
      final a = reader.answerOf(q);
      if (a == null || !a.isCarriedUnconfirmed) continue;
      confirmed[q.id] = a.copyWith(
        confirmed: true,
        source: carriedConfirmSource,
      );
    }
    if (confirmed.isEmpty) return 0;
    setAnswers(episodeId, confirmed);
    _track?.call('carried_confirmed', {'count': confirmed.length, 'all': true});
    return confirmed.length;
  }

  /// Confirms one carried pre-fill as it is.
  void confirmOne(String episodeId, String questionId, FormAnswer answer) {
    setAnswer(
      episodeId,
      questionId,
      answer.copyWith(confirmed: true, source: carriedConfirmSource),
    );
    _track?.call('carried_confirmed', {'count': 1, 'all': false});
  }

  /// One wrong value does not hold back the others: they are sent again
  /// without it, and it comes back with its reason.
  Future<(AnswersSaveResult, Map<String, String>)> _saveWhatIsAccepted(
    AnswersSaver save,
    List<Map<String, dynamic>> items,
  ) async {
    try {
      return (await save(items), const <String, String>{});
    } on PatientApiException catch (e) {
      final refused = {
        for (final MapEntry(:key, :value) in e.errors.entries)
          if (value.isNotEmpty)
            key: value.first == 'unit_not_accepted'
                ? e.message ?? value.first
                : value.first,
      };
      final accepted = [
        for (final i in items)
          if (!refused.containsKey('${i['question_id']}')) i,
      ];
      // Only when the server named the wrong ones, and something is left.
      if (e.failure != PatientApiFailure.invalid ||
          accepted.isEmpty ||
          items.length - accepted.length != refused.length) {
        rethrow;
      }
      return (await save(accepted), refused);
    }
  }

  /// The internet is back: what could not be saved without it is saved now.
  Future<void> _saveWaiting() async {
    for (final e in {...state.saveErrors}.entries) {
      if (e.value != SectionSaveError.offline || isClosed) continue;
      final [episodeId, sectionId] = e.key.split(':');
      await saveSection(episodeId, sectionId);
    }
  }

  /// Saves the section's edits in one batch, then reloads the forms (a
  /// shared question is written to every active episode). Returns true when
  /// every edit was saved. Edits stay on any failure, and so does an edit the
  /// server left out of the save (marked under its field).
  Future<bool> saveSection(String episodeId, String sectionId) async {
    final save = _saveAnswers;
    final key = DataTabState.sectionKey(episodeId, sectionId);
    if (save == null || state.saving.contains(key)) return false;
    final items = pendingItems(episodeId, sectionId);
    if (items.isEmpty) return false;
    final sent = {
      for (final i in items)
        '${i['question_id']}': state.drafts[episodeId]?['${i['question_id']}'],
    };
    final cleared = {...?state.messages[episodeId]}
      ..removeWhere((id, _) => sent.containsKey(id));
    emit(
      state.copyWith(
        saving: {...state.saving, key},
        saveErrors: {...state.saveErrors}..remove(key),
        refusals: {...state.refusals}..remove(key),
        otherFiles: {...state.otherFiles}..remove(key),
        messages: {...state.messages, episodeId: cleared},
      ),
    );
    try {
      final (result, refused) = await _saveWhatIsAccepted(save, [
        for (final i in items)
          if (i['confirmed'] == true)
            i
          else if (seenOf(episodeId, '${i['question_id']}') case (:final at))
            {...i, 'seen_at': at?.toUtc().toIso8601String()}
          else
            i,
      ]);
      final reloaded = await _refreshForms();
      if (isClosed) return true;
      final formFresh = reloaded.contains(episodeId);
      final stored = {
        for (final q
            in state.formOf(episodeId)?.allQuestions ?? const <FormQuestion>[])
          q.id: q.answer,
      };
      final skipped = {
        for (final i in items)
          if (refused.containsKey('${i['question_id']}') ||
              !result.wrote(i) &&
                  !_nothingToSave(i, stored['${i['question_id']}'], formFresh))
            '${i['question_id']}',
      };
      final drafts = {...?state.drafts[episodeId]};
      sent.forEach((id, answer) {
        if (!skipped.contains(id) && identical(drafts[id], answer)) {
          drafts.remove(id);
        }
      });
      // What was typed over an answer while it was being saved is typed over
      // the saved one.
      final written = {
        for (final id in sent.keys)
          if (!skipped.contains(id)) id,
      };
      if (!formFresh) _unread.addAll(written.map((id) => '$episodeId:$id'));
      _seeStored(episodeId, written);
      final added = result.addedDiagnoses;
      if (added.isNotEmpty) {
        for (final e in state.episodes) {
          _seeStored(e.id, {
            for (final q
                in state.formOf(e.id)?.allQuestions ?? const <FormQuestion>[])
              if (q.code == kidneyDiagnosesCode) q.id,
          });
        }
      }
      for (final a in added) {
        rememberDictionaryItem(
          DictionaryItem(code: a.code, label: a.label, labelAr: a.labelAr),
        );
      }
      final messages = {...?state.messages[episodeId]};
      for (final w in result.warnings) {
        messages[w.questionId] = FieldMessage(w.message);
      }
      for (final id in skipped) {
        final reason = refused[id];
        if (reason != null) {
          messages[id] = FieldMessage(reason, refused: true);
          continue;
        }
        if (result.conflicts.contains(id)) {
          messages[id] = const FieldMessage(
            answerChangedMessage,
            refused: true,
            changed: true,
          );
          continue;
        }
        final first = _sectionToSaveFirst(episodeId, sectionId, id);
        messages[id] = first == null
            ? const FieldMessage(answerNotSavedMessage, refused: true)
            : FieldMessage(
                answerSaveFirstMessage,
                refused: true,
                saveFirst: first,
              );
      }
      // Answers that waited for this section can be saved now.
      if (skipped.isEmpty) {
        messages.removeWhere((_, m) => m.saveFirst?.id == sectionId);
      }
      emit(
        state.copyWith(
          saving: {...state.saving}..remove(key),
          drafts: _draftsWithAdded({...state.drafts, episodeId: drafts}, added),
          messages: {...state.messages, episodeId: messages},
          saveErrors: skipped.isEmpty
              ? null
              : {...state.saveErrors, key: SectionSaveError.invalid},
          // Saved, but the form could not be read again: the old form gets
          // the saved values, or they would look lost.
          forms: {
            for (final f in state.forms.entries)
              f.key: switch (f.value) {
                EpisodeFormReady(:final form) when !reloaded.contains(f.key) =>
                  EpisodeFormReady(
                    _formWithAdded(
                      f.key != episodeId
                          ? form
                          : form.withAnswers({
                              for (final e in sent.entries)
                                if (!skipped.contains(e.key))
                                  e.key: e.value?.copyWith(source: 'manual'),
                            }),
                      added,
                    ),
                  ),
                final other => other,
              },
          },
        ),
      );
      _track?.call('section_saved', {
        'section': sectionId,
        'answered': items
            .where((i) => i['value'] != null || i['state'] != null)
            .where((i) => !skipped.contains('${i['question_id']}'))
            .length,
      });
      onSaved?.call(result);
      return skipped.isEmpty;
    } catch (e) {
      if (isClosed) return false;
      final failure = e is PatientApiException ? e.failure : null;
      final locked = e is PatientApiException && e.code == 'section_locked';
      final messages = {...?state.messages[episodeId]};
      if (e is PatientApiException) {
        e.errors.forEach((id, list) {
          if (list.isEmpty) return;
          final reason = list.first;
          messages[id] = FieldMessage(
            // A reason key: the sentence is in the message.
            reason == 'unit_not_accepted' ? e.message ?? reason : reason,
            refused: true,
          );
        });
      }
      emit(
        state.copyWith(
          saving: {...state.saving}..remove(key),
          messages: {...state.messages, episodeId: messages},
          saveErrors: {
            ...state.saveErrors,
            key: switch (failure) {
              PatientApiFailure.offline => SectionSaveError.offline,
              PatientApiFailure.signedOut => SectionSaveError.signedOut,
              PatientApiFailure.invalid => SectionSaveError.invalid,
              PatientApiFailure.forbidden => locked
                  ? SectionSaveError.locked
                  : SectionSaveError.refused,
              PatientApiFailure.duplicate => SectionSaveError.duplicate,
              PatientApiFailure.throttled => SectionSaveError.throttled,
              PatientApiFailure.notFound => SectionSaveError.gone,
              _ => SectionSaveError.failed,
            },
          },
          refusals: {
            ...state.refusals,
            if (e is PatientApiException && e.message != null) key: e.message!,
          },
          otherFiles: {
            ...state.otherFiles,
            if (e is PatientApiException &&
                e.failure == PatientApiFailure.duplicate)
              key: ?e.card,
          },
        ),
      );
      // The form is read again so the lock shows.
      if (locked) unawaited(_refreshForms());
      return false;
    }
  }

  /// Edits in progress of the kidney diagnoses get the codes the server
  /// just added, or saving them would take those codes off again.
  Map<String, Map<String, FormAnswer?>> _draftsWithAdded(
    Map<String, Map<String, FormAnswer?>> drafts,
    List<AddedDiagnosis> added,
  ) {
    if (added.isEmpty) return drafts;
    return drafts.map((episodeId, answers) {
      final q = state
          .formOf(episodeId)
          ?.allQuestions
          .where((q) => q.code == kidneyDiagnosesCode)
          .firstOrNull;
      if (q == null || !answers.containsKey(q.id)) {
        return MapEntry(episodeId, answers);
      }
      return MapEntry(episodeId, {
        ...answers,
        q.id: _withAdded(answers[q.id], added),
      });
    });
  }

  static PatientForm _formWithAdded(
    PatientForm form,
    List<AddedDiagnosis> added,
  ) {
    if (added.isEmpty) return form;
    return form.withAnswers({
      for (final q in form.allQuestions)
        if (q.code == kidneyDiagnosesCode) q.id: _withAdded(q.answer, added),
    });
  }

  static FormAnswer? _withAdded(FormAnswer? a, List<AddedDiagnosis> added) {
    if (a != null && a.isPickedState) return a;
    final codes = FormValues.texts(a?.value);
    final fresh = [
      for (final d in added)
        if (!codes.contains(d.code)) d,
    ];
    if (fresh.isEmpty) return a;
    return (a ?? const FormAnswer(source: 'manual')).copyWith(
      value: [...codes, for (final d in fresh) d.code],
      autoCodes: [...?a?.autoCodes, for (final d in fresh) d.autoCode],
    );
  }

  /// Saves one reading now, with the unit it was typed in, then reads the
  /// forms again. Throws [PatientApiException] when it was not saved.
  Future<void> addReading(
    String episodeId,
    String questionId, {
    required String value,
    required ReadingMoment at,
    String? unit,
  }) async {
    final saved = await saveReading!({
      'question_id': questionId,
      'episode_id': episodeId,
      'value': value,
      'unit': ?unit,
      'observed_at': at.stamp,
    });
    await _refreshForms();
    if (isClosed) return;
    final messages = {...?state.messages[episodeId]}..remove(questionId);
    final warning = saved?.warning;
    if (warning != null) messages[questionId] = FieldMessage(warning);
    emit(state.copyWith(messages: {...state.messages, episodeId: messages}));
    onSaved?.call(const AnswersSaveResult());
  }

  /// Saves the readings of one day together, then reads the forms again.
  /// Throws [PatientApiException] when none was saved.
  Future<List<Observation>> addDay(
    String episodeId,
    Map<String, dynamic> body,
  ) async {
    final saved = await saveDay!({...body, 'episode_id': episodeId});
    await _refreshForms();
    if (isClosed) return saved;
    final messages = {...?state.messages[episodeId]};
    for (final o in saved) {
      messages.remove(o.questionId);
      final warning = o.warning;
      if (warning != null) messages[o.questionId] = FieldMessage(warning);
    }
    emit(state.copyWith(messages: {...state.messages, episodeId: messages}));
    onSaved?.call(const AnswersSaveResult());
    return saved;
  }

  /// An item the server left out with nothing lost: a cleared answer that
  /// was not stored, or a pre-fill that no longer waits for confirmation.
  static bool _nothingToSave(
    Map<String, dynamic> item,
    FormAnswer? stored,
    bool storedIsFresh,
  ) {
    if (item['confirmed'] == true) {
      return storedIsFresh && stored != null && !stored.isCarriedUnconfirmed;
    }
    return item['state'] == null &&
        FormValues.isEmpty(item['value']) &&
        (stored == null || (!stored.hasValue && !stored.isPickedState));
  }

  /// Reloads every loaded form without showing the skeleton.
  Future<void> refreshForms() => _refreshForms();

  /// Returns the episodes whose form was read again.
  Future<Set<String>> _refreshForms() async {
    final turn = ++_formTurn;
    final ids = [
      for (final e in state.episodes)
        if (state.formOf(e.id) != null) e.id,
    ];
    final fresh = await Future.wait(
      ids.map((id) async {
        try {
          return MapEntry(id, await _loadForm(id));
        } catch (_) {
          return null;
        }
      }),
    );
    final read = {for (final f in fresh) ?f?.key};
    if (isClosed) return read;
    _unread.removeWhere((key) => read.contains(key.split(':').first));
    final listed = {for (final e in state.episodes) e.id};
    final forms = {
      for (final f in fresh)
        if (f != null &&
            listed.contains(f.key) &&
            turn >= (_formShown[f.key] ?? 0))
          f.key: f.value,
    };
    for (final id in forms.keys) {
      _formShown[id] = turn;
    }
    // A section locked meanwhile (the case was submitted): its edits can no
    // longer be saved, and must not look like the stored answers.
    final drafts = {...state.drafts};
    final messages = {...state.messages};
    forms.forEach((id, form) {
      final edits = drafts[id];
      if (edits == null || edits.isEmpty) return;
      final lost = {
        for (final s in form.sections)
          for (final q in s.allQuestions)
            if ((s.locked || q.locked) && edits.containsKey(q.id)) q.id,
      };
      if (lost.isEmpty) return;
      final unsaved = {
        for (final s in state.formOf(id)?.sections ?? const <FormSection>[])
          for (final item in pendingItems(id, s.id)) '${item['question_id']}',
      };
      drafts[id] = {...edits}..removeWhere((q, _) => lost.contains(q));
      messages[id] = {
        ...?messages[id],
        for (final q in lost)
          if (unsaved.contains(q))
            q: const FieldMessage(answerLockedMessage, refused: true),
      };
    });
    emit(
      state.copyWith(
        forms: {
          ...state.forms,
          for (final f in forms.entries) f.key: EpisodeFormReady(f.value),
        },
        drafts: drafts,
        messages: messages,
      ),
    );
    return read;
  }
}
