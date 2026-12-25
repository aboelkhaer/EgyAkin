import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../../app/shared/functions/clean_old_temp_files.dart';
import '../../../app/utilities/local_files.dart';
import '../../v4_ai_entry/data/ai_inputs.dart';
import '../../v4_patient_file/domain/patient_summary.dart';
import '../data/report_files_api.dart';
import '../domain/report_file_check.dart';

/// One picked file on its way to a question, or the reason it is not going.
class ReportUpload {
  ReportUpload._(this.file, this.questionId, this.episodeId)
    : name = LocalFiles.name(file);

  final File file;
  final String questionId;
  final String episodeId;
  final String name;

  /// 0..1 while it is being sent.
  double progress = 0;

  /// Found before sending: trying again can't help.
  ReportFileProblem? problem;

  /// The last send failed with this; it can be tried again.
  Object? error;

  /// What the server stored.
  PatientFileItem? added;

  bool get isWaiting => problem == null && error == null && added == null;
}

/// The reports of one patient: what the server listed, and the files being
/// added. Lives as long as the patient's page, so an upload goes on while
/// the doctor looks at another tab.
class ReportFilesController extends ChangeNotifier {
  ReportFilesController({
    required this.api,
    this.picker = const PluginAiFilePicker(),
    this.onChanged,
    this.onOpen,
    this.track = _noTrack,
    this.deleteCopies = deleteTempCopies,
  });

  final ReportFilesApi api;
  final AiFilePicker picker;

  /// A file was added or removed: the forms and the file list read again.
  final Future<void> Function(String episodeId, String questionId)? onChanged;
  final void Function(PatientFileItem file)? onOpen;
  final void Function(String event, Map<String, Object> props) track;
  final Future<void> Function(Iterable<File> files) deleteCopies;

  static void _noTrack(String event, Map<String, Object> props) {}

  List<PatientFileItem> _files = const [];
  bool _canRemove = false;
  final List<ReportUpload> _uploads = [];
  final Set<String> _removed = {};
  final Set<String> _removing = {};
  bool _sending = false;
  bool _disposed = false;

  /// Only the doctor of the case and an administrator take a file off.
  bool get canRemove => _canRemove;

  /// The page read the patient again.
  void update(List<PatientFileItem> files, {required bool canRemove}) {
    _files = files;
    _canRemove = canRemove;
    _tell();
  }

  /// The listed file behind a stored reference; null when this doctor may
  /// not open it (an assistant) or the list is not read yet.
  PatientFileItem? itemOf(String reference) {
    for (final f in _files) {
      if (f.reference == reference) return f;
    }
    for (final u in _uploads) {
      if (u.added?.reference == reference) return u.added;
    }
    return null;
  }

  /// The question's files: those of its saved answer, and those added since
  /// it was read.
  List<String> referencesOf(String questionId, List<String> saved) => {
    ...saved,
    for (final u in _uploads)
      if (u.questionId == questionId) ?u.added?.reference,
  }.difference(_removed).toList();

  /// Not stored yet: waiting, being sent, or refused.
  List<ReportUpload> uploadsOf(String questionId) => [
    for (final u in _uploads)
      if (u.questionId == questionId && u.added == null) u,
  ];

  bool isRemoving(String reference) => _removing.contains(reference);

  /// Checks [picked] and sends what can be sent, one after the other.
  Future<void> add(
    List<File> picked, {
    required String questionId,
    required String episodeId,
  }) async {
    for (final file in picked) {
      final upload = ReportUpload._(file, questionId, episodeId)
        ..problem = await checkReportFile(file);
      _uploads.add(upload);
      if (upload.problem != null) unawaited(deleteCopies([file]));
    }
    _tell();
    await _sendWaiting();
  }

  Future<void> retry(ReportUpload upload) async {
    if (upload.problem != null || upload.error == null) return;
    upload
      ..error = null
      ..progress = 0;
    _tell();
    await _sendWaiting();
  }

  /// Takes a refused or failed file off the list.
  void dismiss(ReportUpload upload) {
    if (upload.isWaiting) return;
    _uploads.remove(upload);
    unawaited(deleteCopies([upload.file]));
    _tell();
  }

  Future<void> _sendWaiting() async {
    if (_sending) return;
    _sending = true;
    final changed = <({String episodeId, String questionId})>{};
    var added = 0;
    try {
      while (true) {
        final next = _uploads.where((u) => u.isWaiting).firstOrNull;
        if (next == null) break;
        if (!await _send(next)) continue;
        added++;
        changed.add((episodeId: next.episodeId, questionId: next.questionId));
      }
    } finally {
      _sending = false;
    }
    if (added > 0) {
      track('report_files_added', {'files': added});
      for (final at in changed) {
        if (!_disposed) await onChanged?.call(at.episodeId, at.questionId);
      }
    }
  }

  Future<bool> _send(ReportUpload upload) async {
    try {
      final item = await api.add(
        upload.file,
        questionId: upload.questionId,
        episodeId: upload.episodeId,
        onProgress: (sent, total) {
          if (total <= 0) return;
          upload.progress = sent / total;
          _tell();
        },
      );
      if (item == null) throw const FormatException('file without data');
      upload.added = item;
      unawaited(deleteCopies([upload.file]));
      return true;
    } catch (e) {
      upload.error = e;
      return false;
    } finally {
      _tell();
    }
  }

  /// Throws what the server answered when the file stays.
  Future<void> remove(
    String reference, {
    required String questionId,
    required String episodeId,
  }) async {
    if (!_removing.add(reference)) return;
    _tell();
    try {
      await api.remove(reference, questionId: questionId, episodeId: episodeId);
      _removed.add(reference);
      _uploads.removeWhere((u) => u.added?.reference == reference);
      track('report_file_removed', const {});
    } finally {
      _removing.remove(reference);
      _tell();
    }
    if (!_disposed) await onChanged?.call(episodeId, questionId);
  }

  void _tell() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
