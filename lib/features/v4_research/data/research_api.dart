import 'package:dio/dio.dart';

import '../../../app/constants/api_end_point.dart';
import '../../../app/services/dio_factory.dart';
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

/// An open study a doctor may join (spec 5.1), e.g. a snapshot campaign.
class OpenStudy {
  const OpenStudy({
    required this.id,
    required this.name,
    this.shortName,
    this.type,
    this.startsAt,
    this.endsAt,
    this.registryName,
    this.registryNameAr,
    this.description,
    this.descriptionAr,
    this.targetN,
    this.extraQuestions = 0,
    this.joined = false,
    this.daysLeftNow,
  });

  final String id;
  final String name;

  /// Shown on the study badge; falls back to [name].
  final String? shortName;

  /// snapshot | observational | ….
  final String? type;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final String? registryName;
  final String? registryNameAr;

  /// What the study is about (P5-L1).
  final String? description;
  final String? descriptionAr;

  String? descriptionFor(String lang) =>
      lang == 'ar' && descriptionAr != null ? descriptionAr : description;
  final int? targetN;

  /// How many extra questions the study adds.
  final int extraQuestions;
  final bool joined;

  String get badge => shortName ?? name;

  String? registryFor(String lang) =>
      lang == 'ar' && registryNameAr != null ? registryNameAr : registryName;

  /// The server's own count, the same everywhere the study is shown.
  final int? daysLeftNow;

  /// Days left with the last day counted (1 on the last day, 0 after it),
  /// or null.
  int? daysLeft([DateTime? now]) {
    if (daysLeftNow != null) return daysLeftNow;
    if (endsAt == null) return null;
    final today = _day(now ?? DateTime.now());
    // Rounded: a day is 23 hours when the clocks change.
    final d = (_day(endsAt!).difference(today).inHours / 24).round() + 1;
    return d < 0 ? 0 : d;
  }

  bool isRunning([DateTime? now]) {
    final today = _day(now ?? DateTime.now());
    if (startsAt != null && _day(startsAt!).isAfter(today)) {
      return false;
    }
    return endsAt == null || !_day(endsAt!).isBefore(today);
  }

  static OpenStudy? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final name = _str(raw['name']);
    if (id == null || name == null) return null;
    final c = raw['classification'];
    final extra = raw['extra_questions'];
    return OpenStudy(
      id: id,
      name: name,
      shortName: _str(raw['short_name']),
      type: _str(raw['type']),
      startsAt: _date(raw['starts_at']),
      endsAt: _date(raw['ends_at']),
      registryName: c is Map ? _str(c['name']) : _str(c),
      registryNameAr: c is Map ? _str(c['name_ar']) : null,
      description: _str(raw['description']),
      descriptionAr: _str(raw['description_ar']),
      targetN: _int(raw['target_n'] ?? raw['target']),
      daysLeftNow: _int(raw['days_left']),
      extraQuestions: extra is List
          ? extra.length
          : _int(raw['extra_questions_count'] ?? extra) ?? 0,
      joined: raw['joined'] == true || raw['is_member'] == true,
    );
  }
}

/// `GET v4/studies/{id}/progress`: counts only, never identity.
class StudyProgress {
  const StudyProgress({
    this.mine = 0,
    this.center = 0,
    this.total = 0,
    this.target,
    this.daysLeft,
  });

  final int mine;
  final int center;
  final int total;
  final int? target;
  final int? daysLeft;

  static StudyProgress fromResponse(dynamic body) {
    final d = _data(body);
    final m = d is Map ? d : const {};
    int n(List<String> keys) {
      for (final k in keys) {
        final v = _int(m[k]);
        if (v != null) return v;
      }
      return 0;
    }

    return StudyProgress(
      mine: n(['mine', 'my_cases']),
      center: n(['center', 'my_center']),
      total: n(['total', 'enrolled']),
      target: _int(m['target'] ?? m['target_n']),
      daysLeft: _int(m['days_left']),
    );
  }
}

/// A saved filter (`v4/cohorts`, scope mine). [definition] holds the same
/// query keys as the patients list filters.
class SavedFilter {
  const SavedFilter({
    required this.id,
    required this.name,
    this.definition = const {},
    this.lastCount,
  });

  final String id;
  final String name;
  final Map<String, Object?> definition;
  final int? lastCount;

  /// The patients list can show it. A filter made of research rules (from
  /// the website) has no list query: opening it would list every patient.
  bool get canOpen => definition.values.any((v) => v != null && '$v' != '');

  SavedFilter copyWith({String? name, int? lastCount}) => SavedFilter(
    id: id,
    name: name ?? this.name,
    definition: definition,
    lastCount: lastCount ?? this.lastCount,
  );

  static SavedFilter? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final name = _str(raw['name']);
    if (id == null || name == null) return null;
    // `query`: the list query as saved (P5-L3); older rows: `definition`.
    final old = raw['definition'];
    final isRules =
        old is Map && (old.containsKey('rules') || old.containsKey('match'));
    final def = raw['query'] ?? (isRules ? null : old);
    return SavedFilter(
      id: id,
      name: name,
      definition: {
        if (def is Map)
          // Booleans go back to the list as 1/0 (it refuses "false").
          for (final e in def.entries)
            '${e.key}': e.value is bool ? (e.value == true ? 1 : 0) : e.value,
      },
      lastCount: _int(raw['last_count'] ?? raw['count']),
    );
  }
}

/// A section the SPSS export can be limited to.
class ExportSection {
  const ExportSection({required this.id, required this.name, this.nameAr});

  final String id;
  final String name;
  final String? nameAr;

  String nameFor(String lang) =>
      lang == 'ar' && nameAr != null ? nameAr! : name;

  static ExportSection? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id'] ?? raw['key']);
    final name = _str(raw['name']);
    if (id == null || name == null) return null;
    return ExportSection(id: id, name: name, nameAr: _str(raw['name_ar']));
  }
}

/// What the doctor picked in the export sheet (spec 5.4).
class SpssExportOptions {
  const SpssExportOptions({
    this.sections,
    this.labsWide = true,
    this.exactDates = true,
    this.filters = const {},
  });

  /// The filters of the Patients page, by id; empty takes every own case.
  final Map<String, Object?> filters;

  /// Null = all variables.
  final List<String>? sections;
  final bool labsWide;
  final bool exactDates;

  Map<String, Object> toJson() => {
    'format': 'spss',
    if (sections != null) 'sections': sections!,
    'labs': labsWide ? 'wide' : 'long',
    'dates': exactDates ? 'exact' : 'relative',
    if (filters.isNotEmpty) 'filters': filters,
  };
}

/// The built package: zip with data .csv, .sps syntax and codebook.
class SpssExportResult {
  const SpssExportResult({
    required this.cases,
    required this.variables,
    this.fileUrl,
    this.datasetId,
    this.version,
    this.label,
    this.sha256,
  });

  final int cases;
  final int variables;
  final String? fileUrl;

  /// The frozen dataset version (P5-L2), e.g. "D12 v3", and its checksum.
  final String? datasetId;
  final int? version;
  final String? label;
  final String? sha256;

  static SpssExportResult fromResponse(dynamic body) {
    final d = _data(body);
    final m = d is Map ? d : const {};
    return SpssExportResult(
      cases: _int(m['cases'] ?? m['rows']) ?? 0,
      variables: _int(m['variables'] ?? m['columns']) ?? 0,
      fileUrl: _str(m['file_url'] ?? m['url']),
      datasetId: _str(m['dataset_id']),
      version: _int(m['version']),
      label: _str(m['label']),
      sha256: _str(m['sha256']),
    );
  }
}

/// Profile → Research (spec 5.8).
class ResearchProfile {
  const ResearchProfile({this.publicationName, this.orcid});

  final String? publicationName;
  final String? orcid;

  static ResearchProfile fromResponse(dynamic body) {
    final d = _data(body);
    final m = d is Map ? d : const {};
    return ResearchProfile(
      publicationName: _str(m['publication_name']),
      orcid: _str(m['orcid']),
    );
  }
}

/// ORCID iD check: 0000-0000-0000-000X with the ISO 7064 11,2 check digit.
bool isValidOrcid(String value) {
  final v = value.trim().toUpperCase();
  if (!RegExp(r'^\d{4}-\d{4}-\d{4}-\d{3}[\dX]$').hasMatch(v)) return false;
  final digits = v.replaceAll('-', '');
  var total = 0;
  for (var i = 0; i < 15; i++) {
    total = (total + int.parse(digits[i])) * 2;
  }
  final result = (12 - total % 11) % 11;
  final check = result == 10 ? 'X' : '$result';
  return digits[15] == check;
}

/// The doctor's research side for P5-F1: open (snapshot) studies, saved
/// filters, own-cases SPSS export and the publication fields. Throws
/// [PatientApiException].
abstract class ResearchApi {
  /// Open studies (joined or not), `GET v4/studies?open=1`.
  Future<List<OpenStudy>> openStudies();

  Future<void> joinStudy(String studyId);

  Future<StudyProgress> studyProgress(String studyId);

  Future<List<SavedFilter>> savedFilters();

  Future<SavedFilter?> saveFilter(String name, Map<String, Object?> query);

  Future<void> renameFilter(String id, String name);

  Future<void> deleteFilter(String id);

  Future<List<ExportSection>> exportSections();

  Future<SpssExportResult> buildSpssExport(SpssExportOptions options);

  Future<ResearchProfile> researchProfile();

  Future<ResearchProfile> saveResearchProfile(ResearchProfile profile);
}

class DioResearchApi implements ResearchApi {
  DioResearchApi(this._dioFactory);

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
  Future<List<OpenStudy>> openStudies() async => _list(
    _data(await _send('GET', '/studies', query: {'open': 1})),
    OpenStudy.fromJson,
  );

  @override
  Future<void> joinStudy(String studyId) =>
      _send('POST', '/studies/$studyId/join');

  @override
  Future<StudyProgress> studyProgress(String studyId) async =>
      StudyProgress.fromResponse(
        await _send('GET', '/studies/$studyId/progress'),
      );

  @override
  Future<List<SavedFilter>> savedFilters() async => _list(
    _data(await _send('GET', '/cohorts', query: {'scope': 'mine'})),
    SavedFilter.fromJson,
  );

  @override
  Future<SavedFilter?> saveFilter(
    String name,
    Map<String, Object?> query,
  ) async => SavedFilter.fromJson(
    _data(
      await _send(
        'POST',
        '/cohorts',
        body: {'name': name, 'scope': 'mine', 'query': query},
      ),
    ),
  );

  @override
  Future<void> renameFilter(String id, String name) =>
      _send('PATCH', '/cohorts/$id', body: {'name': name});

  @override
  Future<void> deleteFilter(String id) => _send('DELETE', '/cohorts/$id');

  @override
  Future<List<ExportSection>> exportSections() async {
    final d = _data(await _send('GET', '/research/me/export'));
    return _list(d is Map ? d['sections'] : d, ExportSection.fromJson);
  }

  @override
  Future<SpssExportResult> buildSpssExport(SpssExportOptions options) async =>
      SpssExportResult.fromResponse(
        await _send('POST', '/research/me/export', body: options.toJson()),
      );

  @override
  Future<ResearchProfile> researchProfile() async =>
      ResearchProfile.fromResponse(await _send('GET', '/me/research-profile'));

  @override
  Future<ResearchProfile> saveResearchProfile(ResearchProfile profile) async =>
      ResearchProfile.fromResponse(
        await _send(
          'PUT',
          '/me/research-profile',
          body: {
            'publication_name': profile.publicationName,
            'orcid': profile.orcid,
          },
        ),
      );
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
