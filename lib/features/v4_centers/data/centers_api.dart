import '../../v4_patient_api/patient_api_models.dart' as v4;
import '../../v4_patient_api/patient_api_v4.dart';

/// The calls P2-F8 needs (centers, invites, studies, data assistant).
/// Shapes are assumed until P2-L6 and P2-L12 land; see patient_api_v4.dart.
abstract class CentersApi {
  Future<List<v4.Center>> centers({String? search});
  Future<v4.Center?> requestCenter({
    required String name,
    String? governorate,
    String? city,
  });
  Future<v4.MyCenters> myCenters();
  Future<v4.MyCenters> setMainCenter(String centerId);
  Future<v4.CenterInvite> centerInvite(String token);
  Future<v4.Center?> acceptCenterInvite(String token);

  Future<List<v4.Study>> studies();
  Future<v4.Study?> createStudy({
    required String name,
    required String type,
    String? supervisorName,
  });
  Future<v4.Study?> tagStudy(String studyId, String patientId);

  Future<v4.AssistantStatus> assistantStatus();
  Future<v4.AssistantStatus> setSupervisor(String doctorId);
  Future<List<v4.SupervisorDoctor>> searchSupervisors(String search);
}

class PatientApiCenters implements CentersApi {
  PatientApiCenters(this._api);

  final PatientApiV4 _api;

  @override
  Future<List<v4.Center>> centers({String? search}) =>
      _api.centers(search: search);

  @override
  Future<v4.Center?> requestCenter({
    required String name,
    String? governorate,
    String? city,
  }) => _api.requestCenter(name: name, governorate: governorate, city: city);

  @override
  Future<v4.MyCenters> myCenters() => _api.myCenters();

  @override
  Future<v4.MyCenters> setMainCenter(String centerId) =>
      _api.setMainCenter(centerId);

  @override
  Future<v4.CenterInvite> centerInvite(String token) =>
      _api.centerInvite(token);

  @override
  Future<v4.Center?> acceptCenterInvite(String token) =>
      _api.acceptCenterInvite(token);

  @override
  Future<List<v4.Study>> studies() => _api.studies();

  @override
  Future<v4.Study?> createStudy({
    required String name,
    required String type,
    String? supervisorName,
  }) => _api.createStudy(
    name: name,
    type: type,
    supervisorName: supervisorName,
  );

  @override
  Future<v4.Study?> tagStudy(String studyId, String patientId) =>
      _api.tagStudy(studyId, patientId);

  @override
  Future<v4.AssistantStatus> assistantStatus() => _api.assistantStatus();

  @override
  Future<v4.AssistantStatus> setSupervisor(String doctorId) =>
      _api.setSupervisor(doctorId);

  @override
  Future<List<v4.SupervisorDoctor>> searchSupervisors(String search) =>
      _api.searchSupervisors(search);
}

/// The signed-in doctor's assistant status. Fetched fresh on each screen
/// (no cache, so a sign-out never leaks one doctor's state to the next).
/// A failure reads as "not an assistant".
abstract final class AssistantSession {
  static Future<v4.AssistantStatus> of(CentersApi api) => api
      .assistantStatus()
      .catchError((Object _) => v4.AssistantStatus.none);
}
