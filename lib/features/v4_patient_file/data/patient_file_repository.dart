import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../domain/patient_overview.dart';
import '../domain/patient_summary.dart';

abstract class PatientFileRepository {
  Future<PatientOverview> overview(String patientId);
  Future<List<JourneyItem>> journey(String patientId);

  /// Overview cards (`/summary`, G25).
  Future<PatientSummary> summary(String patientId);

  /// Reports & files (`/files`, G26).
  Future<List<PatientFileItem>> files(String patientId);
}

class DioPatientFileRepository implements PatientFileRepository {
  DioPatientFileRepository(this._dioFactory);

  final DioFactory _dioFactory;

  @override
  Future<PatientOverview> overview(String patientId) async {
    final dio = await _dioFactory.getDio();
    final response = await dio.get<dynamic>(ApiEndPoint.patientFile(patientId));
    return PatientOverview.fromResponse(response.data);
  }

  @override
  Future<List<JourneyItem>> journey(String patientId) async {
    final dio = await _dioFactory.getDio();
    final response = await dio.get<dynamic>(
      ApiEndPoint.patientJourney(patientId),
    );
    return JourneyItem.listFromResponse(response.data);
  }

  @override
  Future<PatientSummary> summary(String patientId) async {
    final dio = await _dioFactory.getDio();
    final response = await dio.get<dynamic>(
      ApiEndPoint.patientSummary(patientId),
    );
    return PatientSummary.fromResponse(response.data);
  }

  @override
  Future<List<PatientFileItem>> files(String patientId) async {
    final dio = await _dioFactory.getDio();
    final response = await dio.get<dynamic>(
      ApiEndPoint.patientFiles(patientId),
    );
    return PatientFileItem.listFromResponse(response.data);
  }
}
