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
  });

  final String id;
  final String name;
  final List<StudyGroup> groups;

  static MemberStudy? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final name = _str(raw['name']);
    if (id == null || name == null) return null;
    return MemberStudy(
      id: id,
      name: name,
      groups: _list(raw['groups'], StudyGroup.fromJson),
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
    final label = _str(raw['label']);
    if (label == null) return null;
    return EligibilityRule(
      label: label,
      result: switch (raw['result']) {
        'meets' => RuleResult.meets,
        'fails' => RuleResult.fails,
        _ => RuleResult.missing,
      },
      exclusion: raw['kind'] == 'exclusion',
      place: AnswerPlace.fromJson({'patient_id': ?patientId, ...raw}),
    );
  }
}

/// The server's pre-check: eligible | ineligible | unknown (missing data).
class Eligibility {
  const Eligibility({this.result = 'unknown', this.rules = const []});

  final String result;
  final List<EligibilityRule> rules;

  bool get eligible => result == 'eligible';

  static Eligibility fromResponse(dynamic body, [String? patientId]) {
    final d = _data(body);
    final m = d is Map ? d : const {};
    return Eligibility(
      result: _str(m['result']) ?? 'unknown',
      rules: _list(m['rules'], (r) => EligibilityRule.fromJson(r, patientId)),
    );
  }
}

enum VisitState { done, next, later }

class StudyVisit {
  const StudyVisit({
    required this.id,
    required this.name,
    this.dueAt,
    this.doneAt,
  });

  final String id;
  final String name;
  final DateTime? dueAt;
  final DateTime? doneAt;

  static StudyVisit? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    if (id == null) return null;
    return StudyVisit(
      id: id,
      name: _str(raw['name']) ?? _str(raw['key']) ?? id,
      dueAt: _date(raw['due_at']),
      doneAt: _date(raw['done_at']),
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

  bool get isActive => status == 'enrolled' || status == 'screening';

  /// Done ones, then the first open one is next, the rest later.
  VisitState stateOf(StudyVisit v) {
    if (v.doneAt != null) return VisitState.done;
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
        await _send(
          'GET',
          '/studies/$studyId/eligibility',
          query: {'patient_id': patientId},
        ),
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
      if (anyway) 'enrol_anyway': true,
    },
  );

  @override
  Future<void> complete(String studyId, String patientId) => _send(
    'PATCH',
    '/studies/$studyId/patients/$patientId',
    body: {'status': 'completed'},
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
    body: {'status': 'withdrawn', 'reason': reason, 'keep_data': keepData},
  );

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
      query: {
        'study_id': studyId,
        'study_visit_id': ?visitId,
        'episode': ?episodeId,
      },
    ),
  );
}
