import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../v4_patient_api/patient_api_exception.dart';

/// Notification categories (spec 5.9), in screen order. Translation keys.
const kNotificationCategories = <(String key, String label)>[
  ('weekly_digest', 'Weekly digest'),
  ('monthly_report', 'Monthly report'),
  ('data_queries', 'Data queries'),
  ('study_updates', 'Study updates'),
  ('community', 'Community'),
  ('chats', 'Chats'),
  ('consultations', 'Consultations'),
  ('achievements', 'Achievements'),
];

/// Categories about patients or studies, which a community account never gets.
const _doctorCategories = {
  'monthly_report',
  'data_queries',
  'study_updates',
  'consultations',
};

List<(String key, String label)> notificationCategoriesFor({
  required bool communityOnly,
}) => [
  for (final category in kNotificationCategories)
    if (!communityOnly || !_doctorCategories.contains(category.$1)) category,
];

const kNotificationChannels = ['push', 'email'];

/// What the doctor turned on, per category and channel. Missing = on.
class NotificationPreferences {
  const NotificationPreferences([this._values = const {}]);

  final Map<String, bool> _values;

  static String _id(String category, String channel) => '$category.$channel';

  bool isOn(String category, String channel) =>
      _values[_id(category, channel)] ?? true;

  NotificationPreferences withValue(
    String category,
    String channel,
    bool enabled,
  ) => NotificationPreferences({..._values, _id(category, channel): enabled});

  /// Accepts `data: [{category, channel, enabled}]` or
  /// `data: {category: {push: bool, email: bool}}`.
  static NotificationPreferences fromResponse(dynamic body) {
    final data = body is Map ? body['data'] : null;
    final values = <String, bool>{};
    final rows = data is Map && data['preferences'] is List
        ? data['preferences'] as List
        : data;
    if (rows is List) {
      for (final r in rows) {
        if (r is! Map) continue;
        final category = r['category']?.toString();
        // P5-L7: one row per category, {category, push, email}.
        if (category != null && r['channel'] == null) {
          for (final c in kNotificationChannels) {
            if (r[c] is bool) values[_id(category, c)] = r[c] as bool;
          }
          continue;
        }
        final channel = r['channel']?.toString();
        if (category == null || channel == null) continue;
        values[_id(category, channel)] = r['enabled'] != false;
      }
    } else if (rows is Map) {
      for (final e in rows.entries) {
        final channels = e.value;
        if (channels is! Map) continue;
        for (final c in channels.entries) {
          values[_id('${e.key}', '${c.key}')] = c.value != false;
        }
      }
    }
    return NotificationPreferences(values);
  }
}

/// A contributor certificate (spec 5.7).
class Certificate {
  const Certificate({
    required this.code,
    this.kind,
    this.periodFrom,
    this.periodTo,
    this.cases,
    this.completeCases,
    this.qualityPct,
    this.issuedAt,
    this.revokedAt,
    this.pdfUrl,
    this.checkUrl,
  });

  final String code;
  final String? kind;
  final DateTime? periodFrom;
  final DateTime? periodTo;
  final int? cases;
  final int? completeCases;
  final int? qualityPct;
  final DateTime? issuedAt;
  final DateTime? revokedAt;
  final String? pdfUrl;

  /// Public check page, `egyakin.com/certificates/{code}`.
  final String? checkUrl;

  bool get isRevoked => revokedAt != null;

  static DateTime? _date(dynamic v) =>
      v == null ? null : DateTime.tryParse(v.toString());

  static int? _int(dynamic v) =>
      v is num ? v.round() : int.tryParse('${v ?? ''}');

  static Certificate? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final code = raw['code']?.toString();
    if (code == null || code.isEmpty) return null;
    return Certificate(
      code: code,
      kind: raw['kind']?.toString(),
      periodFrom: _date(raw['period_from']),
      periodTo: _date(raw['period_to']),
      cases: _int(raw['cases']),
      completeCases: _int(raw['complete_cases']),
      qualityPct: _int(raw['quality_pct']),
      issuedAt: _date(raw['issued_at']),
      revokedAt: _date(raw['revoked_at']),
      pdfUrl: raw['pdf_url']?.toString(),
      checkUrl: raw['check_url']?.toString(),
    );
  }
}

/// My certificates, the progress to the rule and the opt-in.
class CertificateStatus {
  const CertificateStatus({
    this.certificates = const [],
    this.completeCases = 0,
    this.requiredCases = 10,
    this.minCompleteness = 80,
    this.eligible = false,
    this.publicContributor = false,
  });

  final List<Certificate> certificates;
  final int completeCases;
  final int requiredCases;
  final int minCompleteness;

  /// The rule is met and a certificate can be requested.
  final bool eligible;

  /// "Show my name on the public contributors page" (default off).
  final bool publicContributor;

  /// The newest certificate, if any.
  Certificate? get latest => certificates.isEmpty ? null : certificates.first;

  CertificateStatus copyWith({
    List<Certificate>? certificates,
    bool? publicContributor,
    bool? eligible,
  }) => CertificateStatus(
    certificates: certificates ?? this.certificates,
    completeCases: completeCases,
    requiredCases: requiredCases,
    minCompleteness: minCompleteness,
    eligible: eligible ?? this.eligible,
    publicContributor: publicContributor ?? this.publicContributor,
  );

  static CertificateStatus fromResponse(dynamic body) {
    final data = body is Map ? body['data'] : null;
    final map = data is Map ? data : const {};
    final list = data is List
        ? data
        : map['certificates'] is List
        ? map['certificates'] as List
        : const [];
    final progress = map['progress'] is Map ? map['progress'] as Map : map;
    int n(dynamic v, int fallback) => Certificate._int(v) ?? fallback;
    return CertificateStatus(
      certificates: list
          .map(Certificate.fromJson)
          .whereType<Certificate>()
          .toList(),
      completeCases: n(progress['complete_cases'], 0),
      requiredCases: n(progress['required_cases'], 10),
      minCompleteness: n(progress['min_completeness'], 80),
      eligible: progress['eligible'] == true,
      publicContributor: map['public_contributor'] == true,
    );
  }
}

/// A short training (spec 5.10).
class TrainingQuestion {
  const TrainingQuestion({
    required this.id,
    required this.question,
    this.questionAr,
    required this.options,
    this.optionsAr = const [],
  });

  final String id;
  final String question;
  final String? questionAr;
  final List<String> options;
  final List<String> optionsAr;

  String textFor(String lang) =>
      lang == 'ar' && (questionAr?.isNotEmpty ?? false)
      ? questionAr!
      : question;

  List<String> optionsFor(String lang) =>
      lang == 'ar' && optionsAr.length == options.length ? optionsAr : options;

  static List<String> _strings(dynamic v) =>
      v is List ? v.map((e) => '$e').toList() : const [];

  static TrainingQuestion? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final options = _strings(raw['options']);
    if (options.length < 2) return null;
    return TrainingQuestion(
      id: '${raw['id']}',
      question: '${raw['question'] ?? ''}',
      questionAr: raw['question_ar']?.toString(),
      options: options,
      optionsAr: _strings(raw['options_ar']),
    );
  }
}

class Training {
  const Training({
    required this.key,
    required this.title,
    this.titleAr,
    this.videoUrl,
    this.required = false,
    this.completed = false,
    this.questions = const [],
  });

  final String key;
  final String title;
  final String? titleAr;
  final String? videoUrl;

  /// Must be done before this doctor's first v4 case (setting on, active,
  /// not done yet).
  final bool required;
  final bool completed;
  final List<TrainingQuestion> questions;

  String titleFor(String lang) =>
      lang == 'ar' && (titleAr?.isNotEmpty ?? false) ? titleAr! : title;

  static Training? fromResponse(dynamic body) {
    final data = body is Map ? body['data'] : null;
    if (data is! Map) return null;
    final completed = data['completed'] == true || data['passed_at'] != null;
    final required =
        data['required'] == true ||
        (data['active'] != false &&
            data['required_before_first_case'] == true &&
            !completed);
    return Training(
      key: '${data['key'] ?? ''}',
      title: '${data['title'] ?? ''}',
      titleAr: data['title_ar']?.toString(),
      videoUrl: data['video_url']?.toString(),
      required: required && !completed,
      completed: completed,
      questions: (data['questions'] is List ? data['questions'] as List : [])
          .map(TrainingQuestion.fromJson)
          .whereType<TrainingQuestion>()
          .toList(),
    );
  }
}

/// The server's answer to the doctor's choices.
class TrainingResult {
  const TrainingResult({
    required this.passed,
    required this.score,
    this.correct = const {},
  });

  final bool passed;

  /// Right answers, 0–100.
  final int score;

  /// Question id → the right option's index (shown when not passed).
  final Map<String, int> correct;

  static TrainingResult fromResponse(dynamic body) {
    final data = body is Map ? body['data'] : null;
    final map = data is Map ? data : const {};
    final correct = map['correct'];
    return TrainingResult(
      passed: map['passed'] == true,
      score: Certificate._int(map['score']) ?? 0,
      correct: {
        if (correct is Map)
          for (final e in correct.entries)
            '${e.key}': Certificate._int(e.value) ?? -1,
      },
    );
  }
}

/// The doctor's own research side: notifications (5.9), certificate and
/// opt-in (5.7), training (5.10). Throws [PatientApiException].
abstract class ResearchMeApi {
  Future<NotificationPreferences> notificationPreferences();

  Future<void> setNotificationPreference(
    String category,
    String channel,
    bool enabled,
  );

  Future<CertificateStatus> certificates();

  /// Asks for a certificate once the rule is met.
  Future<Certificate?> requestCertificate();

  Future<void> setPublicContributor(bool value);

  Future<Training?> training(String key);

  Future<TrainingResult> answerTraining(String key, Map<String, int> answers);
}

class DioResearchMeApi implements ResearchMeApi {
  DioResearchMeApi(this._dioFactory);

  final DioFactory _dioFactory;

  static String get _base => '${ApiEndPoint.baseUrl}/api/v4';

  Future<dynamic> _send(String method, String path, {Object? body}) async {
    final dio = await _dioFactory.getDio();
    try {
      final response = await dio.request<dynamic>(
        '$_base$path',
        data: body,
        options: Options(method: method),
      );
      return response.data;
    } on DioException catch (e) {
      throw PatientApiException.fromDio(e);
    }
  }

  @override
  Future<NotificationPreferences> notificationPreferences() async =>
      NotificationPreferences.fromResponse(
        await _send('GET', '/notification-preferences'),
      );

  @override
  Future<void> setNotificationPreference(
    String category,
    String channel,
    bool enabled,
  ) => _send(
    'PUT',
    '/notification-preferences',
    body: {
      'preferences': [
        {'category': category, channel: enabled},
      ],
    },
  );

  @override
  Future<CertificateStatus> certificates() async =>
      CertificateStatus.fromResponse(await _send('GET', '/certificates'));

  @override
  Future<Certificate?> requestCertificate() async {
    final body = await _send('POST', '/certificates');
    return Certificate.fromJson(body is Map ? body['data'] : null);
  }

  @override
  Future<void> setPublicContributor(bool value) => _send(
    'PUT',
    '/me/public-contributor',
    body: {'public_contributor': value},
  );

  @override
  Future<Training?> training(String key) async =>
      Training.fromResponse(await _send('GET', '/trainings/$key'));

  @override
  Future<TrainingResult> answerTraining(
    String key,
    Map<String, int> answers,
  ) async => TrainingResult.fromResponse(
    await _send('POST', '/trainings/$key', body: {'answers': answers}),
  );
}
