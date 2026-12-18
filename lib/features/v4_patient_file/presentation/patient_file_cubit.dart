import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/patient_file_repository.dart';
import '../domain/patient_overview.dart';

sealed class PatientFileState {
  const PatientFileState();
}

class PatientFileLoading extends PatientFileState {
  const PatientFileLoading();
}

class PatientFileReady extends PatientFileState {
  const PatientFileReady(this.overview, this.journey);

  final PatientOverview overview;
  final List<JourneyItem> journey;
}

class PatientFileFailed extends PatientFileState {
  const PatientFileFailed();
}

class PatientFileCubit extends Cubit<PatientFileState> {
  PatientFileCubit(this._repository, this.patientId)
    : super(const PatientFileLoading());

  final PatientFileRepository _repository;
  final String patientId;

  Future<void> load() async {
    emit(const PatientFileLoading());
    try {
      final overview = _repository.overview(patientId);
      // The journey is a side card: the file opens without it.
      final journey = _repository
          .journey(patientId)
          .catchError((Object _) => const <JourneyItem>[]);
      final result = await overview;
      if (isClosed) return;
      emit(PatientFileReady(result, await journey));
    } catch (_) {
      if (!isClosed) emit(const PatientFileFailed());
    }
  }
}
