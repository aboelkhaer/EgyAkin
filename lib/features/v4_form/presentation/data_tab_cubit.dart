import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/form_models.dart';
import '../domain/form_status.dart';

/// One episode card on the Data tab.
class DataEpisode {
  const DataEpisode({
    required this.id,
    required this.name,
    this.isOpen = true,
    this.classificationKey,
  });

  final String id;
  final String name;
  final bool isOpen;
  final String? classificationKey;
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
  const EpisodeFormFailed();
}

class DataTabState {
  const DataTabState({
    this.episodes = const [],
    this.forms = const {},
    this.drafts = const {},
    this.filter = DataFilter.all,
    this.query = '',
  });

  /// Open episodes first, then submitted ones.
  final List<DataEpisode> episodes;
  final Map<String, EpisodeFormLoad> forms;

  /// Episode id → question id → edited answer (null = cleared).
  final Map<String, Map<String, FormAnswer?>> drafts;
  final DataFilter filter;
  final String query;

  PatientForm? formOf(String episodeId) => switch (forms[episodeId]) {
    EpisodeFormReady(:final form) => form,
    _ => null,
  };

  /// Patient-level sections are read once, from the first loaded form.
  String? get patientLevelEpisodeId {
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

  DataTabState copyWith({
    List<DataEpisode>? episodes,
    Map<String, EpisodeFormLoad>? forms,
    Map<String, Map<String, FormAnswer?>>? drafts,
    DataFilter? filter,
    String? query,
  }) => DataTabState(
    episodes: episodes ?? this.episodes,
    forms: forms ?? this.forms,
    drafts: drafts ?? this.drafts,
    filter: filter ?? this.filter,
    query: query ?? this.query,
  );
}

typedef FormLoader = Future<PatientForm> Function(String episodeId);

/// Loads every episode's form for the Data tab (spec 2.6) and keeps the
/// doctor's edits until they are saved (save: P2-F4).
class DataTabCubit extends Cubit<DataTabState> {
  DataTabCubit({
    required FormLoader loadForm,
    required List<DataEpisode> episodes,
    this.activeClassifications = const {},
  }) : _loadForm = loadForm,
       super(
         DataTabState(
           episodes: [
             ...episodes.where((e) => e.isOpen),
             ...episodes.where((e) => !e.isOpen),
           ],
         ),
       );

  final FormLoader _loadForm;

  /// Keys of the patient's active classifications (`has_classification`).
  final Set<String> activeClassifications;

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

  Future<void> _loadOne(String episodeId) async {
    EpisodeFormLoad result;
    try {
      result = EpisodeFormReady(await _loadForm(episodeId));
    } catch (_) {
      result = const EpisodeFormFailed();
    }
    if (isClosed) return;
    emit(state.copyWith(forms: {...state.forms, episodeId: result}));
  }

  void setFilter(DataFilter filter) => emit(state.copyWith(filter: filter));

  void setQuery(String query) => emit(state.copyWith(query: query));

  /// Edits one answer (null clears it). An edit drops the AI tag.
  void setAnswer(String episodeId, String questionId, FormAnswer? answer) {
    final episodeDrafts = {...?state.drafts[episodeId], questionId: answer};
    emit(state.copyWith(drafts: {...state.drafts, episodeId: episodeDrafts}));
  }

  /// Several answers at once ("All normal"), or clears them (Undo).
  void setAnswers(String episodeId, Map<String, FormAnswer?> answers) {
    final episodeDrafts = {...?state.drafts[episodeId], ...answers};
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

  FormReader? readerFor(String episodeId) {
    final form = state.formOf(episodeId);
    if (form == null) return null;
    return FormReader(
      form,
      drafts: state.drafts[episodeId] ?? const {},
      activeClassifications: activeClassifications,
    );
  }
}
