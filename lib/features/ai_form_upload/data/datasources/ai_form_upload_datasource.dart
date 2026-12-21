import 'dart:io';

import 'package:dio/dio.dart';

import '../../../../exports.dart';

abstract class AiFormUploadDatasource {
  Future<AiFormUploadAnalysisModelResponse> uploadFilesForAnalysis({
    required String sectionId,
    required List<File> imageFiles,
    required List<File> attachmentFiles,
    String? patientId,
  });
}

class AiFormUploadDatasourceImpl implements AiFormUploadDatasource {
  final ApiServices _apiServices;

  AiFormUploadDatasourceImpl(this._apiServices);

  @override
  Future<AiFormUploadAnalysisModelResponse> uploadFilesForAnalysis({
    required String sectionId,
    required List<File> imageFiles,
    required List<File> attachmentFiles,
    String? patientId,
  }) async {
    final raw = patientId == null || patientId.isEmpty
        ? await _apiServices.processSectionFiles(
            sectionId,
            await LocalFiles.toMultipartList(imageFiles),
            await LocalFiles.toMultipartList(attachmentFiles),
          )
        : await _forPatient(sectionId, imageFiles, attachmentFiles, patientId);
    return AiFormUploadAnalysisModelResponse(
      extractedText: raw.extractedText,
      data: raw.data,
      checks: raw.checks,
      readingIncomplete: raw.readingIncomplete,
    );
  }

  /// v4: the same request with the saved patient, so the server reads the
  /// values in that patient's context and checks them against the saved
  /// readings.
  Future<ProcessSectionModelResponse> _forPatient(
    String sectionId,
    List<File> imageFiles,
    List<File> attachmentFiles,
    String patientId,
  ) async {
    final dio = await sl<DioFactory>().getDio();
    final formData = FormData()
      ..fields.add(MapEntry('section_id', sectionId))
      ..fields.add(MapEntry('patient_id', patientId));
    for (final image in imageFiles) {
      formData.files.add(
        MapEntry('images[]', await LocalFiles.toMultipart(image)),
      );
    }
    for (final file in attachmentFiles) {
      formData.files.add(
        MapEntry('files[]', await LocalFiles.toMultipart(file)),
      );
    }

    final response = await dio.post<dynamic>(
      ApiEndPoint.processSection,
      data: formData,
      options: Options(contentType: 'multipart/form-data'),
    );

    return ProcessSectionModelResponse.fromJson(
      Map<String, dynamic>.from(response.data as Map),
    );
  }
}
