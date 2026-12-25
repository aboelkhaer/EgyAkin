import 'package:dio/dio.dart' show DioException;
import 'package:flutter_bloc/flutter_bloc.dart';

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

  /// Why the file is closed to this doctor, in the server's words: trying
  /// again can't help. Null when it only did not load.
  final String? refusal;
}

class PatientFileCubit extends Cubit<PatientFileState> {
  PatientFileCubit(this._repository, this.patientId)
    : super(const PatientFileLoading());

  final PatientFileRepository _repository;
  final String patientId;

  /// Reloads in place (after a save): keeps the file on screen, and keeps
  /// the old data if the reload fails.
  Future<void> refresh() async {
    if (state is! PatientFileReady) return load();
    try {
      final ready = await _fetch();
      if (!isClosed) emit(ready);
    } catch (_) {
      // Keep what is shown.
    }
  }

  Future<void> load() async {
    emit(const PatientFileLoading());
    try {
      final ready = await _fetch();
      if (!isClosed) emit(ready);
    } catch (e) {
      if (!isClosed) emit(PatientFileFailed(refusal: _refusal(e)));
    }
  }

  static String? _refusal(Object error) {
    if (error is! DioException) return null;
    final e = PatientApiException.fromDio(error);
    return switch (e.failure) {
      PatientApiFailure.forbidden || PatientApiFailure.notFound => e.message,
      _ => null,
    };
  }

  /// The overview decides; journey, summary and files are side cards: the
  /// file opens without them.
  Future<PatientFileReady> _fetch() async {
    final overview = _repository.overview(patientId);
    final journey = _side(
      () => _repository.journey(patientId),
      const <JourneyItem>[],
    );
    final summary = _side<PatientSummary?>(
      () => _repository.summary(patientId),
      null,
    );
    final files = _side(
      () => _repository.files(patientId),
      const <PatientFileItem>[],
    );
    final result = await overview;
    return PatientFileReady(
      result,
      await journey,
      summary: await summary,
      files: await files,
    );
  }

  static Future<T> _side<T>(Future<T> Function() call, T fallback) async {
    try {
      return await call();
    } catch (_) {
      return fallback;
    }
  }
}
