// Models for the v4 patient API (P2-L1 contract fixtures in
// test/fixtures/api/v4/contract). Episodes and the overview are in
// v4_patient_file/domain/patient_overview.dart.

import '../v4_add_patient/domain/national_id_person.dart';
import '../v4_form/domain/reading_moment.dart';
import '../v4_patient_file/domain/patient_overview.dart';

num? _num(dynamic v) => v is num ? v : num.tryParse('${v ?? ''}');

String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

DateTime? _date(dynamic v) => DateTime.tryParse('${v ?? ''}');

List<T> _list<T>(dynamic raw, T? Function(dynamic) read) =>
    raw is List ? raw.map(read).whereType<T>().toList() : <T>[];

dynamic _data(dynamic body) => body is Map ? body['data'] : null;

class Center {
  const Center({
    required this.id,
    required this.name,
    this.nameAr,
    this.governorate,
    this.city,
    this.verified = false,
  });

  final String id;
  final String name;
  final String? nameAr;
  final String? governorate;
  final String? city;
  final bool verified;

  String nameFor(String languageCode) =>
      languageCode == 'ar' && nameAr != null ? nameAr! : name;

  static Center? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final name = _str(raw['name']);
    if (id == null || name == null) return null;
    return Center(
      id: id,
      name: name,
      nameAr: _str(raw['name_ar']),
      governorate: _str(raw['governorate']),
      city: _str(raw['city']),
      verified: raw['verified'] == true,
    );
  }

  static Center? fromResponse(dynamic body) => fromJson(_data(body));

  static List<Center> listFromResponse(dynamic body) =>
      _list(_data(body), fromJson);
}

class PageMeta {
  const PageMeta({this.currentPage = 1, this.lastPage = 1, this.total});

  final int currentPage;
  final int lastPage;
  final int? total;

  bool get hasMore => currentPage < lastPage;

  static PageMeta fromJson(dynamic raw) => raw is Map
      ? PageMeta(
          currentPage: _num(raw['current_page'])?.toInt() ?? 1,
          lastPage: _num(raw['last_page'])?.toInt() ?? 1,
          total: _num(raw['total'])?.toInt(),
        )
      : const PageMeta();
}

/// One row of `GET v4/patients`.
class PatientListItem {
  const PatientListItem({
    required this.id,
    required this.isOwner,
    this.name,
    this.age,
    this.gender,
    this.hospital,
    this.updatedAt,
    this.episodes = const [],
    this.completeness,
    this.followUpDate,
    this.followUpDue = false,
    this.studyBadges = const [],
    this.isMarked = false,
    this.submitted = false,
    this.hasOutcome = false,
    this.caseStatus,
    this.outcomeMissing = false,
    this.ownerId,
    this.ownerName,
    this.lastEgfr,
    this.nextSectionId,
  });

  /// Where "Resume" goes on: the first section with a required answer
  /// missing; null when none is.
  final int? nextSectionId;

  /// On the viewer's Marked list.
  final bool isMarked;
  final bool submitted;
  final bool hasOutcome;

  /// `draft`, `submitted` or `follow_up_due`.
  final String? caseStatus;
  final bool outcomeMissing;
  final String? ownerId;
  final String? ownerName;

  /// Only sent with `with_egfr=1`.
  final num? lastEgfr;

  /// Short names of the studies the case is enrolled in (`studies`:
  /// [{id, name, short_name}]); absent means none.
  final List<String> studyBadges;

  final String id;
  final bool isOwner;
  final String? name;
  final int? age;
  final String? gender;
  final String? hospital;
  final DateTime? updatedAt;
  final List<PatientEpisode> episodes;
  final EpisodeCompleteness? completeness;
  final DateTime? followUpDate;
  final bool followUpDue;

  static PatientListItem? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    if (id == null) return null;
    final followUp = raw['follow_up'];
    final owner = raw['owner'];
    final egfr = raw['last_egfr'];
    final next = raw['next_section'];
    return PatientListItem(
      isMarked: raw['is_marked'] == true,
      submitted: raw['submitted'] == true,
      hasOutcome: raw['has_outcome'] == true,
      caseStatus: _str(raw['case_status']),
      outcomeMissing: raw['outcome_missing'] == true,
      ownerId: owner is Map ? _str(owner['id']) : null,
      ownerName: owner is Map ? _str(owner['name']) : null,
      lastEgfr: egfr is Map ? _num(egfr['value']) : null,
      nextSectionId: next is Map ? _num(next['id'])?.toInt() : null,
      id: id,
      isOwner: raw['is_owner'] == true,
      name: _str(raw['name']),
      age: _num(raw['age'])?.toInt(),
      gender: _str(raw['gender']),
      hospital: _str(raw['hospital']),
      updatedAt: _date(raw['updated_at']),
      episodes: _list(raw['episodes'], PatientEpisode.fromJson),
      completeness: EpisodeCompleteness.fromJson(raw['completeness']),
      followUpDate: followUp is Map ? _date(followUp['date']) : null,
      followUpDue: followUp is Map && followUp['due'] == true,
      studyBadges: _list(
        raw['studies'],
        (s) => s is Map ? _str(s['short_name']) ?? _str(s['name']) : null,
      ),
    );
  }
}

class PatientListPage {
  const PatientListPage({required this.items, required this.meta});

  final List<PatientListItem> items;
  final PageMeta meta;

  factory PatientListPage.fromResponse(dynamic body) => PatientListPage(
    items: _list(_data(body), PatientListItem.fromJson),
    meta: PageMeta.fromJson(body is Map ? body['meta'] : null),
  );
}

/// A file found by ID, without identity (lookup and the 409 duplicate).
class PatientCard {
  const PatientCard({
    required this.patientId,
    this.maskedName,
    this.age,
    this.gender,
    this.classifications = const [],
    this.ownerName,
    this.center,
    this.isOnCareTeam = false,
    this.isOwner = false,
    this.canOpen = true,
    this.hasDoctor = true,
    this.hasAsked = false,
  });

  final String patientId;
  final String? maskedName;
  final int? age;
  final String? gender;
  final List<String> classifications;
  final String? ownerName;
  final Center? center;
  final bool isOnCareTeam;

  /// The doctor's own case: [maskedName] is the full name then.
  final bool isOwner;

  /// False: the file is closed to the doctor, who can only ask for it. A
  /// server that doesn't say leaves it to the file itself.
  final bool canOpen;

  /// False when the case's doctor left EGYAKIN or gave it up.
  final bool hasDoctor;

  /// The doctor asked for this case and still waits.
  final bool hasAsked;

  static PatientCard? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['patient_id']);
    if (id == null) return null;
    final owner = raw['owner'];
    return PatientCard(
      patientId: id,
      maskedName: _str(raw['name']),
      age: _num(raw['age'])?.toInt(),
      gender: _str(raw['gender']),
      classifications: _list(
        raw['classifications'],
        (c) => c is Map ? _str(c['name']) : null,
      ),
      ownerName: owner is Map ? _str(owner['name']) : null,
      center: Center.fromJson(raw['center']),
      isOnCareTeam: raw['is_on_care_team'] == true,
      isOwner: raw['is_owner'] == true,
      canOpen: raw['can_open'] != false,
      hasDoctor: raw['has_doctor'] != false,
      hasAsked: raw['has_asked'] == true,
    );
  }
}

/// `POST v4/patients/lookup`: null card when nothing matches.
class LookupResult {
  const LookupResult(this.card);

  final PatientCard? card;

  bool get exists => card != null;

  factory LookupResult.fromResponse(dynamic body) {
    final data = _data(body);
    return LookupResult(
      data is Map && data['exists'] == true
          ? PatientCard.fromJson(data['card'])
          : null,
    );
  }
}

class ClassificationNode {
  const ClassificationNode({
    required this.id,
    required this.key,
    required this.name,
    this.nameAr,
    this.kind,
    this.endsOn,
    this.badge,
    this.implies = const [],
    this.children = const [],
  });

  final String id;
  final String key;
  final String name;
  final String? nameAr;

  /// e.g. "beta" (P3: shown after the name).
  final String? badge;

  /// Keys added with this one (HD implies CKD).
  final List<String> implies;

  /// registry, population, control …
  final String? kind;
  final String? endsOn;
  final List<ClassificationNode> children;

  String nameFor(String languageCode) =>
      languageCode == 'ar' && nameAr != null ? nameAr! : name;

  static ClassificationNode? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final key = _str(raw['key']);
    final name = _str(raw['name']);
    if (id == null || key == null || name == null) return null;
    return ClassificationNode(
      id: id,
      key: key,
      name: name,
      nameAr: _str(raw['name_ar']),
      kind: _str(raw['kind']),
      endsOn: _str(raw['ends_on']),
      badge: _str(raw['badge']),
      implies: _list(raw['implies'], _str),
      children: _list(raw['children'], fromJson),
    );
  }

  static List<ClassificationNode> listFromResponse(dynamic body) =>
      _list(_data(body), fromJson);
}

class Study {
  const Study({
    required this.id,
    required this.name,
    this.active = true,
    this.type,
    this.ethicsRef,
    this.center,
    this.patientsCount,
    this.needsEnrolment = false,
  });

  final String id;
  final String name;
  final bool active;

  /// It asks for the patient's consent or for a group, so a patient goes in
  /// through the Enrol sheet, not by a tag.
  final bool needsEnrolment;

  /// thesis | observational | snapshot | trial | registry_substudy.
  final String? type;
  final String? ethicsRef;
  final Center? center;
  final int? patientsCount;

  static Study? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final name = _str(raw['name']);
    if (id == null || name == null) return null;
    return Study(
      id: id,
      name: name,
      active: raw['active'] != false,
      type: _str(raw['type']),
      ethicsRef: _str(raw['ethics_ref']),
      center: Center.fromJson(raw['center']),
      patientsCount: _num(raw['patients_count'])?.toInt(),
      needsEnrolment:
          raw['consent_required'] == true ||
          (raw['groups'] is List && (raw['groups'] as List).isNotEmpty),
    );
  }

  static Study? fromResponse(dynamic body) => fromJson(_data(body));

  static List<Study> listFromResponse(dynamic body) =>
      _list(_data(body), fromJson);
}

/// `GET v4/me/centers` (assumed shape, P2-L6).
class MyCenters {
  const MyCenters({this.main, this.centers = const []});

  final Center? main;
  final List<Center> centers;

  factory MyCenters.fromResponse(dynamic body) {
    final data = _data(body);
    if (data is! Map) return const MyCenters();
    return MyCenters(
      main: Center.fromJson(data['main_center']),
      centers: _list(data['centers'], Center.fromJson),
    );
  }
}

/// `GET v4/center-invites/{token}` (assumed shape, public, P2-L6).
class CenterInvite {
  const CenterInvite({
    required this.token,
    this.center,
    this.invitedBy,
    this.expiresAt,
    this.expired = false,
  });

  final String token;
  final Center? center;
  final String? invitedBy;
  final DateTime? expiresAt;
  final bool expired;

  factory CenterInvite.fromResponse(String token, dynamic body) {
    final data = _data(body);
    if (data is! Map) return CenterInvite(token: token);
    final by = data['invited_by'];
    final expiresAt = _date(data['expires_at']);
    return CenterInvite(
      token: token,
      center: Center.fromJson(data['center']),
      invitedBy: by is Map ? _str(by['name']) : _str(by),
      expiresAt: expiresAt,
      expired: data['expired'] == true,
    );
  }
}

/// A doctor an assistant can enter data for.
class SupervisorDoctor {
  const SupervisorDoctor({required this.id, required this.name, this.center});

  final String id;
  final String name;
  final Center? center;

  static SupervisorDoctor? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final name = _str(raw['name']);
    if (id == null || name == null) return null;
    return SupervisorDoctor(
      id: id,
      name: name,
      center: Center.fromJson(raw['center']),
    );
  }

  static List<SupervisorDoctor> listFromResponse(dynamic body) =>
      _list(_data(body), fromJson);
}

/// `GET v4/me/assistant` (assumed shape, P2-L12).
class AssistantStatus {
  const AssistantStatus({this.isAssistant = false, this.supervisor});

  static const none = AssistantStatus();

  final bool isAssistant;
  final SupervisorDoctor? supervisor;

  factory AssistantStatus.fromResponse(dynamic body) {
    final data = _data(body);
    if (data is! Map) return none;
    return AssistantStatus(
      isAssistant: data['is_assistant'] == true,
      supervisor: SupervisorDoctor.fromJson(data['supervisor']),
    );
  }
}

class DictionaryItem {
  const DictionaryItem({
    required this.code,
    required this.label,
    this.labelAr,
    this.parentCode,
    this.hasChildren = false,
  });

  final String code;
  final String label;
  final String? labelAr;
  final String? parentCode;
  final bool hasChildren;

  static DictionaryItem? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final code = _str(raw['code']);
    final label = _str(raw['label']);
    if (code == null || label == null) return null;
    return DictionaryItem(
      code: code,
      label: label,
      labelAr: _str(raw['label_ar']),
      parentCode: _str(raw['parent_code']),
      hasChildren: raw['has_children'] == true,
    );
  }

  static List<DictionaryItem> listFromResponse(dynamic body) =>
      _list(_data(body), fromJson);
}

class Observation {
  const Observation({
    required this.id,
    required this.questionId,
    this.episodeId,
    this.value,
    this.valueText,
    this.unit,
    this.observedAt,
    this.source,
    this.originalValue,
    this.originalUnit,
    this.reviewStatus,
    this.enteredBy,
    this.warning,
    this.typedName,
    this.typedUnit,
    this.state,
    this.unitStatus,
    this.canEdit = false,
    ReadingMoment? moment,
  }) : _moment = moment;

  final ReadingMoment? _moment;

  /// The day (and time) the doctor chose, never moved by the time zone of
  /// this device; null without a date.
  ReadingMoment? get moment {
    final at = observedAt;
    return _moment ?? (at == null ? null : ReadingMoment.at(at.toLocal()));
  }

  /// This doctor may correct or delete it.
  final bool canEdit;

  /// known | unknown (an old value saved without a unit); null when the lab
  /// has no unit or the server does not say.
  final String? unitStatus;

  bool get isUnitUnknown => unitStatus == 'unknown';

  final String id;
  final String questionId;
  final String? episodeId;
  final num? value;
  final String? valueText;
  final String? unit;

  /// Null: the "Date unknown" column.
  final DateTime? observedAt;
  final String? source;
  final num? originalValue;
  final String? originalUnit;

  /// Extra labs (G22): "pending" until an admin reviews them.
  final String? reviewStatus;
  final String? enteredBy;

  /// Unusual-value warning from the save.
  final String? warning;

  /// Extra labs (G22): the name and unit the doctor typed.
  final String? typedName;
  final String? typedUnit;

  /// `answered` or an answer state (unknown, not_assessed, …).
  final String? state;

  bool get pendingReview => reviewStatus == 'pending';

  static Observation? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final questionId = _str(raw['question_id']);
    if (id == null || questionId == null) return null;
    final by = raw['entered_by'];
    return Observation(
      id: id,
      questionId: questionId,
      episodeId: _str(raw['episode_id']),
      value: _num(raw['value']),
      valueText: _str(raw['value_text']),
      unit: _str(raw['unit']),
      observedAt: _date(raw['observed_at']),
      moment: ReadingMoment.fromJson(raw),
      source: _str(raw['source']),
      originalValue: _num(raw['original_value']),
      originalUnit: _str(raw['original_unit']),
      reviewStatus: _str(raw['review_status']),
      enteredBy: by is Map ? _str(by['name']) : null,
      warning: _str(raw['warning']),
      typedName: _str(raw['typed_name']),
      typedUnit: _str(raw['typed_unit']),
      state: _str(raw['state']),
      unitStatus: _str(raw['unit_status']),
      canEdit: raw['can_edit'] == true,
    );
  }

  static List<Observation> listFromResponse(dynamic body) =>
      _list(_data(body), fromJson);

  static Observation? fromResponse(dynamic body) => fromJson(_data(body));
}

class ConsentRecord {
  const ConsentRecord({
    required this.id,
    this.method,
    this.givenBy,
    this.confirmedAt,
    this.fileUrl,
  });

  final String id;
  final String? method;

  /// patient or guardian.
  final String? givenBy;
  final DateTime? confirmedAt;
  final String? fileUrl;

  static ConsentRecord? fromResponse(dynamic body) {
    final raw = _data(body);
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    if (id == null) return null;
    return ConsentRecord(
      id: id,
      method: _str(raw['method']),
      givenBy: _str(raw['given_by']),
      confirmedAt: _date(raw['confirmed_at']),
      fileUrl: _str(raw['file_url']),
    );
  }
}

/// Reads a single episode (classification added/ended, episode submitted).
PatientEpisode? episodeFromResponse(dynamic body) =>
    PatientEpisode.fromJson(_data(body));

/// Reads the care team list.
List<CareMember> careTeamFromResponse(dynamic body) =>
    _list(_data(body), CareMember.fromJson);

/// An identifier type for the add-patient ID field (`identifier_types`,
/// admin data). Validation comes from the server; the app checks length
/// and the regex only to know when to look up.
class IdentifierType {
  const IdentifierType({
    required this.key,
    required this.name,
    this.nameAr,
    this.countryCode,
    this.regex,
    this.minLength,
    this.maxLength,
    this.unique = true,
  });

  final String key;
  final String name;
  final String? nameAr;
  final String? countryCode;
  final String? regex;
  final int? minLength;
  final int? maxLength;

  /// Unique types (national IDs, passport) block a duplicate; others (phone)
  /// only warn.
  final bool unique;

  static const nationalIdKey = 'eg_national_id';
  static const phoneKey = 'phone';
  static const passportKey = 'passport';

  /// The ID kinds offered for now: Egyptian national ID and phone. The server
  /// also lists passport and Saudi ID, which no file here uses yet; add the
  /// key here when one does.
  static const offeredKeys = {nationalIdKey, phoneKey};

  /// [all] cut to the offered kinds (all of them if none of those is in it).
  static List<IdentifierType> offered(List<IdentifierType> all) {
    final cut = [
      for (final t in all)
        if (offeredKeys.contains(t.key)) t,
    ];
    return cut.isEmpty ? all : cut;
  }

  /// Used when the list can't be loaded.
  static const fallback = [
    IdentifierType(
      key: nationalIdKey,
      name: 'Egyptian national ID',
      nameAr: 'الرقم القومي المصري',
      countryCode: 'EG',
      regex: r'^[23][0-9]{13}$',
      minLength: 14,
      maxLength: 14,
    ),
    IdentifierType(
      key: phoneKey,
      name: 'Phone',
      nameAr: 'رقم الهاتف',
      countryCode: 'EG',
      regex: r'^[0-9]{7,15}$',
      minLength: 7,
      maxLength: 15,
      unique: false,
    ),
  ];

  String nameFor(String languageCode) =>
      languageCode == 'ar' && nameAr != null ? nameAr! : name;

  /// Whether [value] is complete enough to look up.
  bool isComplete(String value) {
    final v = value.trim();
    if (v.isEmpty) return false;
    // 14 digits with a birth date that does not exist are no national ID.
    if (key == nationalIdKey && NationalIdPerson.parse(v) == null) return false;
    if (minLength != null && v.length < minLength!) return false;
    if (maxLength != null && v.length > maxLength!) return false;
    final r = regex;
    if (r != null) {
      try {
        return RegExp(r).hasMatch(v);
      } catch (_) {
        return true;
      }
    }
    return true;
  }

  static IdentifierType? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final key = _str(raw['key']);
    final name = _str(raw['name'] ?? raw['name_en']);
    if (key == null || name == null) return null;
    return IdentifierType(
      key: key,
      name: name,
      nameAr: _str(raw['name_ar']),
      countryCode: _str(raw['country_code']),
      regex: _str(raw['regex']),
      minLength: _num(raw['min_length'])?.toInt(),
      maxLength: _num(raw['max_length'])?.toInt(),
      unique: raw['unique'] != false && raw['unique'] != 0,
    );
  }

  static List<IdentifierType> listFromResponse(dynamic body) =>
      _list(_data(body), fromJson);
}
