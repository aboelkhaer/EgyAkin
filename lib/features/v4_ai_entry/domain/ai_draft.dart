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
//
// The server's doubts (AI review, 21 Dec 2026): `flags` on an item and on
// each reading (out_of_range, unusual, big_change, date_check, undated,
// low_confidence, unit_converted, unit_check, computed_from_percent,
// percent_value), `suggested_date` on a reading the text gave no date (an
// offer the doctor confirms; the server writes nothing on it by itself) and
// the draft's `warnings` (reading_incomplete: a photo or PDF was not read to
// its end). `input` on an item is the box a corrected value is typed in
// ({type, keyboard_type, unit, values, option_labels, hard_min, hard_max …}).

import '../../v4_form/domain/form_models.dart';
import '../../v4_form/domain/number_range.dart';
import '../../v4_medications/domain/medication_models.dart' show medicineTitle;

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

List<String> _codes(dynamic v) => v is List
    ? [
        for (final e in v)
          if (_str(e) != null) _str(e)!,
      ]
    : const [];

/// A doubt the server has about a value the AI read.
abstract final class AiFlag {
  static const outOfRange = 'out_of_range';
  static const unusual = 'unusual';
  static const bigChange = 'big_change';
  static const dateCheck = 'date_check';
  static const undated = 'undated';
  static const lowConfidence = 'low_confidence';
  static const unitConverted = 'unit_converted';
  static const unitCheck = 'unit_check';
  static const fromPercent = 'computed_from_percent';
  static const percentValue = 'percent_value';
  static const digitsCheck = 'digits_check';

  /// Flags that only tell what the server did: the value is not in doubt.
  static const notes = {unitConverted, fromPercent, undated};

  /// The server never writes the value as it stands: it is in another unit
  /// than the question's, or outside what is possible.
  static const notSaved = {unitCheck, percentValue, outOfRange};

  /// The line shown for [code] (an English key for `context.tr`); null for
  /// a code this app does not know or shows another way.
  static String? message(String code) => switch (code) {
    outOfRange =>
      'Outside the possible range, so it is not saved. Correct the number.',
    unusual => 'Unusual value. Check the number.',
    bigChange => 'Very different from the nearby readings. Check the number.',
    dateCheck => 'The date looks wrong. Check the year.',
    lowConfidence => 'The AI was not sure of this value.',
    unitConverted => "Converted to this field's unit.",
    unitCheck =>
      'Written in another unit, so it is not saved. Enter it yourself in the right unit.',
    fromPercent => 'Calculated from the percentage and the WBC count.',
    percentValue =>
      'A percentage, not a count, so it is not saved. Enter the count yourself.',
    digitsCheck => 'The number of digits looks wrong.',
    _ => null,
  };
}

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

/// A value the doctor typed over what the AI read.
class AiEdit {
  const AiEdit(this.value, {this.other});

  /// Text, or a list of options for a "multiple" question.
  final Object value;

  /// The words typed beside "Others".
  final String? other;

  String get text => other ?? AiDraftItem._plain(value);

  /// Back from what [toJson] gave.
  static AiEdit? fromJson(Object? raw) => switch (raw) {
    null => null,
    {'value': final Object value, 'other': final String other} => AiEdit(
      value,
      other: other,
    ),
    _ => AiEdit(raw),
  };

  /// What `edited` takes for an answer.
  Object toJson() => other == null ? value : {'value': value, 'other': other};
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
    this.flags = const [],
    this.suggestedDate,
    this.input,
  });

  final String id;
  final String? questionId;
  final String label;

  /// The question as its form asks it, for correcting the value; null from
  /// an older server.
  final FormQuestion? input;

  /// The server's doubts about this value ([AiFlag]).
  final List<String> flags;

  /// A date the server offers for an undated reading; never used unless the
  /// doctor confirms it.
  final DateTime? suggestedDate;

  /// A value the doctor must look at: it is never accepted with its whole
  /// section, only one by one.
  bool get doubtful => flags.any((f) => !AiFlag.notes.contains(f));

  /// In another unit than the question's, or outside what is possible: it
  /// cannot be accepted before the doctor corrects it.
  bool get mustCorrect => flags.any(AiFlag.notSaved.contains);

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

  /// [valueText] in the words the form shows for its options.
  String valueTextFor(String lang) =>
      (display == _plain(value) ? _inWords(value, lang) : null) ?? valueText;

  String savedTextFor(String lang) =>
      (savedDisplay == _plain(savedValue)
          ? _inWords(savedValue, lang)
          : null) ??
      savedText;

  /// A corrected value as shown: typed in the question's own unit.
  String editText(AiEdit edit, String lang) {
    if (edit.other != null) return edit.other!;
    final words = _inWords(edit.value, lang);
    if (words != null) return words;
    final own = input?.unit;
    return own == null ? edit.text : '${edit.text} $own';
  }

  /// Option words in [lang]; null when this is not a list of options.
  String? _inWords(dynamic raw, String lang) {
    final q = input;
    if (q == null || q.values.isEmpty) return null;
    final picked = FormValues.texts(raw);
    if (picked.isEmpty) return null;
    return picked.map((v) => q.optionLabel(v, lang) ?? v).join(', ');
  }

  /// Every value the doctor can correct in place: with the question's own
  /// box, or typed when an older server does not say which.
  bool get editable =>
      state != AiItemState.duplicate &&
      (input != null
          ? input!.isKnownType && input!.type != FormQuestionType.files
          : type == null || _typed.contains(type));

  static const _typed = {
    'text',
    'textarea',
    'number',
    'decimal',
    'string',
    'double',
    'reading',
  };

  bool get isNumber =>
      input?.isNumber ?? const {'number', 'decimal', 'double'}.contains(type);

  /// Whether [value] is a number the server would refuse.
  bool isImpossible(Object? value) {
    final q = input;
    if (q == null || !q.isNumber || q.inputFormat != null) return false;
    final n = FormValues.number(value);
    return n == null || q.range.check(n.toDouble()) == RangeCheck.hard;
  }

  /// The form question behind `input`. A reading is one number or text of
  /// its lab, not the whole list of readings.
  static FormQuestion? _input(dynamic raw, String id, String label) {
    if (raw is! Map) return null;
    final type = _str(raw['type']);
    final dictionary = _str(raw['dictionary_key']);
    // A list without its name has nothing to pick from.
    if (type == null ||
        (type == FormQuestionType.lookup && dictionary == null)) {
      return null;
    }
    final reading = type == FormQuestionType.repeatable;
    final range = NumberRange.fromJson(Map<String, dynamic>.from(raw));
    final values = _codes(raw['values']);
    return FormQuestion(
      id: id,
      question: label,
      type: !reading
          ? type
          : values.isEmpty
          ? FormQuestionType.string
          : FormQuestionType.select,
      keyboardType: reading && (range.hardMin != null || range.hardMax != null)
          ? 'number'
          : _str(raw['keyboard_type']),
      inputFormat: _str(raw['input_format']),
      dictionaryKey: dictionary,
      unit: range.unit,
      values: values,
      optionLabels: OptionLabel.mapFrom(raw['option_labels']),
      range: range,
    );
  }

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
    // The server sends `readings: []` on a plain answer too, so an empty
    // list does not make the item a lab.
    if (raw['type'] == 'repeatable' ||
        (readings is List && readings.isNotEmpty)) {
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
                // A doubt about the whole lab (low confidence) is on each
                // of its readings.
                flags: {
                  ..._codes(r['flags']),
                  ..._codes(raw['flags']),
                }.toList(),
                suggestedDate: _date(r['suggested_date']),
                input: _input(raw['input'], _str(r['key'])!, label),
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
        // "60 %" must not read as a count.
        unit: _str(raw['unit']),
        state: raw['status'] == 'conflict'
            ? AiItemState.conflict
            : AiItemState.filled,
        savedValue: current is Map ? current['value'] : null,
        savedDisplay: current is Map
            ? shown(current['value'], current['other'])
            : null,
        evidence: _str(raw['evidence']),
        confidence: _num(raw['confidence']),
        flags: _codes(raw['flags']),
        input: _input(raw['input'], qid, label),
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
      flags: _codes(raw['flags']),
      suggestedDate: _date(raw['suggested_date']),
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
    this.stopped = false,
    this.endDate,
    this.listed,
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

  /// The text says the patient no longer takes it: it is saved as over, not
  /// as a current medicine.
  final bool stopped;

  /// When it was stopped; null when the text does not say. It is then saved
  /// as stopped on an unknown day, unless the doctor gives one.
  final DateTime? endDate;

  /// The same medicine, which the patient is on already: its title.
  final String? listed;

  String get title => medicineTitle(name, strength);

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
    final listed = raw['already_listed'];
    final listedName = listed is Map ? _str(listed['name_text']) : null;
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
      stopped: raw['stopped'] == true,
      endDate: _date(raw['end_date']),
      listed: listedName == null
          ? null
          : medicineTitle(listedName, _str((listed as Map)['strength'])),
    );
  }
}

class AiDraftFile {
  const AiDraftFile({required this.name, this.id, this.kind, this.url});

  final String name;

  /// Sent back in `accepted_files` to keep it on the patient.
  final String? id;
  final String? kind;

  /// Opens the file for a while.
  final String? url;

  bool get isPhoto =>
      RegExp(r'\.(jpe?g|png|webp|gif)$', caseSensitive: false).hasMatch(name);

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
    this.warnings = const [],
    this.savedFiles = const {},
    this.applied = AiApplyResult.unknown,
  });

  /// What an earlier Apply wrote.
  final AiApplyResult applied;

  /// A photo or PDF was not read to its end: rows at its end are missing.
  static const readingIncomplete = 'reading_incomplete';

  final String id;
  final AiDraftStatus status;

  /// What the doctor should know about the whole draft.
  final List<String> warnings;

  bool get incomplete => warnings.contains(readingIncomplete);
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

  Iterable<(AiDraftSection, AiDraftItem)> get placed => [
    for (final s in sections)
      for (final i in s.items) (s, i),
  ];

  int count(AiItemState state) => items.where((i) => i.state == state).length;

  bool get isEmpty =>
      medications.isEmpty &&
      items.every((i) => i.state == AiItemState.duplicate);

  /// Read to the end, and there is nothing to review: not even a value the
  /// file already has.
  bool get foundNothing =>
      status == AiDraftStatus.ready && medications.isEmpty && items.isEmpty;

  /// Of [files], those an earlier Apply already put on the patient.
  final Set<String> savedFiles;

  /// The photos and PDFs the doctor asked to keep on the patient.
  Set<String> get keptFiles => {
    for (final f in files) ?f.id,
  }.difference(savedFiles);

  bool get isSpoken => inputType == 'audio' || inputType == 'guided';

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
      warnings: _codes(d['warnings']),
      savedFiles: d['applied'] is Map
          ? _codes(d['applied']['files']).toSet()
          : const {},
      applied: AiApplyResult.fromResponse({'data': d['applied']}),
    );
  }
}

/// One draft that waits for its review (`GET …/ai-draft`), whatever device
/// it was made on.
class AiWaiting {
  const AiWaiting({
    required this.id,
    this.answers = 0,
    this.medications = 0,
    this.files = 0,
    this.createdAt,
  });

  final String id;
  final int answers;
  final int medications;
  final int files;
  final DateTime? createdAt;

  static AiWaiting? fromJson(dynamic raw) {
    final id = raw is Map ? _str(raw['id']) : null;
    if (id == null) return null;
    return AiWaiting(
      id: id,
      answers: _num(raw['answers'])?.toInt() ?? 0,
      medications: _num(raw['medications'])?.toInt() ?? 0,
      files: _num(raw['files'])?.toInt() ?? 0,
      createdAt: _date(raw['created_at'])?.toLocal(),
    );
  }
}

/// What the next reading takes from the doctor (`meta.next`).
class AiNextPrice {
  const AiNextPrice({
    this.free = false,
    this.creditCost = 0,
    this.balance = 0,
    this.freeDaily,
    this.freeLeftToday,
  });

  /// The next one takes no credit.
  final bool free;
  final int creditCost;
  final int balance;

  /// Free ones a day and how many are left; null when it is not counted.
  final int? freeDaily;
  final int? freeLeftToday;

  bool get isShort => !free && balance < creditCost;

  static AiNextPrice? fromJson(dynamic raw) => raw is! Map
      ? null
      : AiNextPrice(
          free: raw['free'] == true,
          creditCost: _num(raw['credit_cost'])?.toInt() ?? 0,
          balance: _num(raw['balance'])?.toInt() ?? 0,
          freeDaily: _num(raw['free_daily'])?.toInt(),
          freeLeftToday: _num(raw['free_left_today'])?.toInt(),
        );
}

/// The drafts of a patient that wait, newest first, and the next price.
class AiQueue {
  const AiQueue({this.waiting = const [], this.next});

  final List<AiWaiting> waiting;
  final AiNextPrice? next;

  static AiQueue fromResponse(dynamic body) {
    final d = _data(body);
    final meta = body is Map ? body['meta'] : null;
    return AiQueue(
      waiting: d is List
          ? d.map(AiWaiting.fromJson).whereType<AiWaiting>().toList()
          : const [],
      next: meta is Map ? AiNextPrice.fromJson(meta['next']) : null,
    );
  }
}

/// What Apply sends.
class AiDraftDecision {
  const AiDraftDecision({
    this.accepted = const {},
    this.edited = const {},
    this.dates = const {},
    this.timed = const {},
    this.medications = const {},
    this.stopListed = const {},
    this.stopDates = const {},
    this.replace = const {},
    this.files = const {},
    this.keepRest = false,
  });

  /// Item ids: a question id, or a reading key ("71.0").
  final Set<String> accepted;
  final Map<String, AiEdit> edited;

  /// Reading key → the date the doctor gave.
  final Map<String, DateTime> dates;

  /// The readings of [dates] whose hour the doctor gave too.
  final Set<String> timed;
  final Set<String> medications;

  /// Draft medicines that stop the one already in the list instead of adding
  /// a second.
  final Set<String> stopListed;

  /// Draft medicine → the day it was stopped, when the text gave none.
  final Map<String, DateTime> stopDates;

  /// Conflicts where the doctor took the new value (item ids).
  final Set<String> replace;

  /// Draft file ids to keep on the patient.
  final Set<String> files;

  /// What was not accepted stays in the draft, for another day.
  final bool keepRest;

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
        if (!e.key.contains('.')) '${_qid(e.key)}': e.value.toJson(),
    },
    if (edited.keys.any((k) => k.contains('.')))
      'edited_readings': {
        for (final e in edited.entries)
          if (e.key.contains('.')) e.key: e.value.text,
      },
    'replace': {for (final id in replace) _qid(id)}.toList(),
    'reading_dates': {
      for (final e in dates.entries)
        e.key: timed.contains(e.key)
            ? '${dayText(e.value)} ${_hour(e.value)}'
            : dayText(e.value),
    },
    'accepted_medications': medications.toList(),
    if (stopListed.isNotEmpty) 'stop_listed': stopListed.toList(),
    if (stopDates.isNotEmpty)
      'stop_dates': {
        for (final e in stopDates.entries) e.key: dayText(e.value),
      },
    'accepted_files': files.toList(),
    if (keepRest) 'keep_rest': true,
  };

  static String _hour(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:'
      '${d.minute.toString().padLeft(2, '0')}';
}

/// What Apply wrote, and why it left out an accepted item.
class AiApplyResult {
  const AiApplyResult({
    this.answers = const {},
    this.readings = const {},
    this.medications = const {},
    this.skipped = const {},
    this.isKnown = true,
  });

  /// The server did not say: nothing is reported as left out.
  static const unknown = AiApplyResult(isKnown: false);

  final Set<String> answers;
  final Set<String> readings;
  final Set<String> medications;

  /// Item id → the reason key.
  final Map<String, String> skipped;
  final bool isKnown;

  static AiApplyResult fromResponse(dynamic body) {
    final d = _data(body);
    if (d is! Map || d['answers'] is! List) return unknown;
    final skipped = d['skipped'];
    return AiApplyResult(
      answers: _codes(d['answers']).toSet(),
      readings: _codes(d['readings']).toSet(),
      medications: {
        ..._codes(d['medications']),
        ..._codes(d['medications_stopped']),
      },
      skipped: {
        if (skipped is List)
          for (final s in skipped)
            if (s is Map && _str(s['key']) != null)
              _str(s['key'])!: _str(s['reason']) ?? '',
      },
    );
  }

  /// The accepted things that are not in the file now. A reading that was
  /// already there is not one of them.
  List<AiNotSaved> notSaved(AiDraft draft, AiDraftDecision decision) {
    if (!isKnown) return const [];
    return [
      for (final (s, i) in draft.placed)
        if (decision.accepted.contains(i.id) &&
            !(i.isReading ? readings : answers).contains(i.id) &&
            skipped[i.id] != 'duplicate')
          AiNotSaved(
            id: i.id,
            questionId: i.questionId,
            sectionId: s.id,
            label: i.label,
            value: decision.edited[i.id]?.text ?? i.valueText,
            date: decision.dates[i.id] ?? i.date,
            reason: skipped[i.id],
          ),
      for (final m in draft.medications)
        if (decision.medications.contains(m.id) && !medications.contains(m.id))
          AiNotSaved(id: m.id, label: m.title, value: m.detail),
    ];
  }
}

/// An accepted item the server did not write.
class AiNotSaved {
  const AiNotSaved({
    required this.id,
    required this.label,
    required this.value,
    this.questionId,
    this.sectionId,
    this.date,
    this.reason,
  });

  final String id;

  /// Where it can be entered by hand; null for a medicine.
  final String? questionId;
  final String? sectionId;
  final String label;
  final String value;
  final DateTime? date;

  /// The server's reason key; null when it gave none.
  final String? reason;

  /// The line shown (an English key for `context.tr`).
  String get message => switch (reason) {
    'conflict' => 'The file has another answer now, so it was kept.',
    'needs_date' => 'It has no date.',
    'unit_not_accepted' => 'It is in a unit this field does not take.',
    'locked' => 'This section is locked because the case was submitted.',
    'out_of_range' => 'Outside the possible range.',
    _ => 'This question is not asked in this file now.',
  };
}

/// One prompt of guided discharge.
class GuidedPrompt {
  const GuidedPrompt({
    required this.prompt,
    this.promptAr,
    this.questionId,
    this.sectionId,
    this.section,
  });

  final String prompt;
  final String? promptAr;
  final String? questionId;
  final String? sectionId;

  /// The section's name; null for the medicines.
  final String? section;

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
                    section: _str(s['section']),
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
