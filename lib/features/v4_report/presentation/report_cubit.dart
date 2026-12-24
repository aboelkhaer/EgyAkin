import 'package:flutter_bloc/flutter_bloc.dart';

import '../../v4_patient_api/patient_api_exception.dart';
import '../data/report_api.dart';
import '../domain/patient_report.dart';
import '../domain/report_document.dart';

enum NoteSave { idle, saving, saved, failed }

class ReportState {
  const ReportState({
    this.report,
    this.loading = true,
    this.failed = false,
    this.forbidden = false,
    this.note = NoteSave.idle,
    this.noteError,
    this.lang = ReportLang.en,
    this.ready = false,
  });

  final PatientReport? report;
  final bool loading;
  final bool failed;

  /// The server refused: neither the case owner nor an administrator.
  final bool forbidden;
  final NoteSave note;

  /// Why the server refused the note, while [note] is failed.
  final String? noteError;

  /// The language of the preview, PDF, link and e-mail.
  final ReportLang lang;

  /// Saved as it stands: it can be downloaded and shared. Off again when the
  /// language or the note changes.
  final bool ready;

  ReportState copyWith({
    PatientReport? report,
    bool? loading,
    bool? failed,
    bool? forbidden,
    NoteSave? note,
    String? noteError,
    ReportLang? lang,
    bool? ready,
  }) => ReportState(
    report: report ?? this.report,
    loading: loading ?? this.loading,
    failed: failed ?? this.failed,
    forbidden: forbidden ?? this.forbidden,
    note: note ?? this.note,
    noteError: note == null ? this.noteError : noteError,
    lang: lang ?? this.lang,
    ready: ready ?? this.ready,
  );
}

/// The Report tab (spec 4.9): the preview, the language and the doctor's note
/// (kept on Save and on blur), and once saved the link, email and PDF. The
/// report always covers the whole file; [episodeId] is the episode its note
/// belongs to.
class ReportCubit extends Cubit<ReportState> {
  ReportCubit(
    this._api,
    this.patientId, {
    this.episodeId,
    void Function(String event, Map<String, Object> props)? track,
  }) : _track = track ?? ((_, _) {}),
       super(const ReportState());

  static const _scope = ReportScope.file;

  final ReportApi _api;
  final String patientId;
  final String? episodeId;
  final void Function(String event, Map<String, Object> props) _track;

  /// The note on its way: Save right after a blur sends it once.
  String? _sendingNote;
  Future<String?>? _sending;

  /// Counts the edits of the note, to tell one made while it was saving.
  int _edits = 0;

  Future<void> load() async {
    final lang = state.lang;
    emit(state.copyWith(loading: true, failed: false, forbidden: false));
    try {
      final report = await _api.report(
        patientId,
        episodeId: episodeId,
        scope: _scope,
        lang: lang,
      );
      // An answer in the language chosen before is not this preview.
      if (isClosed || lang != state.lang) return;
      emit(state.copyWith(report: report, loading: false));
    } catch (e) {
      if (isClosed || lang != state.lang) return;
      emit(
        state.copyWith(
          loading: false,
          failed: true,
          forbidden:
              e is PatientApiException &&
              e.failure == PatientApiFailure.forbidden,
        ),
      );
    }
  }

  /// Switches the report's language; reloads the preview.
  Future<void> choose(ReportLang lang) async {
    if (lang == state.lang) return;
    emit(state.copyWith(lang: lang, ready: false));
    await load();
  }

  /// The note was typed in: what was saved is not what is on screen.
  void noteEdited() {
    _edits++;
    if (state.ready) emit(state.copyWith(ready: false));
  }

  /// Saves the report as chosen, with [text] as its note, and makes it ready
  /// to download and share. Returns the note as [saveNote] does. A note that
  /// could not be saved leaves the report not ready: the PDF and the link
  /// print the note the server has.
  Future<String?> save(String text) async {
    // The blur that came with the tap on Save.
    await _sending;
    if (isClosed || state.report == null) return null;
    final edits = _edits;
    final changed = text.trim() != (state.report!.note ?? '');
    final shown = changed ? await saveNote(text) : null;
    if (isClosed || (changed && shown == null)) return null;
    emit(
      state.copyWith(
        ready: edits == _edits,
        // An older failure is about a text that is no longer there.
        note: changed || state.note == NoteSave.saved ? null : NoteSave.idle,
      ),
    );
    return shown;
  }

  /// Saves [text] unless it is what is already saved. A masked report's
  /// note goes back with its stars; the server puts the name back, or
  /// refuses when it cannot tell. Returns the note as this doctor may see
  /// it, null when nothing was saved.
  Future<String?> saveNote(String text) async {
    final report = state.report;
    if (report == null) return null;
    final trimmed = text.trim();
    if (trimmed == (_sendingNote ?? report.note ?? '')) return null;
    _sendingNote = trimmed;
    return _sending = _sendNote(trimmed);
  }

  Future<String?> _sendNote(String trimmed) async {
    emit(state.copyWith(note: NoteSave.saving));
    try {
      final (saved, at) = await _api.saveNote(
        patientId,
        trimmed,
        episodeId: episodeId,
      );
      if (isClosed) return null;
      emit(
        state.copyWith(
          report: state.report?.withNote(saved, at),
          note: NoteSave.saved,
        ),
      );
      return saved ?? '';
    } catch (e) {
      if (!isClosed) {
        emit(
          state.copyWith(
            note: NoteSave.failed,
            noteError: e is PatientApiException
                ? e.errors['note']?.firstOrNull ?? e.message
                : null,
          ),
        );
      }
      return null;
    } finally {
      if (_sendingNote == trimmed) _sendingNote = null;
    }
  }

  /// A fresh link for [channel] (`share`, `copy`, `pdf`). Throws the API
  /// error for the screen to show.
  Future<ReportShare> link(String channel) async {
    final share = await _api.share(
      patientId,
      episodeId: episodeId,
      scope: _scope,
      lang: state.lang,
    );
    _track('report_shared', {'channel': channel});
    return share;
  }

  /// Emails the link; returns when it expires. Throws the API error.
  Future<DateTime?> email(String to) async {
    final expires = await _api.email(
      patientId,
      to,
      episodeId: episodeId,
      scope: _scope,
      lang: state.lang,
    );
    _track('report_shared', {'channel': 'email'});
    return expires;
  }
}
