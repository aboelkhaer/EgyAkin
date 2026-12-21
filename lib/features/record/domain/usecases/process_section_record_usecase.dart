import 'dart:io';

import 'package:dartz/dartz.dart';

import '../../../../exports.dart';
import '../repositories/record_repo.dart';

class ProcessSectionRecordParams {
  final String sectionId;
  final File audioFile;

  /// v4 voice language code ('' = auto); null keeps the old request.
  final String? language;

  /// The saved patient the recording is about (v4): the server reads the
  /// values in that patient's context. Null for a patient not saved yet.
  final String? patientId;

  ProcessSectionRecordParams({
    required this.sectionId,
    required this.audioFile,
    this.language,
    this.patientId,
  });
}

class ProcessSectionRecordUsecase
    implements BaseUseCase<ProcessSectionRecordParams, ProcessSectionModelResponse> {
  final RecordRepository _recordRepository;

  ProcessSectionRecordUsecase(this._recordRepository);

  @override
  Future<Either<Failure, ProcessSectionModelResponse>> execute(
      ProcessSectionRecordParams input) {
    return _recordRepository.processSection(
      sectionId: input.sectionId,
      audioFile: input.audioFile,
      language: input.language,
      patientId: input.patientId,
    );
  }
}
