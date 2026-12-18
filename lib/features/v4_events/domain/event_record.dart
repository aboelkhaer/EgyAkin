import '../../v4_form/domain/form_models.dart';

String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

/// One record of a repeating section (an infection, a transfusion …):
/// `GET v4/patients/{id}/episodes/{e}/instances?section=` (P3-L2, assumed
/// shape: `{id, section_id, occurred_at, sort, answers}`; answers as a map
/// of question id → answer, or a list with `question_id`).
class EventRecord {
  const EventRecord({
    required this.id,
    this.occurredAt,
    this.sort = 0,
    this.answers = const {},
  });

  final String id;
  final DateTime? occurredAt;
  final int sort;
  final Map<String, FormAnswer> answers;

  static EventRecord? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    if (id == null) return null;
    final answers = <String, FormAnswer>{};
    final a = raw['answers'];
    if (a is Map) {
      a.forEach((k, v) {
        final answer = FormAnswer.fromJson(v);
        if (answer != null) answers['$k'] = answer;
      });
    } else if (a is List) {
      for (final item in a) {
        if (item is! Map) continue;
        final qid = _str(item['question_id']);
        final answer = FormAnswer.fromJson(item);
        if (qid != null && answer != null) answers[qid] = answer;
      }
    }
    return EventRecord(
      id: id,
      occurredAt: DateTime.tryParse('${raw['occurred_at'] ?? ''}'),
      sort: int.tryParse('${raw['sort'] ?? ''}') ?? 0,
      answers: answers,
    );
  }

  static EventRecord? fromResponse(dynamic body) =>
      fromJson(body is Map ? body['data'] : null);

  static List<EventRecord> listFromResponse(dynamic body) {
    final data = body is Map ? body['data'] : null;
    if (data is! List) return const [];
    return data.map(fromJson).whereType<EventRecord>().toList();
  }
}

/// The calls the records card needs; [PatientApiV4] backs it in the app.
abstract class EventRecordsApi {
  Future<List<EventRecord>> records(String episodeId, String sectionId);
  Future<EventRecord?> addRecord(
    String episodeId,
    String sectionId,
    DateTime occurredAt,
  );
  Future<void> updateRecord(String recordId, DateTime occurredAt);
  Future<void> deleteRecord(String recordId);

  /// The batch answers save; each item carries `instance_id`.
  Future<AnswersSaveResult> saveAnswers(List<Map<String, dynamic>> items);
}
