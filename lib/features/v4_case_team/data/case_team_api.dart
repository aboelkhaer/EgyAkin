import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../../v4_patient_api/patient_api_models.dart';

/// A doctor as a request names them.
class CaseColleague {
  const CaseColleague({
    required this.id,
    required this.name,
    this.image,
    this.specialty,
    this.workplace,
  });

  final String id;
  final String name;
  final String? image;
  final String? specialty;
  final String? workplace;

  /// What tells two doctors of the same name apart.
  String get detail => [?specialty, ?workplace].join(' · ');

  static CaseColleague? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    final name = _text(raw['name']);
    if (id == null || name == null) return null;
    return CaseColleague(
      id: id,
      name: name,
      image: _text(raw['image']),
      specialty: _text(raw['specialty']),
      workplace: _text(raw['workingplace']),
    );
  }
}

enum TeamRequestKind {
  /// The case's doctor invites a colleague to its team.
  invite,

  /// The case's doctor gives the case to a colleague.
  handover,

  /// A doctor asks the case's doctor to let them in.
  ask,

  /// A doctor asks for a case that has no doctor; an administrator answers.
  takeover,
}

class TeamRequest {
  const TeamRequest({
    required this.id,
    required this.kind,
    this.message,
    this.createdAt,
    this.from,
    this.to,
    this.card,
  });

  final String id;
  final TeamRequestKind kind;
  final String? message;
  final DateTime? createdAt;
  final CaseColleague? from;

  /// Null for [TeamRequestKind.takeover].
  final CaseColleague? to;

  /// The case, without the patient's identity.
  final PatientCard? card;

  static TeamRequest? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _text(raw['id']);
    final kind = TeamRequestKind.values.asNameMap()['${raw['type']}'];
    if (id == null || kind == null) return null;
    return TeamRequest(
      id: id,
      kind: kind,
      message: _text(raw['message']),
      createdAt: DateTime.tryParse('${raw['created_at']}')?.toLocal(),
      from: CaseColleague.fromJson(raw['from']),
      to: CaseColleague.fromJson(raw['to']),
      card: PatientCard.fromJson(raw['card']),
    );
  }

  static List<TeamRequest> listFrom(dynamic raw) => [
    if (raw is List)
      for (final item in raw) ?TeamRequest.fromJson(item),
  ];
}

/// What waits for the doctor's answer, and what they sent and still waits.
typedef CaseRequests = ({List<TeamRequest> waiting, List<TeamRequest> sent});

/// Who follows a case. Nobody gets into a file before the other side says yes.
/// Throws [PatientApiException]; its message is the server's own reason. The
/// texts answered are the server's too, in the doctor's language.
abstract class CaseTeamApi {
  Future<CaseRequests> requests();

  /// What still waits about one case (its doctor or an administrator).
  Future<List<TeamRequest>> about(String patientId);

  Future<String> offer(
    String patientId, {
    required TeamRequestKind kind,
    required String colleagueId,
  });

  /// Asks to join the case, or for the case when it has no doctor.
  Future<String> ask(String patientId, {String? message});

  Future<String> accept(String requestId);
  Future<String> decline(String requestId);

  /// Takes back a request the doctor sent.
  Future<String> cancel(String requestId);

  /// Takes a doctor off the team; their own id leaves it.
  Future<void> remove(String patientId, String memberId);
}

class DioCaseTeamApi implements CaseTeamApi {
  DioCaseTeamApi(this._dioFactory);

  final DioFactory _dioFactory;

  Future<dynamic> _send(String method, String path, {Object? body}) async {
    final dio = await _dioFactory.getDio();
    try {
      final response = await dio.request<dynamic>(
        '${ApiEndPoint.baseUrl}/api/v4$path',
        data: body,
        options: Options(method: method),
      );
      return response.data;
    } on DioException catch (e) {
      throw PatientApiException.fromDio(e);
    }
  }

  Future<String> _say(String method, String path, {Object? body}) async {
    final answer = await _send(method, path, body: body);
    return answer is Map ? _text(answer['message']) ?? '' : '';
  }

  @override
  Future<CaseRequests> requests() async {
    final body = await _send('GET', '/case-requests');
    final data = body is Map ? body['data'] : null;
    if (data is! Map) throw const PatientApiException(PatientApiFailure.failed);
    return (
      waiting: TeamRequest.listFrom(data['waiting']),
      sent: TeamRequest.listFrom(data['sent']),
    );
  }

  @override
  Future<List<TeamRequest>> about(String patientId) async {
    final body = await _send('GET', '/patients/$patientId/team-requests');
    return TeamRequest.listFrom(body is Map ? body['data'] : null);
  }

  @override
  Future<String> offer(
    String patientId, {
    required TeamRequestKind kind,
    required String colleagueId,
  }) => _say(
    'POST',
    '/patients/$patientId/team-requests',
    body: {'type': kind.name, 'user_id': int.tryParse(colleagueId)},
  );

  @override
  Future<String> ask(String patientId, {String? message}) => _say(
    'POST',
    '/patients/$patientId/team-requests',
    body: {'type': 'ask', 'message': ?_text(message)},
  );

  @override
  Future<String> accept(String requestId) =>
      _say('POST', '/case-requests/$requestId/accept');

  @override
  Future<String> decline(String requestId) =>
      _say('POST', '/case-requests/$requestId/decline');

  @override
  Future<String> cancel(String requestId) =>
      _say('DELETE', '/case-requests/$requestId');

  @override
  Future<void> remove(String patientId, String memberId) =>
      _send('DELETE', '/patients/$patientId/contributors/$memberId');
}

String? _text(Object? value) {
  final text = '${value ?? ''}'.trim();
  return text.isEmpty ? null : text;
}
