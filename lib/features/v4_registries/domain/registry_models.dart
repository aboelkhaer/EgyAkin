// Planned P3-L1 shapes (no contract fixture yet; read leniently):
// GET v4/registries/mine → data: [{key, name, name_ar, badge, is_lead,
//   counts: {cases, minimum_complete, pending_suggestions,
//   events_this_month}, by_stage: [{key, label, count}], about_path,
//   manage_path}]
// GET v4/patients/{id}/suggestions → data: [{id, group_id, kind, message,
//   label, …}]; POST …/suggestions/accept|dismiss {ids} → {data:
//   {accepted|dismissed: [ids], pending: [same shape]}} (P3-L1 fixtures).

num? _num(dynamic v) => v is num ? v : num.tryParse('${v ?? ''}');

String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

List<T> _list<T>(dynamic raw, T? Function(dynamic) read) =>
    raw is List ? raw.map(read).whereType<T>().toList() : <T>[];

dynamic _data(dynamic body) => body is Map ? body['data'] : null;

class RegistryStageCount {
  const RegistryStageCount({
    required this.key,
    required this.label,
    this.count = 0,
  });

  final String key;
  final String label;
  final int count;

  static RegistryStageCount? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final key = _str(raw['key']);
    if (key == null) return null;
    return RegistryStageCount(
      key: key,
      label: _str(raw['label']) ?? _str(raw['name']) ?? key,
      count: _num(raw['count'])?.toInt() ?? 0,
    );
  }
}

class MyRegistry {
  const MyRegistry({
    required this.key,
    required this.name,
    this.nameAr,
    this.badge,
    this.isLead = false,
    this.cases,
    this.minimumComplete,
    this.pendingSuggestions,
    this.eventsThisMonth,
    this.byStage = const [],
    this.aboutPath,
    this.managePath,
  });

  final String key;
  final String name;
  final String? nameAr;

  /// e.g. "beta" (spec 3.1).
  final String? badge;
  final bool isLead;
  final int? cases;
  final int? minimumComplete;
  final int? pendingSuggestions;
  final int? eventsThisMonth;
  final List<RegistryStageCount> byStage;

  /// Tool page paths; default to the planned `/registries/{key}` pages.
  final String? aboutPath;
  final String? managePath;

  String nameFor(String lang) =>
      lang == 'ar' && nameAr != null ? nameAr! : name;

  /// Cases with no recorded stage; null for a registry without stages.
  int? get withoutStage {
    if (byStage.isEmpty || cases == null) return null;
    final left = cases! - byStage.fold<int>(0, (sum, s) => sum + s.count);
    return left < 0 ? 0 : left;
  }

  String get about => aboutPath ?? '/tools/registries/$key';
  String get manage => managePath ?? '/tools/registries/$key/lead';

  static MyRegistry? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final key = _str(raw['key']);
    final name = _str(raw['name']);
    if (key == null || name == null) return null;
    final counts = raw['counts'] is Map ? raw['counts'] as Map : raw;
    int? n(String k) => _num(counts[k])?.toInt();
    return MyRegistry(
      key: key,
      name: name,
      nameAr: _str(raw['name_ar']),
      badge: _str(raw['badge']),
      isLead: raw['is_lead'] == true,
      cases: n('cases'),
      minimumComplete: n('minimum_complete'),
      pendingSuggestions: n('pending_suggestions'),
      eventsThisMonth: n('events_this_month'),
      byStage: _list(raw['by_stage'], RegistryStageCount.fromJson),
      aboutPath: _str(raw['about_path']),
      managePath: _str(raw['manage_path']),
    );
  }

  static List<MyRegistry> listFromResponse(dynamic body) =>
      _list(_data(body), fromJson);
}

/// One suggested action (add a registry, end one, change the stage). Rows
/// of one trigger share a [groupId] ("Accept both", G12).
class RegistrySuggestion {
  const RegistrySuggestion({
    required this.id,
    required this.message,
    this.groupId,
    this.kind,
    this.label,
    this.classificationKey,
    this.population = false,
  });

  final String id;
  final String message;
  final String? groupId;
  final String? kind;

  /// Short action text for the "Choose…" sheet, e.g. "Add CKD".
  final String? label;

  /// The registry or population it adds (`classification_key`).
  final String? classificationKey;

  /// A population (pregnancy, pediatric…) rather than a registry (spec 6.3).
  final bool population;

  static RegistrySuggestion? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final message = _str(raw['message']);
    if (id == null || message == null) return null;
    return RegistrySuggestion(
      id: id,
      message: message,
      groupId: _str(raw['group_id']),
      kind: _str(raw['kind']),
      label: _str(raw['label']),
      classificationKey: _str(raw['classification_key']),
      population:
          raw['kind'] == 'population' ||
          raw['classification_kind'] == 'population',
    );
  }

  static List<RegistrySuggestion> listFromResponse(dynamic body) =>
      _list(_data(body), fromJson);

  /// `data.pending` of an accept/dismiss answer; null when absent.
  static List<RegistrySuggestion>? pendingFromResponse(dynamic body) {
    final data = _data(body);
    final pending = data is Map ? data['pending'] : null;
    return pending is List ? _list(pending, fromJson) : null;
  }

  /// Rows grouped by [groupId] (a row without one is its own group), in
  /// the server's order.
  static List<List<RegistrySuggestion>> grouped(List<RegistrySuggestion> list) {
    final groups = <String, List<RegistrySuggestion>>{};
    for (final s in list) {
      (groups[s.groupId ?? 'id:${s.id}'] ??= []).add(s);
    }
    return groups.values.toList();
  }
}
