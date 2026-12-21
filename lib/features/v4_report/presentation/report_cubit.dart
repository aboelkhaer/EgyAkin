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
    this.note = NoteSave.idle,
    this.noteError,
    this.scope = ReportScope.file,
    this.lang = ReportLang.en,
  });

  final PatientReport? report;
  final bool loading;
  final bool failed;
  final NoteSave note;

  /// Why the server refused the note, while [note] is failed.
  final String? noteError;

  /// What the preview, PDF, link and e-mail cover: the whole file or the
  /// open episode; in English or Arabic.
  final ReportScope scope;
  final ReportLang lang;

  ReportState copyWith({
    PatientReport? report,
    bool? loading,
    bool? failed,
    NoteSave? note,
    String? noteError,
    ReportScope? scope,
    ReportLang? lang,
  }) =>
      ReportState(
        report: report ?? this.report,
        loading: loading ?? this.loading,
        failed: failed ?? this.failed,
        note: note ?? this.note,
        noteError: note == null ? this.noteError : noteError,
        scope: scope ?? this.scope,
        lang: lang ?? this.lang,
      );
}

/// The Report tab (spec 4.9): preview, the doctor's note (saved on Save
/// and on blur),
/// and the owner's share link, email and PDF.
class ReportCubit extends Cubit<ReportState> {
  ReportCubit(
    this._api,
    this.patientId, {
    this.episodeId,
    void Function(String event, Map<String, Object> props)? track,
  })  : _track = track ?? ((_, _) {}),
        super(
          ReportState(
            scope: episodeId == null ? ReportScope.file : ReportScope.episode,
          ),
        );

  final ReportApi _api;
  final String patientId;
  final String? episodeId;
  final void Function(String event, Map<String, Object> props) _track;

  /// The note on its way: Save right after a blur sends it once.
  String? _sendingNote;

  Future<void> load() async {
    emit(state.copyWith(loading: true, failed: false));
    try {
      final report = await _api.report(
        patientId,
        episodeId: episodeId,
        scope: state.scope,
        lang: state.lang,
      );
      if (!isClosed) emit(state.copyWith(report: report, loading: false));
    } catch (_) {
      if (!isClosed) emit(state.copyWith(loading: false, failed: true));
    }
  }

  /// Switches what the report covers; reloads the preview.
  Future<void> choose({ReportScope? scope, ReportLang? lang}) async {
    if ((scope == null || scope == state.scope) &&
        (lang == null || lang == state.lang)) {
      return;
    }
    emit(state.copyWith(scope: scope, lang: lang));
    await load();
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
      scope: state.scope,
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
      scope: state.scope,
      lang: state.lang,
    );
    _track('report_shared', {'channel': 'email'});
    return expires;
  }
}
