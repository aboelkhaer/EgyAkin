// Whole-case AI entry (Phase 4 task 22, P4-L7). Server shapes (P4-L7):
// draft {id, patient_id, episode_id, input_type, status
// ready|applied|discarded|expired, anchor_date, sections [{section_id, name,
// items [{question_id, question, type, value, other, status new|conflict,
// current {value, other}, evidence, confidence} | {type: repeatable,
// readings [{key, value, date, needs_date, evidence}], duplicates_skipped}]}],
// medications [{id, name_text, …}], files [{id, name, kind, question_id,
// date}], expires_at}; apply {accepted [qid], edited {qid: value},
// replace [qid], accepted_medications, accepted_files, reading_dates
// {key: Y-m-d}}. An answer's item id is its question id; a reading's is its
// key ("71.0"). The older assumed shape (id, label, state …) still parses.

String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

DateTime? _date(dynamic v) {
  final s = _str(v);
  return s == null ? null : DateTime.tryParse(s);
}

num? _num(dynamic v) => v is num ? v : num.tryParse('${v ?? ''}');

dynamic _data(dynamic body) => body is Map ? body['data'] : null;

String dayText(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

enum AiDraftStatus {
  processing,
  ready,
  applied,
  discarded,
  failed;

  static AiDraftStatus parse(dynamic raw) => switch (_str(raw)) {
    'processing' || 'pending' || 'queued' => processing,
    'applied' => applied,
    // An expired draft is closed like a discarded one.
    'discarded' || 'expired' => discarded,
    'failed' => failed,
    _ => ready,
  };

  bool get isFinal => this == applied || this == discarded;
}

/// What the AI found for one field.
enum AiItemState {
  /// The field was empty: the value fills it once accepted.
  filled,

  /// The field has another saved value: kept unless the doctor picks the
  /// new one.
  conflict,

  /// A reading the server could not date: needs a date or Skip.
  needsDate,

  /// Already saved the same way: shown, never sent.
  duplicate;

  static AiItemState parse(dynamic raw) => switch (_str(raw)) {
    'conflict' => conflict,
    'needs_date' => needsDate,
    'duplicate' => duplicate,
    _ => filled,
  };
}

class AiDraftItem {
  const AiDraftItem({
    required this.id,
    required this.label,
    this.questionId,
    this.isReading = false,
    this.type,
    this.value,
    this.display,
    this.unit,
    this.date,
    this.state = AiItemState.filled,
    this.savedValue,
    this.savedDisplay,
    this.evidence,
    this.confidence,
  });

  final String id;
  final String? questionId;
  final String label;

  /// A dated lab reading (`kind: reading`) rather than an answer.
  final bool isReading;

  /// The question type (text, number, select …).
  final String? type;
  final dynamic value;
  final String? display;
  final String? unit;
  final DateTime? date;
  final AiItemState state;
  final dynamic savedValue;
  final String? savedDisplay;

  /// The source line the value came from.
  final String? evidence;
  final num? confidence;

  /// The value as shown, with its unit.
  String get valueText {
    final text = display ?? _plain(value);
    return unit == null || text.isEmpty ? text : '$text $unit';
  }

  String get savedText => savedDisplay ?? _plain(savedValue);

  /// Free-typed values the doctor can edit in place.
  bool get editable =>
      state != AiItemState.duplicate &&
      (type == null ||
          const {'text', 'textarea', 'number', 'decimal'}.contains(type));

  static String _plain(dynamic v) => switch (v) {
    null => '',
    final List l => l.map((e) => '$e').join(', '),
    _ => '$v',
  };

  /// One server item: an answer, or every reading of a repeatable.
  static List<AiDraftItem> listFromJson(dynamic raw) {
    if (raw is! Map) return const [];
    if (raw['id'] != null && raw['label'] != null) {
      return [?fromJson(raw)];
    }
    final qid = _str(raw['question_id']);
    final label = _str(raw['question']);
    if (qid == null || label == null) return const [];
    final readings = raw['readings'];
    if (raw['type'] == 'repeatable' || readings is List) {
      return [
        if (readings is List)
          for (final r in readings)
            if (r is Map && _str(r['key']) != null)
              AiDraftItem(
                id: _str(r['key'])!,
                questionId: qid,
                label: label,
                isReading: true,
                type: 'reading',
                value: r['value'],
                unit: _str(r['unit']),
                date: _date(r['date']),
                state: r['needs_date'] == true || _date(r['date']) == null
                    ? AiItemState.needsDate
                    : AiItemState.filled,
                evidence: _str(r['evidence']) ?? _str(raw['evidence']),
                confidence: _num(raw['confidence']),
              ),
      ];
    }
    final current = raw['current'];
    String? shown(dynamic value, dynamic other) =>
        _str(other) ?? _str(value is List ? value.join(', ') : value);
    return [
      AiDraftItem(
        id: qid,
        questionId: qid,
        label: label,
        type: _str(raw['type']),
        value: raw['value'],
        display: shown(raw['value'], raw['other']),
        state: raw['status'] == 'conflict'
            ? AiItemState.conflict
            : AiItemState.filled,
        savedValue: current is Map ? current['value'] : null,
        savedDisplay: current is Map
            ? shown(current['value'], current['other'])
            : null,
        evidence: _str(raw['evidence']),
        confidence: _num(raw['confidence']),
      ),
    ];
  }

  static AiDraftItem? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final label = _str(raw['label']);
    if (id == null || label == null) return null;
    return AiDraftItem(
      id: id,
      questionId: _str(raw['question_id']),
      label: label,
      isReading: raw['kind'] == 'reading',
      type: _str(raw['type']),
      value: raw['value'],
      display: _str(raw['display']),
      unit: _str(raw['unit']),
      date: _date(raw['date']),
      state: AiItemState.parse(raw['state']),
      savedValue: raw['saved_value'],
      savedDisplay: _str(raw['saved_display']),
      evidence: _str(raw['evidence']),
      confidence: _num(raw['confidence']),
    );
  }
}

class AiDraftSection {
  const AiDraftSection({
    required this.id,
    required this.name,
    this.nameAr,
    this.items = const [],
  });

  final String id;
  final String name;
  final String? nameAr;
  final List<AiDraftItem> items;

  String nameFor(String lang) =>
      lang == 'ar' && nameAr != null ? nameAr! : name;

  static AiDraftSection? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['section_id']) ?? _str(raw['id']);
    final name = _str(raw['name']);
    if (id == null || name == null) return null;
    final items = raw['items'];
    return AiDraftSection(
      id: id,
      name: name,
      nameAr: _str(raw['name_ar']),
      items: items is List
          ? items.expand(AiDraftItem.listFromJson).toList()
          : const [],
    );
  }
}

class AiDraftMedication {
  const AiDraftMedication({
    required this.id,
    required this.name,
    this.strength,
    this.dose,
    this.doseUnit,
    this.route,
    this.frequency,
    this.setting,
    this.evidence,
  });

  final String id;
  final String name;
  final String? strength;
  final String? dose;
  final String? doseUnit;
  final String? route;
  final String? frequency;
  final String? setting;
  final String? evidence;

  String get title => strength == null ? name : '$name $strength';

  String get detail => [
    if (dose != null) [dose, ?doseUnit].join(' '),
    ?route,
    ?frequency,
  ].join(' · ');

  static AiDraftMedication? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final id = _str(raw['id']);
    final name = _str(raw['name_text']) ?? _str(raw['name']);
    if (id == null || name == null) return null;
    return AiDraftMedication(
      id: id,
      name: name,
      strength: _str(raw['strength']),
      dose: _str(raw['dose']),
      doseUnit: _str(raw['dose_unit']),
      route: _str(raw['route']),
      frequency: _str(raw['frequency']),
      setting: _str(raw['setting']),
      evidence: _str(raw['evidence']),
    );
  }
}

class AiDraftFile {
  const AiDraftFile({required this.name, this.id, this.kind, this.url});

  final String name;

  /// Sent back in `accepted_files` to keep it on the patient.
  final String? id;
  final String? kind;
  final String? url;

  static AiDraftFile? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final name = _str(raw['name']);
    if (name == null) return null;
    return AiDraftFile(
      name: name,
      id: _str(raw['id']),
      kind: _str(raw['kind']),
      url: _str(raw['url']),
    );
  }
}

class AiDraft {
  const AiDraft({
    required this.id,
    this.status = AiDraftStatus.ready,
    this.inputType,
    this.episodeId,
    this.expiresAt,
    this.message,
    this.sourceText,
    this.files = const [],
    this.sections = const [],
    this.medications = const [],
  });

  final String id;
  final AiDraftStatus status;
  final String? inputType;
  final String? episodeId;
  final DateTime? expiresAt;
  final String? message;

  /// The pasted text or the transcript, shown beside the review on desktop.
  final String? sourceText;
  final List<AiDraftFile> files;
  final List<AiDraftSection> sections;
  final List<AiDraftMedication> medications;

  Iterable<AiDraftItem> get items => sections.expand((s) => s.items);

  int count(AiItemState state) => items.where((i) => i.state == state).length;

  bool get isEmpty =>
      medications.isEmpty &&
      items.every((i) => i.state == AiItemState.duplicate);

  bool expiredAt(DateTime now) => expiresAt != null && !expiresAt!.isAfter(now);

  static AiDraft fromResponse(dynamic body) {
    final d = _data(body);
    if (d is! Map) throw const FormatException('draft without data');
    return fromJson(d) ?? (throw const FormatException('draft without id'));
  }

  static AiDraft? fromJson(dynamic d) {
    if (d is! Map) return null;
    final id = _str(d['id']);
    if (id == null) return null;
    final source = d['source'];
    final sections = d['sections'];
    final meds = d['medications'];
    final files = d['files'] is List
        ? d['files']
        : source is Map
        ? source['files']
        : null;
    return AiDraft(
      id: id,
      status: AiDraftStatus.parse(d['status']),
      inputType: _str(d['input_type']),
      episodeId: _str(d['episode_id']),
      expiresAt: _date(d['expires_at']),
      message: _str(d['message']),
      sourceText: source is Map ? _str(source['text']) : _str(d['transcript']),
      files: files is List
          ? files.map(AiDraftFile.fromJson).whereType<AiDraftFile>().toList()
          : const [],
      sections: sections is List
          ? sections
                .map(AiDraftSection.fromJson)
                .whereType<AiDraftSection>()
                .toList()
          : const [],
      medications: meds is List
          ? meds
                .map(AiDraftMedication.fromJson)
                .whereType<AiDraftMedication>()
                .toList()
          : const [],
    );
  }
}

/// What Apply sends.
class AiDraftDecision {
  const AiDraftDecision({
    this.accepted = const {},
    this.edited = const {},
    this.dates = const {},
    this.medications = const {},
    this.replace = const {},
    this.files = const {},
  });

  /// Item ids: a question id, or a reading key ("71.0").
  final Set<String> accepted;
  final Map<String, String> edited;

  /// Reading key → the date the doctor gave.
  final Map<String, DateTime> dates;
  final Set<String> medications;

  /// Conflicts where the doctor took the new value (item ids).
  final Set<String> replace;

  /// Draft file ids to keep on the patient.
  final Set<String> files;

  static Object _qid(String itemId) {
    final q = itemId.split('.').first;
    return int.tryParse(q) ?? q;
  }

  Map<String, dynamic> toJson() => {
    'accepted': {for (final id in accepted) _qid(id)}.toList(),
    // Only these readings are written; others of the same question are left.
    'accepted_readings': [
      for (final id in accepted)
        if (id.contains('.')) id,
    ],
    'edited': {
      for (final e in edited.entries)
        if (!e.key.contains('.')) '${_qid(e.key)}': e.value,
    },
    'replace': {for (final id in replace) _qid(id)}.toList(),
    'reading_dates': {for (final e in dates.entries) e.key: dayText(e.value)},
    'accepted_medications': medications.toList(),
    'accepted_files': files.toList(),
  };
}

/// One prompt of guided discharge.
class GuidedPrompt {
  const GuidedPrompt({
    required this.prompt,
    this.promptAr,
    this.questionId,
    this.sectionId,
  });

  final String prompt;
  final String? promptAr;
  final String? questionId;
  final String? sectionId;

  String textFor(String lang) =>
      lang == 'ar' && promptAr != null ? promptAr! : prompt;

  static List<GuidedPrompt> listFromResponse(dynamic body) {
    final d = _data(body);
    // Server: {sections [{section_id, prompts [{question_id, prompt}]}],
    // medications_prompt}.
    if (d is Map) {
      final sections = d['sections'];
      final meds = _str(d['medications_prompt']);
      return [
        if (sections is List)
          for (final s in sections)
            if (s is Map && s['prompts'] is List)
              for (final p in s['prompts'] as List)
                if (p is Map && _str(p['prompt']) != null)
                  GuidedPrompt(
                    prompt: _str(p['prompt'])!,
                    questionId: _str(p['question_id']),
                    sectionId: _str(s['section_id']),
                  ),
        if (meds != null) GuidedPrompt(prompt: meds),
      ];
    }
    if (d is! List) return const [];
    return [
      for (final raw in d)
        if (raw is Map && _str(raw['prompt']) != null)
          GuidedPrompt(
            prompt: _str(raw['prompt'])!,
            promptAr: _str(raw['prompt_ar']),
            questionId: _str(raw['question_id']),
            sectionId: _str(raw['section_id']),
          ),
    ];
  }
}
