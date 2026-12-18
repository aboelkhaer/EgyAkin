import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/report_api.dart';
import '../domain/patient_report.dart';

enum NoteSave { idle, saving, saved, failed }

class ReportState {
  const ReportState({
    this.report,
    this.loading = true,
    this.failed = false,
    this.note = NoteSave.idle,
  });

  final PatientReport? report;
  final bool loading;
  final bool failed;
  final NoteSave note;

  ReportState copyWith({
    PatientReport? report,
    bool? loading,
    bool? failed,
    NoteSave? note,
  }) => ReportState(
    report: report ?? this.report,
    loading: loading ?? this.loading,
    failed: failed ?? this.failed,
    note: note ?? this.note,
  );
}

/// The Report tab (spec 4.9): preview, the doctor's note (saved on blur),
/// and the owner's share link, email and PDF.
class ReportCubit extends Cubit<ReportState> {
  ReportCubit(
    this._api,
    this.patientId, {
    this.episodeId,
    void Function(String event, Map<String, Object> props)? track,
  }) : _track = track ?? ((_, _) {}),
       super(const ReportState());

  final ReportApi _api;
  final String patientId;
  final String? episodeId;
  final void Function(String event, Map<String, Object> props) _track;

  Future<void> load() async {
    emit(state.copyWith(loading: true, failed: false));
    try {
      final report = await _api.report(patientId, episodeId: episodeId);
      if (!isClosed) emit(ReportState(report: report, loading: false));
    } catch (_) {
      if (!isClosed) emit(state.copyWith(loading: false, failed: true));
    }
  }

  /// Saves [text] unless it is what is already saved.
  Future<void> saveNote(String text) async {
    final report = state.report;
    if (report == null) return;
    final trimmed = text.trim();
    if (trimmed == (report.note ?? '')) return;
    emit(state.copyWith(note: NoteSave.saving));
    try {
      final (saved, at) = await _api.saveNote(
        patientId,
        trimmed,
        episodeId: episodeId,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          report: state.report?.withNote(saved, at),
          note: NoteSave.saved,
        ),
      );
    } catch (_) {
      if (!isClosed) emit(state.copyWith(note: NoteSave.failed));
    }
  }

  /// A fresh link for [channel] (`share`, `copy`, `pdf`). Throws the API
  /// error for the screen to show.
  Future<ReportShare> link(String channel) async {
    final share = await _api.share(patientId, episodeId: episodeId);
    _track('report_shared', {'channel': channel});
    return share;
  }

  /// Emails the link; returns when it expires. Throws the API error.
  Future<DateTime?> email(String to) async {
    final expires = await _api.email(patientId, to, episodeId: episodeId);
    _track('report_shared', {'channel': 'email'});
    return expires;
  }
}
