import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../v4_form/domain/form_models.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import 'my_research_api.dart' show AnswerPlace;

int? _int(dynamic v) => v is num ? v.round() : int.tryParse('${v ?? ''}');

String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

DateTime? _date(dynamic v) => v == null ? null : DateTime.tryParse('$v');

dynamic _data(dynamic body) => body is Map ? body['data'] : null;

List<T> _list<T>(dynamic raw, T? Function(dynamic) parse) =>
    raw is List ? raw.map(parse).whereType<T>().toList() : <T>[];

class StudyGroup {
  const StudyGroup({required this.id, required this.name});

  final String id;
  final String name;

  static StudyGroup? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final name = _str(raw['name']);
    if (id == null || name == null) return null;
    return StudyGroup(id: id, name: name);
  }
}

/// A study I am a member of (can enrol into).
class MemberStudy {
  const MemberStudy({
    required this.id,
    required this.name,
    this.groups = const [],
    this.consentRequired = true,
  });

  final String id;
  final String name;
  final List<StudyGroup> groups;

  /// The study needs the patient's consent to enrol (P5-L6).
  final bool consentRequired;

  static MemberStudy? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final name = _str(raw['name']);
    if (id == null || name == null) return null;
    return MemberStudy(
      id: id,
      name: name,
      groups: _list(raw['groups'], StudyGroup.fromJson),
      consentRequired: raw['consent_required'] != false,
    );
  }
}

enum RuleResult { meets, fails, missing }

class EligibilityRule {
  const EligibilityRule({
    required this.label,
    required this.result,
    this.exclusion = false,
    this.place,
  });

  final String label;
  final RuleResult result;
  final bool exclusion;

  /// Where the missing answer is ("Go to the missing answer").
  final AnswerPlace? place;

  static EligibilityRule? fromJson(dynamic raw, [String? patientId]) {
    if (raw is! Map) return null;
    final label = _str(raw['label']) ?? _ruleLabel(raw);
    if (label == null) return null;
    final exclusion = raw['kind'] == 'exclusion';
    // P5-L6: `holds` true/false/null (null: the answer is missing). An
    // exclusion that holds keeps the patient out.
    final holds = raw['holds'];
    return EligibilityRule(
      label: label,
      result: holds is bool
          ? (holds != exclusion ? RuleResult.meets : RuleResult.fails)
          : switch (raw['result']) {
              'meets' => RuleResult.meets,
              'fails' => RuleResult.fails,
              _ => RuleResult.missing,
            },
      exclusion: raw['kind'] == 'exclusion',
      place: AnswerPlace.fromJson({'patient_id': ?patientId, ...raw}),
    );
  }

  /// "eGFR < 15" from {question, operator, value}.
  static String? _ruleLabel(Map raw) {
    final q = _str(raw['question']);
    if (q == null) return null;
    final op = switch (raw['operator']) {
      'equals' || 'eq' || 'in' => '=',
      'not_equals' || 'ne' || 'not_in' => '≠',
      'lt' => '<',
      'lte' => '≤',
      'gt' => '>',
      'gte' => '≥',
      final o => _str(o),
    };
    final v = raw['value'];
    final value = v is List ? v.join(', ') : _str(v);
    return [q, ?op, ?value].join(' ');
  }
}

/// The server's pre-check: eligible | ineligible | unknown (missing data).
class Eligibility {
  const Eligibility({
    this.result = 'unknown',
    this.rules = const [],
    this.alreadyEnrolled = false,
    this.enrolmentStatus,
  });

  final String result;

  /// The patient is already in this study (`already_enrolled`), with the
  /// enrolment's status (active, completed, withdrawn).
  final bool alreadyEnrolled;
  final String? enrolmentStatus;
  final List<EligibilityRule> rules;

  bool get eligible => result == 'eligible';

  static Eligibility fromResponse(dynamic body, [String? patientId]) {
    final d = _data(body);
    final m = d is Map ? d : const {};
    return Eligibility(
      result: _str(m['result']) ?? 'unknown',
      alreadyEnrolled: m['already_enrolled'] == true,
      enrolmentStatus: _str(m['enrolment_status']),
      rules: _list(m['rules'], (r) => EligibilityRule.fromJson(r, patientId)),
    );
  }
}

enum VisitState { done, next, later, overdue }

class StudyVisit {
  const StudyVisit({
    required this.id,
    required this.name,
    this.dueAt,
    this.doneAt,
    this.state,
  });

  final String id;
  final String name;
  final DateTime? dueAt;
  final DateTime? doneAt;

  /// The server's state (P5-L6): done | due | upcoming | overdue |
  /// unscheduled.
  final String? state;

  static StudyVisit? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    if (id == null) return null;
    return StudyVisit(
      id: id,
      name: _str(raw['name']) ?? _str(raw['key']) ?? id,
      dueAt: _date(raw['due_at']),
      doneAt: _date(raw['done_at']),
      state: _str(raw['state']),
    );
  }
}

/// This patient in one study (spec 5.2 tile).
class StudyEnrolment {
  const StudyEnrolment({
    required this.studyId,
    required this.name,
    this.group,
    this.status = 'enrolled',
    this.enrolledAt,
    this.consent = false,
    this.eligibility,
    this.enrolled,
    this.target,
    this.visits = const [],
    this.keepsData = true,
  });

  final String studyId;
  final String name;
  final String? group;

  /// screening | enrolled | completed | withdrawn | lost_to_follow_up.
  final String status;
  final DateTime? enrolledAt;
  final bool consent;
  final String? eligibility;
  final int? enrolled;
  final int? target;
  final List<StudyVisit> visits;

  /// After a withdrawal: the data collected so far may still be seen.
  final bool keepsData;

  bool get isActive => status == 'enrolled' || status == 'screening';

  bool get isWithdrawn => status == 'withdrawn';

  /// The server still answers the study's form (read-only once it ended).
  bool get canOpenForm => !isWithdrawn || keepsData;

  /// Done ones, then the first open one is next, the rest later.
  VisitState stateOf(StudyVisit v) {
    if (v.doneAt != null || v.state == 'done') return VisitState.done;
    switch (v.state) {
      case 'overdue':
        return VisitState.overdue;
      case 'due':
        return VisitState.next;
      case 'upcoming' || 'unscheduled':
        return VisitState.later;
    }
    final next = visits.where((x) => x.doneAt == null).firstOrNull;
    return next?.id == v.id ? VisitState.next : VisitState.later;
  }

  static StudyEnrolment? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final s = raw['study'];
    final id = _str(s is Map ? s['id'] : raw['study_id']);
    final name = _str(s is Map ? s['name'] : raw['name']);
    if (id == null || name == null) return null;
    final g = raw['group'];
    final counter = raw['counter'];
    return StudyEnrolment(
      studyId: id,
      name: name,
      group: g is Map ? _str(g['name']) : _str(g),
      status: _str(raw['status']) ?? 'enrolled',
      enrolledAt: _date(raw['enrolled_at']),
      consent: raw['consent'] == true || raw['consent_id'] != null,
      eligibility: _str(raw['eligibility']),
      enrolled: counter is Map ? _int(counter['enrolled']) : null,
      target: counter is Map ? _int(counter['target']) : null,
      visits: _list(raw['visits'], StudyVisit.fromJson),
      keepsData: raw['withdrawal_keeps_data'] == true,
    );
  }

  static List<StudyEnrolment> listFromResponse(dynamic body) =>
      _list(_data(body), fromJson);
}

/// Studies on the patient file (spec 5.2). Throws [PatientApiException].
abstract class StudiesApi {
  /// Studies I am a member of, `GET v4/studies?member=1`.
  Future<List<MemberStudy>> memberStudies();

  Future<List<StudyEnrolment>> enrolments(String patientId);

  Future<Eligibility> eligibility(String studyId, String patientId);

  Future<void> enrol(
    String studyId,
    String patientId, {
    String? groupId,
    required bool consent,
    bool anyway = false,
  });

  Future<void> complete(String studyId, String patientId);

  Future<void> withdraw(
    String studyId,
    String patientId, {
    required String reason,
    required bool keepData,
  });

  /// `PATCH studies/{id}/visits/{visit} {done}` (P5-L6).
  Future<void> markVisit(String studyId, String visitId, bool done);

  /// The generic form limited to the study's variables, at one visit.
  Future<PatientForm> studyForm(
    String patientId,
    String studyId, {
    String? visitId,
    String? episodeId,
  });
}

class DioStudiesApi implements StudiesApi {
  DioStudiesApi(this._dioFactory);

  final DioFactory _dioFactory;

  static String get _base => '${ApiEndPoint.baseUrl}/api/v4';

  Future<dynamic> _send(
    String method,
    String path, {
    Object? body,
    Map<String, dynamic>? query,
  }) async {
    final dio = await _dioFactory.getDio();
    try {
      final response = await dio.request<dynamic>(
        '$_base$path',
        data: body,
        queryParameters: query,
        options: Options(method: method),
      );
      return response.data;
    } on DioException catch (e) {
      throw PatientApiException.fromDio(e);
    }
  }

  @override
  Future<List<MemberStudy>> memberStudies() async => _list(
    _data(await _send('GET', '/studies', query: {'member': 1})),
    MemberStudy.fromJson,
  );

  @override
  Future<List<StudyEnrolment>> enrolments(String patientId) async =>
      StudyEnrolment.listFromResponse(
        await _send('GET', '/patients/$patientId/studies'),
      );

  @override
  Future<Eligibility> eligibility(String studyId, String patientId) async =>
      Eligibility.fromResponse(
        await _send('GET', '/studies/$studyId/patients/$patientId/eligibility'),
        patientId,
      );

  @override
  Future<void> enrol(
    String studyId,
    String patientId, {
    String? groupId,
    required bool consent,
    bool anyway = false,
  }) => _send(
    'POST',
    '/studies/$studyId/patients',
    body: {
      'patient_id': patientId,
      'group_id': ?groupId,
      'consent': consent,
      if (consent) 'consent_method': 'verbal',
    },
  );

  @override
  Future<void> complete(String studyId, String patientId) => _send(
    'PATCH',
    '/studies/$studyId/patients/$patientId',
    body: {'action': 'complete'},
  );

  @override
  Future<void> withdraw(
    String studyId,
    String patientId, {
    required String reason,
    required bool keepData,
  }) => _send(
    'PATCH',
    '/studies/$studyId/patients/$patientId',
    body: {'action': 'withdraw', 'reason': reason, 'keeps_data': keepData},
  );

  @override
  Future<void> markVisit(String studyId, String visitId, bool done) =>
      _send('PATCH', '/studies/$studyId/visits/$visitId', body: {'done': done});

  @override
  Future<PatientForm> studyForm(
    String patientId,
    String studyId, {
    String? visitId,
    String? episodeId,
  }) async => PatientForm.fromResponse(
    await _send(
      'GET',
      '/patients/$patientId/form',
      query: {'study_id': studyId, 'visit_id': ?visitId, 'episode': ?episodeId},
    ),
  );
}
