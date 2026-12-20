import 'package:egy_akin/features/all_doctors_patients/data/export_status_api.dart';
import 'package:egy_akin/features/all_doctors_patients/data/models/export_patients_model_response.dart';
import 'package:egy_akin/features/all_doctors_patients/domain/usecases/patients_list_page_input.dart';

import '../../../../exports.dart';

abstract class AllDoctorsPatientsDataSource {
  Future<GetAllDoctorsPatientsModelResponse> getAllDoctorPatients(
    PatientsListPageInput input,
  );

  Future<ApplyPatientFiltersModelResponse> applyPatientsFilters(
    Map<String, dynamic> map,
    int page,
  );
  Future<ExportPatientsModelResponse> exportFilteredPatients(
    Map<String, dynamic> map,
  );
}

class AllDoctorsPatientsDataSourceImpl implements AllDoctorsPatientsDataSource {
  final ApiServices _apiServices;

  /// Finishes a queued v4 export; null keeps the answer as it is.
  final ExportStatusApi? _exportStatus;

  AllDoctorsPatientsDataSourceImpl(this._apiServices, [this._exportStatus]);

  @override
  Future<GetAllDoctorsPatientsModelResponse> getAllDoctorPatients(
    PatientsListPageInput input,
  ) async {
    return await _apiServices.getAllPatients(
      input.page,
      input.sort,
      input.direction,
    );
  }

  @override
  Future<ApplyPatientFiltersModelResponse> applyPatientsFilters(
      Map<String, dynamic> map, int page) async {
    return await _apiServices.applyPatientFilters(map, page);
  }

  @override
  Future<ExportPatientsModelResponse> exportFilteredPatients(
    Map<String, dynamic> map,
  ) async {
    final answer = await _apiServices.exportFilteredPatients(map);
    // v4 queues big exports (202 + export_id): wait for the file here, so
    // the screen keeps its spinner and then gets `fileUrl` as always.
    final id = answer.exportId;
    final status = _exportStatus;
    if (answer.fileUrl == null && id != null && status != null) {
      return status.wait(id, patientCount: answer.patientCount);
    }
    return answer;
  }
}
