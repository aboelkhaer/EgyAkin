import 'package:shared_preferences/shared_preferences.dart';

/// The draft still waiting for review on a patient, so the doctor can leave
/// while the AI works (or close the app) and come back to it (spec 4.1).
abstract class PendingAiDraftStore {
  Future<String?> read(String patientId);
  Future<void> write(String patientId, String draftId);
  Future<void> clear(String patientId);
}

class PrefsPendingAiDraftStore implements PendingAiDraftStore {
  const PrefsPendingAiDraftStore();

  static String _key(String patientId) => 'v4_ai_draft_$patientId';

  @override
  Future<String?> read(String patientId) async =>
      (await SharedPreferences.getInstance()).getString(_key(patientId));

  @override
  Future<void> write(String patientId, String draftId) async =>
      (await SharedPreferences.getInstance()).setString(
        _key(patientId),
        draftId,
      );

  @override
  Future<void> clear(String patientId) async =>
      (await SharedPreferences.getInstance()).remove(_key(patientId));
}

class MemoryPendingAiDraftStore implements PendingAiDraftStore {
  final Map<String, String> ids = {};

  @override
  Future<String?> read(String patientId) async => ids[patientId];

  @override
  Future<void> write(String patientId, String draftId) async =>
      ids[patientId] = draftId;

  @override
  Future<void> clear(String patientId) async => ids.remove(patientId);
}
