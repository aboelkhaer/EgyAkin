import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../v4_patient_api/patient_api_exception.dart';
import '../data/case_models.dart';
import '../data/cases_api.dart';

@immutable
class ShareCaseState {
  const ShareCaseState({
    this.preview,
    this.choice = const CaseCardChoice(),
    this.leftOut = const {},
    this.busy = false,
    this.posting = false,
    this.confirmed = false,
    this.cardChanged = false,
    this.problem,
    this.textErrors = const [],
    this.postId,
  });

  /// What readers will see; null until the first answer.
  final CaseCardPreview? preview;
  final CaseCardChoice choice;

  /// Lines the doctor left out, with the words they were shown with: the
  /// server names only their keys.
  final Map<String, CaseWord> leftOut;

  /// A new card is on its way; the one shown is not the latest.
  final bool busy;
  final bool posting;

  /// The doctor read this exact text and card.
  final bool confirmed;

  /// The case itself changed between the preview and the post.
  final bool cardChanged;
  final PatientApiException? problem;

  /// Why the server refused the text.
  final List<String> textErrors;

  /// Set once the case is posted.
  final int? postId;

  bool get canPost =>
      preview != null && confirmed && !busy && !posting && postId == null;

  ShareCaseState copyWith({
    CaseCardPreview? preview,
    CaseCardChoice? choice,
    Map<String, CaseWord>? leftOut,
    bool? busy,
    bool? posting,
    bool? confirmed,
    bool? cardChanged,
    PatientApiException? Function()? problem,
    List<String>? textErrors,
    int? postId,
  }) => ShareCaseState(
    preview: preview ?? this.preview,
    choice: choice ?? this.choice,
    leftOut: leftOut ?? this.leftOut,
    busy: busy ?? this.busy,
    posting: posting ?? this.posting,
    confirmed: confirmed ?? this.confirmed,
    cardChanged: cardChanged ?? this.cardChanged,
    problem: problem == null ? this.problem : problem(),
    textErrors: textErrors ?? this.textErrors,
    postId: postId ?? this.postId,
  );
}

/// Prepares a case for the community. The card always comes from the
/// server; any change to it or to the text takes the doctor's
/// confirmation back.
class ShareCaseCubit extends Cubit<ShareCaseState> {
  ShareCaseCubit(this._api, this.patientId, {String? episodeId})
    : super(ShareCaseState(choice: CaseCardChoice(episodeId: episodeId)));

  final CasesApi _api;
  final String patientId;
  int _request = 0;

  /// The last card the server returned. A failed change goes back to it.
  late CaseCardChoice _settled = state.choice;
  Map<String, CaseWord> _settledLeftOut = const {};

  Future<void> load() => _change(state.choice, state.leftOut);

  /// The registry is selected at once. The card below waits for its own load.
  Future<void> setEpisode(String id) {
    if (state.posting || id == state.choice.episodeId) {
      return Future.value();
    }
    final choice = CaseCardChoice(episodeId: id);
    emit(
      state.copyWith(
        choice: choice,
        leftOut: const {},
        busy: true,
        confirmed: false,
        problem: () => null,
      ),
    );
    return _change(choice, const {});
  }

  Future<void> setIncludeOutcome(bool include) => _change(
    CaseCardChoice(
      episodeId: state.choice.episodeId,
      includeOutcome: include,
      exclude: state.choice.exclude,
    ),
    state.leftOut,
  );

  Future<void> leaveOut(String key, CaseWord words) => _change(
    _excluding({...state.choice.exclude, key}),
    {...state.leftOut, key: words},
  );

  Future<void> addBack(String key) => _change(
    _excluding({...state.choice.exclude}..remove(key)),
    {...state.leftOut}..remove(key),
  );

  CaseCardChoice _excluding(Set<String> keys) => CaseCardChoice(
    episodeId: state.choice.episodeId,
    includeOutcome: state.choice.includeOutcome,
    exclude: keys,
  );

  /// Asks for the card of [choice]; the old choice stays if that fails.
  Future<void> _change(
    CaseCardChoice choice,
    Map<String, CaseWord> leftOut,
  ) async {
    if (state.posting) return;
    final request = ++_request;
    emit(state.copyWith(busy: true, confirmed: false, problem: () => null));
    try {
      final preview = await _api.preview(patientId, choice);
      if (isClosed || request != _request) return;
      _settled = choice;
      _settledLeftOut = leftOut;
      emit(
        state.copyWith(
          preview: preview,
          choice: choice,
          leftOut: leftOut,
          busy: false,
          cardChanged: false,
        ),
      );
    } on PatientApiException catch (e) {
      if (isClosed || request != _request) return;
      emit(
        state.copyWith(
          choice: _settled,
          leftOut: _settledLeftOut,
          busy: false,
          problem: () => e,
        ),
      );
    }
  }

  void textChanged() => emit(
    state.copyWith(confirmed: false, textErrors: const [], problem: () => null),
  );

  void setConfirmed(bool confirmed) =>
      emit(state.copyWith(confirmed: confirmed, cardChanged: false));

  /// Posts [text] with the card on the screen. The server builds the card
  /// again when it posts, so the card is read once more just before: if the
  /// case changed meanwhile, the doctor sees the new one and confirms again.
  Future<void> post(String text) async {
    final shown = state.preview;
    if (shown == null || !state.canPost) return;
    emit(
      state.copyWith(posting: true, textErrors: const [], problem: () => null),
    );
    try {
      final latest = await _api.preview(patientId, state.choice);
      if (isClosed) return;
      if (!latest.card.sameAs(shown.card)) {
        emit(
          state.copyWith(
            preview: latest,
            posting: false,
            confirmed: false,
            cardChanged: true,
          ),
        );
        return;
      }
      final postId = await _api.post(patientId, state.choice, text);
      if (!isClosed) emit(state.copyWith(posting: false, postId: postId));
    } on PatientApiException catch (e) {
      if (isClosed) return;
      final textErrors = e.errors['content'] ?? const <String>[];
      emit(
        state.copyWith(
          posting: false,
          confirmed: textErrors.isEmpty && state.confirmed,
          textErrors: textErrors,
          problem: () => textErrors.isEmpty ? e : null,
        ),
      );
    }
  }
}
