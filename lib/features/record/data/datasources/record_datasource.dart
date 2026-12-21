import 'dart:io';
import 'package:dio/dio.dart';

import '../../../../exports.dart';

abstract class RecordDataSource {
  Future<ProcessSectionModelResponse> processSection({
    required String sectionId,
    required File audioFile,
    String? language,
    String? patientId,
  });

  Future<ProcessSectionModelResponse> processSectionImages({
    required String sectionId,
    required List<File> imageFiles,
  });
}

class RecordDataSourceImpl implements RecordDataSource {
  final ApiServices _apiServices;

  RecordDataSourceImpl(this._apiServices);

  @override
  Future<ProcessSectionModelResponse> processSection({
    required String sectionId,
    required File audioFile,
    String? language,
    String? patientId,
  }) async {
    if (language == null) {
      return await _apiServices.processSection(
          sectionId, await LocalFiles.toMultipart(audioFile));
    }

    // v4: the doctor's language choice ('' = auto-detect).
    final dio = await sl<DioFactory>().getDio();
    final formData = FormData()
      ..fields.add(MapEntry('section_id', sectionId))
      ..fields.add(MapEntry('language', language))
      ..files.add(MapEntry('audio', await LocalFiles.toMultipart(audioFile)));
    // v4: the saved patient, so the values are read in their context
    // (admission date, saved readings) and checked against them.
    if (patientId != null && patientId.isNotEmpty) {
      formData.fields.add(MapEntry('patient_id', patientId));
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

  @override
  Future<ProcessSectionModelResponse> processSectionImages({
    required String sectionId,
    required List<File> imageFiles,
  }) async {
    final dio = await sl<DioFactory>().getDio();
    final formData = FormData()
      ..fields.add(MapEntry('section_id', sectionId));

    for (final image in imageFiles) {
      formData.files.add(
        MapEntry('images[]', await LocalFiles.toMultipart(image)),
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
