import '../../v4_patient_api/patient_api_models.dart' show Observation;

/// Reads, corrects and deletes the saved readings of one patient.
abstract class ReadingsApi {
  Future<List<Observation>> readings(String questionId);

  /// Returns the save warning, if any.
  Future<String?> update(String id, Map<String, dynamic> changes);

  Future<void> delete(String id);
}
