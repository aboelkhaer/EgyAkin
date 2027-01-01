import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../app/network/page_reads.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/patient_file_repository.dart';
import '../domain/patient_overview.dart';
import '../domain/patient_summary.dart';

sealed class PatientFileState {
  const PatientFileState();
}

class PatientFileLoading extends PatientFileState {
  const PatientFileLoading();
}

class PatientFileReady extends PatientFileState {
  const PatientFileReady(
    this.overview,
    this.journey, {
    this.summary,
    this.files = const [],
  });

  final PatientOverview overview;
  final List<JourneyItem> journey;

  /// Overview cards; null while the server has no `/summary` (cards hidden).
  final PatientSummary? summary;

  /// Reports & files; empty hides the row.
  final List<PatientFileItem> files;
}

class PatientFileFailed extends PatientFileState {
  const PatientFileFailed({this.refusal});

  /// Null when the file only did not load.
  final PatientRefusal? refusal;
}

class PatientFileCubit extends Cubit<PatientFileState>
    with StopsReads<PatientFileState> {
  PatientFileCubit(this._repository, this.patientId)
    : super(const PatientFileLoading());

  final PatientFileRepository _repository;
  final String patientId;

  /// The file is asked for in turns: an answer that comes after a newer one
  /// is out of date and is not shown.
  int _turn = 0;
  int _shown = 0;

  /// The same, for the list of files: an answer without it keeps the newest.
  List<PatientFileItem> _files = const [];
  int _filesShown = 0;

  /// Reloads in place (after a save): keeps the file on screen, and keeps
  /// the old data if the reload fails. Without [files] their list stays.
  Future<void> refresh({bool files = true}) async {
    if (state is! PatientFileReady) return load();
    final turn = ++_turn;
    try {
      _show(turn, await _fetch(turn, files: files));
    } catch (_) {
      // Keep what is shown.
    }
  }

  Future<void> load() async {
    final turn = ++_turn;
    emit(const PatientFileLoading());
    try {
      _show(turn, await _fetch(turn));
    } catch (e) {
      if (isClosed || turn < _shown) return;
      emit(PatientFileFailed(refusal: PatientRefusal.of(e)));
    }
  }

  void _show(int turn, PatientFileReady ready) {
    if (isClosed || turn < _shown) return;
    _shown = turn;
    emit(ready);
  }

  /// The overview decides; journey, summary and files are side cards: the
  /// file opens without them.
  Future<PatientFileReady> _fetch(int turn, {bool files = true}) async {
    final overview = reading(() => _repository.overview(patientId));
    final journey = _side(
      () => _repository.journey(patientId),
      const <JourneyItem>[],
    );
    final summary = _side<PatientSummary?>(
      () => _repository.summary(patientId),
      null,
    );
    final list = files
        ? _side(
            () => _repository.files(patientId),
            const <PatientFileItem>[],
          )
        : null;
    final result = await overview;
    final shownJourney = await journey;
    final shownSummary = await summary;
    final read = await list;
    if (read != null && turn >= _filesShown) {
      _filesShown = turn;
      _files = read;
    }
    return PatientFileReady(
      result,
      shownJourney,
      summary: shownSummary,
      files: _files,
    );
  }

  Future<T> _side<T>(Future<T> Function() call, T fallback) async {
    try {
      return await reading(call);
    } catch (_) {
      return fallback;
    }
  }
}
