import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
import '../../v4_patient_api/patient_api_exception.dart';

int _int(Object? v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;
int? _intOrNull(Object? v) => v == null ? null : _int(v);
String? _strOrNull(Object? v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

DateTime? _date(Object? v) => v == null ? null : DateTime.tryParse('$v');

/// One AI feature's state for this doctor (`GET v4/me/ai-credits`).
class AiFeatureState {
  const AiFeatureState({
    required this.key,
    required this.name,
    this.enabled = true,
    this.creditCost = 0,
    this.freeLeftToday,
    this.dailyCap,
    this.usedToday = 0,
    this.paused = false,
    this.available = true,
  });

  factory AiFeatureState.fromJson(Map<String, dynamic> j) => AiFeatureState(
    key: '${j['key'] ?? ''}',
    name: '${j['name'] ?? ''}',
    enabled: j['enabled'] != false,
    creditCost: _int(j['credit_cost']),
    freeLeftToday: _intOrNull(j['free_left_today']),
    dailyCap: _intOrNull(j['daily_cap']),
    usedToday: _int(j['used_today']),
    paused: j['paused'] == true,
    available: j['available'] != false,
  );

  final String key;
  final String name;
  final bool enabled;
  final int creditCost;
  final int? freeLeftToday;
  final int? dailyCap;
  final int usedToday;
  final bool paused;
  final bool available;

  /// What one request costs now: free while free uses are left today.
  int get costNow => (freeLeftToday ?? 0) > 0 ? 0 : creditCost;
}

/// One credit movement (newest first).
class AiLedgerRow {
  const AiLedgerRow({
    required this.id,
    required this.delta,
    required this.kind,
    required this.reason,
    this.feature,
    this.patientName,
    this.createdAt,
  });

  factory AiLedgerRow.fromJson(Map<String, dynamic> j) => AiLedgerRow(
    id: _int(j['id']),
    delta: _int(j['delta']),
    kind: '${j['kind'] ?? ''}',
    reason: '${j['reason'] ?? ''}',
    feature: j['feature']?.toString(),
    patientName: j['patient_name']?.toString(),
    createdAt: _date(j['created_at']),
  );

  final int id;
  final int delta;

  /// monthly | earned | granted | purchased
  final String kind;

  /// monthly_allowance | spend | refund | admin_grant | complete_case …
  final String reason;
  final String? feature;

  /// The case it was used for, hidden by the server where the doctor may
  /// not see the name.
  final String? patientName;
  final DateTime? createdAt;
}

/// `GET v4/me/ai-credits`: balance, monthly allowance, earned credits and
/// the history. No prices anywhere (Apple 3.1.1): credits the admin adds
/// just appear.
class AiCredits {
  const AiCredits({
    required this.balance,
    this.monthlyCredits = 0,
    this.allowance = 0,
    this.renewsAt,
    this.earned = 0,
    this.earnedThisMonth = 0,
    this.earnedMonthlyCap,
    this.perCompleteCase = 0,
    this.granted = 0,
    this.paused = false,
    this.features = const [],
    this.ledger = const [],
  });

  factory AiCredits.fromResponse(Object? body) {
    final data = body is Map ? body['data'] : null;
    final j = data is Map
        ? Map<String, dynamic>.from(data)
        : <String, dynamic>{};
    final monthly = j['monthly'] is Map ? j['monthly'] as Map : const {};
    final earned = j['earned'] is Map ? j['earned'] as Map : const {};
    return AiCredits(
      balance: _int(j['balance']),
      monthlyCredits: _int(monthly['credits']),
      allowance: _int(monthly['allowance']),
      renewsAt: _date(monthly['renews_at']),
      earned: _int(earned['credits']),
      earnedThisMonth: _int(earned['this_month']),
      earnedMonthlyCap: _intOrNull(earned['monthly_cap']),
      perCompleteCase: _int(earned['per_complete_case']),
      granted: _int(j['granted']),
      // "open" | a reason when the monthly AI budget is spent.
      paused:
          j['paused'] != null && j['paused'] != 'open' && j['paused'] != false,
      features: [
        for (final f in (j['features'] as List? ?? const []))
          if (f is Map) AiFeatureState.fromJson(Map<String, dynamic>.from(f)),
      ],
      ledger: [
        for (final r in (j['ledger'] as List? ?? const []))
          if (r is Map) AiLedgerRow.fromJson(Map<String, dynamic>.from(r)),
      ],
    );
  }

  final int balance;
  final int monthlyCredits;
  final int allowance;
  final DateTime? renewsAt;
  final int earned;
  final int earnedThisMonth;
  final int? earnedMonthlyCap;
  final int perCompleteCase;
  final int granted;
  final bool paused;
  final List<AiFeatureState> features;
  final List<AiLedgerRow> ledger;

  AiFeatureState? feature(String key) {
    for (final f in features) {
      if (f.key == key) return f;
    }
    return null;
  }
}

/// Why the server refused an AI request (403 no credits, 429 daily cap,
/// 503 budget pause). Manual entry is never blocked.
class AiRefusal implements Exception {
  const AiRefusal({
    required this.code,
    required this.message,
    this.feature,
    this.limit,
  });

  static const noCredits = 'ai_no_credits';
  static const dailyCap = 'ai_daily_cap';
  static const paused = 'ai_paused';

  /// A refusal body (`code` starting with `ai_`), else null.
  static AiRefusal? fromBody(Object? body) {
    if (body is! Map) return null;
    final code = body['code']?.toString();
    if (code == null || !code.startsWith('ai_')) return null;
    return AiRefusal(
      code: code,
      message: '${body['message'] ?? ''}',
      feature: body['feature']?.toString(),
      limit: _intOrNull(body['limit']),
    );
  }

  final String code;

  /// The server's own message, in the user's language.
  final String message;
  final String? feature;
  final int? limit;

  @override
  String toString() => 'AiRefusal($code)';
}

/// One section of a v4 consultation answer.
class AiSection {
  const AiSection({required this.key, required this.title, required this.body});

  factory AiSection.fromJson(Map<String, dynamic> j) => AiSection(
    key: '${j['key'] ?? ''}',
    title: '${j['title'] ?? ''}',
    body: '${j['body'] ?? ''}',
  );

  /// The answer to the doctor's own question, first when one was asked.
  static const answer = 'answer';

  static const keys = [
    'summary',
    'possible_causes',
    'tests_to_consider',
    'points_for_doctor',
  ];

  /// The English titles the server writes into the stored text answer.
  static const titles = {
    answer: 'Answer to your question',
    'summary': 'Summary',
    'possible_causes': 'Possible causes to consider',
    'tests_to_consider': 'Tests to consider',
    'points_for_doctor': 'Points for the treating doctor',
  };

  final String key;
  final String title;
  final String body;

  /// The sections of a v4 text answer (history keeps only the text:
  /// "Summary\n…\n\nPossible causes to consider\n…"), or null for a v3
  /// answer that is not in that shape.
  static List<AiSection>? parseText(String text) {
    final lines = text.replaceAll('\r\n', '\n').split('\n');
    final found = <String, List<String>>{};
    String? current;
    for (final line in lines) {
      final hit = titles.entries
          .where((e) => e.value == line.trim())
          .map((e) => e.key)
          .firstOrNull;
      if (hit != null && !found.containsKey(hit)) {
        current = hit;
        found[hit] = [];
      } else if (current != null) {
        found[current]!.add(line);
      } else if (line.trim().isNotEmpty) {
        return null;
      }
    }
    if (!keys.every(found.containsKey)) return null;
    return [
      for (final k in [if (found.containsKey(answer)) answer, ...keys])
        AiSection(key: k, title: titles[k]!, body: found[k]!.join('\n').trim()),
    ];
  }
}

/// A v4 consultation answer (`POST v4/AIconsultation/{id}` → consultation).
class AiConsultation {
  const AiConsultation({
    this.id,
    required this.cached,
    required this.sections,
    this.asked,
    this.createdAt,
  });

  factory AiConsultation.fromResponse(Object? body) {
    final map = body is Map ? body : const {};
    final c = map['consultation'] is Map
        ? map['consultation'] as Map
        : const {};
    var sections = [
      for (final s in (c['sections'] as List? ?? const []))
        if (s is Map) AiSection.fromJson(Map<String, dynamic>.from(s)),
    ];
    if (sections.isEmpty) {
      sections = AiSection.parseText('${map['response'] ?? ''}') ?? const [];
    }
    return AiConsultation(
      id: _intOrNull(c['id']),
      cached: c['cached'] == true,
      sections: sections,
      asked: _strOrNull(c['asked']),
      createdAt: _date(c['created_at']),
    );
  }

  final int? id;

  /// Served from the saved answer: no credit spent.
  final bool cached;
  final List<AiSection> sections;

  /// The question the doctor typed, if any.
  final String? asked;
  final DateTime? createdAt;
}

abstract class AiApi {
  Future<AiCredits> credits();

  /// The AI's view of the case, and its answer to [question] when the
  /// doctor typed one. Throws [AiRefusal] when refused,
  /// [PatientApiException] otherwise.
  Future<AiConsultation> consult(String patientId, {String? question});
}

class DioAiApi implements AiApi {
  DioAiApi(this._dioFactory);

  final DioFactory _dioFactory;

  static String get _base => '${ApiEndPoint.baseUrl}/api/v4';

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final dio = await _dioFactory.getDio();
    try {
      final response = await dio.request<dynamic>(
        '$_base$path',
        data: body,
        options: Options(method: method),
      );
      return response.data;
    } on DioException catch (e) {
      final refusal = AiRefusal.fromBody(e.response?.data);
      if (refusal != null) throw refusal;
      throw PatientApiException.fromDio(e);
    }
  }

  @override
  Future<AiCredits> credits() async =>
      AiCredits.fromResponse(await _send('GET', '/me/ai-credits'));

  @override
  Future<AiConsultation> consult(String patientId, {String? question}) async =>
      AiConsultation.fromResponse(
        await _send(
          'POST',
          '/AIconsultation/${Uri.encodeComponent(patientId)}',
          body: question == null ? null : {'question': question},
        ),
      );
}
