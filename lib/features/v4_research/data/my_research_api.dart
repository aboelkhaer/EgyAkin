import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../v4_form/domain/form_models.dart' show FormValues, PatientForm;
import '../../v4_patient_api/patient_api_exception.dart';

int? _int(dynamic v) => v is num ? v.round() : int.tryParse('${v ?? ''}');

String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

DateTime? _date(dynamic v) => v == null ? null : DateTime.tryParse('$v');

dynamic _data(dynamic body) => body is Map ? body['data'] : null;

List<T> _list<T>(dynamic raw, T? Function(dynamic) parse) =>
    raw is List ? raw.map(parse).whereType<T>().toList() : <T>[];

/// Where a "Fix" opens: the patient file at one question.
class AnswerPlace {
  const AnswerPlace({
    required this.patientId,
    this.episodeId,
    this.sectionId,
    this.questionId,
  });

  /// The Outcome section (section 8, question 79 on every server) of the
  /// patient's main episode.
  const AnswerPlace.outcome(this.patientId)
    : episodeId = null,
      sectionId = '8',
      questionId = '79';

  final String patientId;
  final String? episodeId;
  final String? sectionId;
  final String? questionId;

  /// Enough to open the form at the question; its section is looked up when
  /// the server does not name it.
  bool get isExact => episodeId != null && questionId != null;

  static AnswerPlace? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final patient = _str(raw['patient_id']);
    if (patient == null) return null;
    return AnswerPlace(
      patientId: patient,
      episodeId: _str(raw['episode_id']),
      sectionId: _str(raw['section_id']),
      questionId: _str(raw['question_id']),
    );
  }
}

/// One of my cases that needs something: the answer to open, with the name
/// and number its doctor knows it by.
class ResearchCase {
  const ResearchCase({required this.place, this.name, this.number});

  final AnswerPlace place;
  final String? name;

  /// The number of the file (or of the registry); null when there is none.
  final String? number;

  /// "Sara Ali · 1042": what the doctor knows the case by; null when the
  /// server names neither.
  String? get title => _caseTitle(name, number);

  static ResearchCase? fromJson(dynamic raw) {
    final place = AnswerPlace.fromJson(raw);
    if (place == null) return null;
    return ResearchCase(
      place: place,
      name: _str(raw['name'] ?? raw['patient_name']),
      number: _str(raw['number'] ?? raw['patient_number']),
    );
  }
}

String? _caseTitle(String? name, String? number) {
  final parts = [?name, ?number];
  return parts.isEmpty ? null : parts.join(' · ');
}

/// A study I am in, with its counter (X of Y).
class MyStudy {
  const MyStudy({
    required this.id,
    required this.name,
    this.myCases = 0,
    this.enrolled = 0,
    this.target,
    this.status = 'active',
  });

  final String id;
  final String name;
  final int myCases;
  final int enrolled;
  final int? target;

  /// draft | pending_approval | active | closed | archived.
  final String status;

  static MyStudy? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final name = _str(raw['name']);
    if (id == null || name == null) return null;
    return MyStudy(
      id: id,
      name: name,
      myCases: _int(raw['my_cases'] ?? raw['mine']) ?? 0,
      enrolled: _int(raw['enrolled'] ?? raw['total']) ?? 0,
      target: _int(raw['target'] ?? raw['target_n']),
      status: _str(raw['status']) ?? 'active',
    );
  }
}

/// A paper that used my cases.
class MyPaper {
  const MyPaper({required this.title, this.journal, this.year, this.url});

  final String title;
  final String? journal;
  final int? year;
  final String? url;

  static MyPaper? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final title = _str(raw['title']);
    if (title == null) return null;
    return MyPaper(
      title: title,
      journal: _str(raw['journal']),
      year: _int(raw['year']),
      url: _str(raw['url']),
    );
  }
}

/// `GET v4/research/me`: my own numbers only.
class MyResearch {
  const MyResearch({
    this.cases = 0,
    this.completeCases = 0,
    this.completenessPct = 0,
    this.points = 0,
    this.openQueries = 0,
    this.studies = const [],
    this.papers = const [],
  });

  final int cases;
  final int completeCases;
  final int completenessPct;
  final int points;
  final int openQueries;
  final List<MyStudy> studies;
  final List<MyPaper> papers;

  bool get isNew => cases == 0;

  static MyResearch fromResponse(dynamic body) {
    final d = _data(body);
    final m = d is Map ? d : const {};
    return MyResearch(
      cases: _int(m['cases']) ?? 0,
      completeCases: _int(m['complete_cases']) ?? 0,
      completenessPct: _int(m['completeness_pct'] ?? m['completeness']) ?? 0,
      points: _int(m['points']) ?? 0,
      openQueries: _int(m['open_queries']) ?? 0,
      studies: _list(m['studies'], MyStudy.fromJson),
      papers: _list(m['papers'], MyPaper.fromJson),
    );
  }
}

/// One data-quality issue type with how many of my cases have it.
class QualityIssue {
  const QualityIssue({
    required this.type,
    required this.label,
    this.labelAr,
    this.count = 0,
    this.first,
    this.cases = const [],
  });

  final String type;
  final String label;
  final String? labelAr;
  final int count;

  /// The first case to fix.
  final AnswerPlace? first;

  /// My cases that have it, the first ones when there are very many.
  final List<ResearchCase> cases;

  String labelFor(String lang) =>
      lang == 'ar' && labelAr != null ? labelAr! : label;

  static QualityIssue? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final type = _str(raw['type']);
    if (type == null) return null;
    return QualityIssue(
      type: type,
      label: _str(raw['label']) ?? type,
      labelAr: _str(raw['label_ar']),
      count: _int(raw['count']) ?? 0,
      first: AnswerPlace.fromJson(raw['first']),
      cases: _list(raw['cases'], ResearchCase.fromJson),
    );
  }

  static List<QualityIssue> listFromResponse(dynamic body) {
    final d = _data(body);
    return _list(
      d is Map ? d['issues'] : d,
      fromJson,
    ).where((i) => i.count > 0).toList();
  }
}

/// A data query on one of my answers (a lead asks, I reply or fix).
class DataQuery {
  const DataQuery({
    required this.id,
    required this.text,
    required this.place,
    this.instanceId,
    this.askedBy,
    this.question,
    this.value,
    this.createdAt,
    this.patientName,
    this.patientNumber,
  });

  final String id;
  final String text;
  final AnswerPlace place;
  final String? patientName;
  final String? patientNumber;

  /// "Sara Ali · 1042"; null when the server names neither.
  String? get caseTitle => _caseTitle(patientName, patientNumber);

  /// The record of a repeating section it asks about, if any.
  final String? instanceId;
  final String? askedBy;

  /// The question's text and the value asked about, as the server shows.
  final String? question;
  final String? value;
  final DateTime? createdAt;

  static DataQuery? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final text = _str(raw['text'] ?? raw['message']);
    final place = AnswerPlace.fromJson(raw);
    if (id == null || text == null || place == null) return null;
    final by = raw['asked_by'];
    return DataQuery(
      id: id,
      text: text,
      place: place,
      instanceId: _str(raw['instance_id']),
      askedBy: by is Map ? _str(by['name']) : _str(by),
      question: _str(raw['question']),
      value: _str(FormValues.texts(raw['value']).join(', ')),
      createdAt: _date(raw['created_at']),
      patientName: _str(raw['patient_name']),
      patientNumber: _str(raw['patient_number']),
    );
  }
}

/// One change of an answer (spec 5.3). [value] is null when this user
/// may not see it.
class AnswerRevision {
  const AnswerRevision({
    this.value,
    this.hidden = false,
    this.state,
    this.who,
    this.at,
    this.source = 'manual',
    this.episodeId,
  });

  /// The answer as text; readings stay JSON (`[{timestamp, value}, …]`) for
  /// the screen to write as value and date.
  final String? value;
  final bool hidden;

  /// answered | unknown | not_assessed | … (null when hidden).
  final String? state;
  final String? who;
  final DateTime? at;

  /// manual | ai_draft | query_fix | migration | ….
  final String source;

  /// The episode the answer belongs to; null at patient level.
  final String? episodeId;

  /// The server sends each reading of a list as its own JSON text.
  static String? _value(dynamic v) {
    if (v is! List) return _str(v);
    final items = [
      for (final e in v) e is String && e.startsWith('{') ? _decoded(e) : e,
    ];
    return items.any((e) => e is Map) ? jsonEncode(items) : items.join(', ');
  }

  static Object? _decoded(String text) {
    try {
      return jsonDecode(text);
    } on FormatException {
      return text;
    }
  }

  static AnswerRevision? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final v = raw['value'];
    final by = raw['by'] ?? raw['who'];
    return AnswerRevision(
      value: _value(v),
      hidden: raw['hidden'] == true || raw['value_hidden'] == true,
      state: _str(raw['state']),
      who: by is Map ? _str(by['name']) : _str(by),
      at: _date(raw['at'] ?? raw['created_at']),
      source: _str(raw['source']) ?? 'manual',
      episodeId: _str(raw['episode_id']),
    );
  }

  static List<AnswerRevision> listFromResponse(dynamic body) =>
      _list(_data(body), fromJson);
}

/// My research (spec 5.6), data queries and answer history (5.3).
/// Throws [PatientApiException].
abstract class MyResearchApi {
  Future<MyResearch> me();

  Future<List<QualityIssue>> quality();

  Future<List<DataQuery>> openQueries();

  Future<void> replyQuery(String id, String reply);

  /// The new value goes through the normal save on the server
  /// (source query_fix). It replaces the stored answer, so a lab list is
  /// sent whole.
  Future<void> fixQuery(String id, Object value);

  /// The form the answer sits in: its question and the value stored now.
  Future<PatientForm> form(String patientId, String? episodeId);

  Future<List<AnswerRevision>> answerHistory(
    String patientId,
    String questionId,
  );
}

class DioMyResearchApi implements MyResearchApi {
  DioMyResearchApi(this._dioFactory);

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
  Future<MyResearch> me() async =>
      MyResearch.fromResponse(await _send('GET', '/research/me'));

  @override
  Future<List<QualityIssue>> quality() async =>
      QualityIssue.listFromResponse(await _send('GET', '/research/me/quality'));

  @override
  Future<List<DataQuery>> openQueries() async => _list(
    _data(await _send('GET', '/queries', query: {'status': 'open'})),
    DataQuery.fromJson,
  );

  @override
  Future<void> replyQuery(String id, String reply) =>
      _send('PATCH', '/queries/$id', body: {'action': 'reply', 'reply': reply});

  @override
  Future<void> fixQuery(String id, Object value) =>
      _send('PATCH', '/queries/$id', body: {'action': 'fix', 'value': value});

  @override
  Future<PatientForm> form(String patientId, String? episodeId) async =>
      PatientForm.fromResponse(
        await _send(
          'GET',
          '/patients/$patientId/form',
          query: {'episode': ?episodeId},
        ),
      );

  @override
  Future<List<AnswerRevision>> answerHistory(
    String patientId,
    String questionId,
  ) async => AnswerRevision.listFromResponse(
    await _send('GET', '/patients/$patientId/answers/$questionId/history'),
  );
}
