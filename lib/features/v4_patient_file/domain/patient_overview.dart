// Shapes of `GET v4/patients/{id}` and `/journey` (P2-L1 contract), as
// assumed until the fixtures land.

import '../../v4_patient_api/patient_api_models.dart' as v4 show Center;

num? _num(dynamic v) => v is num ? v : num.tryParse('${v ?? ''}');

String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

DateTime? _date(dynamic v) => DateTime.tryParse('${v ?? ''}');

List<T> _list<T>(dynamic raw, T? Function(dynamic) read) =>
    raw is List ? raw.map(read).whereType<T>().toList() : <T>[];

enum EpisodeStatus { open, submitted, ended }

enum FlagKind { allergy, risk }

enum JourneyState { done, suggested, due }

class EpisodeCompleteness {
  const EpisodeCompleteness({
    this.percent,
    this.missingCount,
    this.minimumComplete,
  });

  final int? percent;
  final int? missingCount;
  final bool? minimumComplete;

  static EpisodeCompleteness? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    return EpisodeCompleteness(
      percent: _num(raw['percent'])?.floor().clamp(0, 100),
      missingCount: _num(raw['missing_count'])?.toInt(),
      minimumComplete: raw['minimum_complete'] is bool
          ? raw['minimum_complete']
          : null,
    );
  }
}

class PatientEpisode {
  const PatientEpisode({
    required this.id,
    required this.name,
    this.classificationKey,
    this.stageLabel,
    this.stageKey,
    this.status = EpisodeStatus.open,
    this.isPopulation = false,
    this.startedAt,
    this.submittedAt,
    this.completeness,
    this.parentEpisodeId,
    this.registryNo,
    this.badge,
    this.endsOn,
    this.endedAt,
    this.canRequestReopen = false,
    this.reopenRequestedAt,
  });

  final String id;
  final String name;

  /// Registry badge, e.g. "beta" (`classifications.badge`, spec 3.1).
  final String? badge;

  /// A population episode sits inside this one (e.g. pregnancy in AKI).
  final String? parentEpisodeId;
  final String? registryNo;
  final String? classificationKey;
  final String? stageLabel;

  /// The stage child episode's classification key (e.g. `ckd_g3b`).
  final String? stageKey;
  final EpisodeStatus status;

  /// Population episodes (pregnancy, cardiac surgery) draw dashed.
  final bool isPopulation;
  final DateTime? startedAt;
  final DateTime? submittedAt;
  final EpisodeCompleteness? completeness;

  /// `submit` (AKI) or `manual` (CKD, HD ...); null when the server did not
  /// say.
  final String? endsOn;
  final DateTime? endedAt;

  /// `reopen`: this doctor may ask the administrator to open it again after
  /// the final submit.
  final bool canRequestReopen;

  /// Asked, and not answered yet.
  final DateTime? reopenRequestedAt;

  bool get isOpen => status == EpisodeStatus.open;

  bool get endsByHand => endsOn == 'manual';

  /// The CKD stage among [all] episodes that was recorded before the AKI the
  /// patient has now: "G3a". The kidneys are not measured by it today.
  String? stageBeforeAki(Iterable<PatientEpisode> all) {
    final stage = stageLabel;
    if (stage == null || classificationKey != 'ckd') return null;
    final hasAki = all.any((e) => e.classificationKey == 'aki' && e.isOpen);
    return hasAki ? stage.replaceFirst('المرحلة ', '') : null;
  }

  /// Still running for the server: no second one can be added. A CKD episode
  /// stays so after its submit, until it is ended by hand.
  bool get isActive =>
      endedAt == null &&
      (isOpen || (status == EpisodeStatus.submitted && endsByHand));

  static PatientEpisode? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final name = _str(raw['name']);
    if (id == null || name == null) return null;
    final stage = raw['stage'];
    final reopen = raw['reopen'];
    return PatientEpisode(
      id: id,
      name: name,
      classificationKey: _str(raw['classification_key']),
      stageLabel: stage is Map ? _str(stage['label']) : _str(stage),
      stageKey: stage is Map ? _str(stage['key']) : null,
      status: switch (raw['status']) {
        'submitted' => EpisodeStatus.submitted,
        'ended' => EpisodeStatus.ended,
        _ => EpisodeStatus.open,
      },
      isPopulation: raw['is_population'] == true,
      startedAt: _date(raw['started_at']),
      submittedAt: _date(raw['submitted_at']),
      completeness: EpisodeCompleteness.fromJson(raw['completeness']),
      parentEpisodeId: _str(raw['parent_episode_id']),
      registryNo: _str(raw['registry_no']),
      badge: _str(raw['badge']),
      endsOn: _str(raw['ends_on']),
      endedAt: _date(raw['ended_at']),
      canRequestReopen: reopen is Map && reopen['can_request'] == true,
      reopenRequestedAt: reopen is Map ? _date(reopen['requested_at']) : null,
    );
  }
}

class PatientFlag {
  const PatientFlag({required this.label, this.kind = FlagKind.risk});

  final String label;
  final FlagKind kind;

  static PatientFlag? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final label = _str(raw['label']);
    if (label == null) return null;
    return PatientFlag(
      label: label,
      kind: raw['kind'] == 'allergy' ? FlagKind.allergy : FlagKind.risk,
    );
  }
}

class CareMember {
  const CareMember({
    required this.id,
    required this.name,
    this.image,
    this.isOwner = false,
    this.isAssistant = false,
  });

  final String id;
  final String name;
  final String? image;
  final bool isOwner;

  /// Enters data for the owner.
  final bool isAssistant;

  static CareMember? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final name = _str(raw['name']);
    if (id == null || name == null) return null;
    return CareMember(
      id: id,
      name: name,
      image: _str(raw['image']),
      isOwner: raw['role'] == 'owner',
      isAssistant: raw['role'] == 'assistant',
    );
  }
}

class PatientSuggestion {
  const PatientSuggestion({required this.message, this.key});

  final String message;
  final String? key;

  static PatientSuggestion? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final message = _str(raw['message']);
    if (message == null) return null;
    return PatientSuggestion(message: message, key: _str(raw['key']));
  }
}

class PatientOverview {
  const PatientOverview({
    required this.id,
    required this.isOwner,
    this.name,
    this.age,
    this.gender,
    this.hospital,
    this.center,
    this.updatedAt,
    this.lastEgfr,
    this.lastEgfrDate,
    this.lastCreatinine,
    this.lastCreatinineDate,
    this.flags = const [],
    this.episodes = const [],
    this.careTeam = const [],
    this.consentGiven,
    this.consentFileUrl,
    this.consentFileDate,
    this.studies = const [],
    this.studyIds = const [],
    this.followUpDate,
    this.followUpDue = false,
    this.suggestions = const [],
    this.consultationUntil,
    this.canEdit = true,
    this.canDelete = false,
    this.canSubmit = true,
    this.canManageTeam = false,
    this.caseChat = true,
    this.hasDoctor = true,
    this.hasAsked = false,
    this.isMarked = false,
    this.aiEntry = false,
    this.medications = false,
    this.labTrends = false,
    this.report = false,
    this.treatmentTemplates = false,
    this.insights = false,
    this.caseCard = false,
  });

  final String id;
  final bool isOwner;

  /// The last day a closed consultation still opens this file to the viewer;
  /// null when nothing ends.
  final DateTime? consultationUntil;

  /// `permissions.edit`: false makes the file read-only (no Review).
  final bool canEdit;

  /// `permissions.delete`: the owner or an admin.
  final bool canDelete;

  /// `permissions.submit`: a colleague on the team fills the case in, its
  /// doctor submits it.
  final bool canSubmit;

  /// `permissions.manage_care_team`: adds, removes and hands over.
  final bool canManageTeam;

  /// `permissions.case_chat`: the viewer is in the case's chat.
  final bool caseChat;

  /// False when the case's doctor left EGYAKIN or gave the case up.
  final bool hasDoctor;

  /// The viewer asked for this case and still waits.
  final bool hasAsked;

  /// On the viewer's Marked list.
  final bool isMarked;

  /// `features.ai_entry`: the Add data (AI) sheet exists (Phase 4). Absent
  /// is false, so its banner and buttons stay hidden.
  final bool aiEntry;

  /// AI entry is on, and something can still be added: not after the final
  /// submit of every registry.
  bool get takesAiEntry =>
      aiEntry &&
      canEdit &&
      (openRegistries.isNotEmpty || episodes.every((e) => e.isPopulation));

  /// `features.medications`: the Medications tab exists (Phase 4). Absent
  /// is false, so the tab stays hidden.
  final bool medications;

  /// `features.lab_trends`: the Labs & trends tab exists (P4-L4/L5).
  final bool labTrends;

  /// `features.report`: the Report tab exists (Phase 4 task 26).
  final bool report;

  /// `features.treatment_templates`: discharge templates exist (task 25).
  final bool treatmentTemplates;

  /// `features.insights`: rule insights on sections and Review (4.11).
  final bool insights;

  /// `features.case_card`: this doctor may discuss the case in the
  /// community without the patient's identity.
  final bool caseCard;

  /// Masked by the server when [isOwner] is false.
  final String? name;
  final int? age;
  final String? gender;
  final String? hospital;

  /// The case center.
  final v4.Center? center;
  final DateTime? updatedAt;

  /// Null shows "—" (Phase 1 12b).
  final num? lastEgfr;
  final DateTime? lastEgfrDate;

  /// In mg/dL.
  final num? lastCreatinine;
  final DateTime? lastCreatinineDate;
  final List<PatientFlag> flags;
  final List<PatientEpisode> episodes;
  final List<CareMember> careTeam;

  /// Null: no consent row (old cases).
  final bool? consentGiven;

  /// The signed form (photo or PDF); only its owner gets the address.
  final String? consentFileUrl;
  final DateTime? consentFileDate;
  final List<String> studies;

  /// Ids of [studies], same order where the server sends objects.
  final List<String> studyIds;
  final DateTime? followUpDate;
  final bool followUpDue;
  final List<PatientSuggestion> suggestions;

  /// The episode the footer reviews: the first open one, else the newest
  /// that has not ended, else the newest (as the server's report picks it).
  PatientEpisode? get mainEpisode {
    for (final e in episodes) {
      if (e.isOpen && !e.isPopulation) return e;
    }
    PatientEpisode? best;
    for (final e in episodes) {
      if (e.isPopulation) continue;
      if (best == null || _isNewer(e, best)) best = e;
    }
    return best ?? episodes.firstOrNull;
  }

  /// The open registries, each reviewed and submitted on its own. A stage or
  /// a population goes with the one it sits in.
  List<PatientEpisode> get openRegistries => [
    for (final e in episodes)
      if (e.isOpen && !e.isPopulation && e.parentEpisodeId == null) e,
  ];

  /// The percent of each open registry that has one.
  List<int> get openPercents => [
    for (final e in openRegistries) ?e.completeness?.percent,
  ];

  /// How complete the open registries are together: the average of their
  /// percents, each counting the same. Null when none is known.
  int? get averagePercent {
    final percents = openPercents;
    if (percents.isEmpty) return null;
    return percents.fold(0, (sum, p) => sum + p) ~/ percents.length;
  }

  /// The registry [episodeId] belongs to: itself, or the one a stage or a
  /// population sits in.
  PatientEpisode? registryOf(String episodeId) {
    PatientEpisode? find(String? id) =>
        episodes.where((e) => e.id == id).firstOrNull;
    final e = find(episodeId);
    return find(e?.parentEpisodeId) ?? e;
  }

  /// Not ended first, then the later start; the list is oldest first, so an
  /// equal start goes to the later one.
  static bool _isNewer(PatientEpisode a, PatientEpisode b) {
    final aEnded = a.status == EpisodeStatus.ended;
    if (aEnded != (b.status == EpisodeStatus.ended)) return !aEnded;
    final aStart = a.startedAt;
    final bStart = b.startedAt;
    if (aStart == null || bStart == null) return bStart == null;
    return !aStart.isBefore(bStart);
  }

  /// The open episodes a new lab reading can belong to (a stage or a
  /// population sits inside one of them).
  List<({String id, String name})> get readingEpisodes => [
    for (final e in openRegistries)
      (
        id: e.id,
        name: e.stageLabel == null ? e.name : '${e.name} · ${e.stageLabel}',
      ),
  ];

  int get missingCount => episodes.fold(
    0,
    (sum, e) => sum + (e.isOpen ? e.completeness?.missingCount ?? 0 : 0),
  );

  factory PatientOverview.fromResponse(dynamic body) {
    final data = body is Map ? body['data'] : null;
    if (data is! Map) {
      throw const FormatException('patient overview without data');
    }
    final egfr = data['last_egfr'];
    final creatinine = data['last_creatinine'];
    final consent = data['consent'];
    final followUp = data['follow_up'];
    return PatientOverview(
      id: _str(data['id']) ?? '',
      isOwner: data['is_owner'] == true,
      name: _str(data['name']),
      age: _num(data['age'])?.toInt(),
      gender: _str(data['gender']),
      hospital: _str(data['hospital']),
      center: v4.Center.fromJson(data['center']),
      updatedAt: _date(data['updated_at']),
      lastEgfr: egfr is Map ? _num(egfr['value']) : _num(egfr),
      lastEgfrDate: egfr is Map ? _date(egfr['date']) : null,
      lastCreatinine: creatinine is Map ? _num(creatinine['value']) : null,
      lastCreatinineDate: creatinine is Map ? _date(creatinine['date']) : null,
      flags: _list(data['flags'], PatientFlag.fromJson),
      episodes: _list(data['episodes'], PatientEpisode.fromJson),
      careTeam: _list(data['care_team'], CareMember.fromJson),
      consentGiven: consent is Map
          ? switch (consent['status']) {
              'given' => true,
              'refused' => false,
              _ => null,
            }
          : null,
      consentFileUrl: consent is Map ? _str(consent['file_url']) : null,
      consentFileDate: consent is Map
          ? DateTime.tryParse('${consent['file_date'] ?? ''}')?.toLocal()
          : null,
      studyIds: _list(data['studies'], (s) => s is Map ? _str(s['id']) : null),
      studies: _list(
        data['studies'],
        (s) => s is Map ? _str(s['name']) : _str(s),
      ),
      followUpDate: followUp is Map ? _date(followUp['date']) : null,
      followUpDue: followUp is Map && followUp['due'] == true,
      suggestions: _list(data['suggestions'], PatientSuggestion.fromJson),
      consultationUntil: _date(data['consultation_until']),
      canEdit: data['permissions'] is Map
          ? (data['permissions'] as Map)['edit'] != false
          : true,
      canDelete:
          data['permissions'] is Map &&
          (data['permissions'] as Map)['delete'] == true,
      canSubmit:
          data['permissions'] is! Map ||
          (data['permissions'] as Map)['submit'] != false,
      canManageTeam:
          data['permissions'] is Map &&
          (data['permissions'] as Map)['manage_care_team'] == true,
      caseChat:
          data['permissions'] is! Map ||
          (data['permissions'] as Map)['case_chat'] != false,
      hasDoctor: data['has_doctor'] != false,
      hasAsked: data['has_asked'] == true,
      isMarked: data['is_marked'] == true,
      aiEntry:
          data['features'] is Map &&
          (data['features'] as Map)['ai_entry'] == true,
      medications:
          data['features'] is Map &&
          (data['features'] as Map)['medications'] == true,
      labTrends:
          data['features'] is Map &&
          (data['features'] as Map)['lab_trends'] == true,
      report:
          data['features'] is Map &&
          (data['features'] as Map)['report'] == true,
      treatmentTemplates:
          data['features'] is Map &&
          (data['features'] as Map)['treatment_templates'] == true,
      insights:
          data['features'] is Map &&
          (data['features'] as Map)['insights'] == true,
      caseCard:
          data['features'] is Map &&
          (data['features'] as Map)['case_card'] == true,
    );
  }
}

class JourneyItem {
  const JourneyItem({
    required this.label,
    this.date,
    this.episodeId,
    this.state = JourneyState.done,
  });

  final String label;
  final DateTime? date;
  final String? episodeId;
  final JourneyState state;

  /// Days from [now] to a follow-up that is not due yet: the server calls it
  /// due from 7 days before its date. Null for everything else.
  int? daysAhead(DateTime now) {
    final at = date;
    if (state != JourneyState.due || at == null) return null;
    final days = DateTime.utc(
      at.year,
      at.month,
      at.day,
    ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
    return days > 7 ? days : null;
  }

  static JourneyItem? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final label = _str(raw['label']);
    if (label == null) return null;
    return JourneyItem(
      label: label,
      date: _date(raw['date']),
      episodeId: _str(raw['episode_id']),
      state: switch (raw['state']) {
        'suggested' => JourneyState.suggested,
        'due' => JourneyState.due,
        _ => JourneyState.done,
      },
    );
  }

  static List<JourneyItem> listFromResponse(dynamic body) =>
      _list(body is Map ? body['data'] : null, JourneyItem.fromJson);
}
