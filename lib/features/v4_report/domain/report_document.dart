// The v4 report document (RP-1/RP-4): `data.document` of
// `GET v4/patients/{id}/report?scope=file|episode&lang=en|ar`. The server
// has already grouped each section into blocks (numbers, yes_no, pairs,
// readings, calculations, files) and formatted the values; the app only
// lays them out. Read leniently: unknown blocks and kinds are skipped.
// Fixture: EGYAKINAPP/tests/Fixtures/api/v4/report-document.json.

enum ReportScope {
  file,
  episode;

  String get wire => name;
}

enum ReportLang {
  en,
  ar;

  String get wire => name;

  static ReportLang? of(String? wire) =>
      values.where((l) => l.wire == wire).firstOrNull;
}

/// Who reads the report: a doctor gets the whole file, the patient a short
/// page in plain words.
enum ReportAudience {
  doctor,
  patient;

  String get wire => name;
}

String? _str(dynamic v) {
  final s = v?.toString().trim();
  return s == null || s.isEmpty ? null : s;
}

int? _int(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}');

DateTime? _date(dynamic v) => DateTime.tryParse('${v ?? ''}');

List<T> _list<T>(dynamic raw, T? Function(Map) read) => raw is List
    ? raw.whereType<Map>().map(read).whereType<T>().toList()
    : <T>[];

/// One reading of a repeating question: a value on a date.
class ReportReading {
  const ReportReading({this.date, required this.value, this.flag});

  final String? date;
  final String value;

  /// `high` or `low` when out of range.
  final String? flag;
}

/// One answered (or missing) question.
class ReportItem {
  const ReportItem({
    required this.id,
    required this.question,
    required this.kind,
    this.text,
    this.items = const [],
    this.readings = const [],
    this.number,
    this.unit,
    this.flag,
    this.missing = false,
    this.aiUnreviewed = false,
    this.carriedUnconfirmed = false,
  });

  final int id;
  final String question;

  /// number, text, list, readings, state, files or empty.
  final String kind;
  final String? text;
  final List<String> items;
  final List<ReportReading> readings;
  final String? number;
  final String? unit;
  final String? flag;
  final bool missing;
  final bool aiUnreviewed;
  final bool carriedUnconfirmed;

  /// The value as one line.
  String get shown => switch (kind) {
    'list' => items.isEmpty ? (text ?? '') : items.join(', '),
    _ => text ?? '',
  };

  static ReportItem? fromJson(Map m, {String? hideFilesAs}) {
    final id = _int(m['id']);
    final question = _str(m['question']);
    if (id == null || question == null) return null;
    final number = m['number'];
    final items = m['items'] is List
        ? (m['items'] as List).map(_str).whereType<String>().toList()
        : const <String>[];
    final hideNames = hideFilesAs != null && m['kind'] == 'files';
    return ReportItem(
      id: id,
      question: question,
      kind: _str(m['kind']) ?? 'text',
      text: hideNames ? null : _str(m['text']),
      items: hideNames
          ? [for (var i = 1; i <= items.length; i++) '$hideFilesAs $i']
          : items,
      readings: _list(
        m['readings'],
        (r) => _str(r['value']) == null
            ? null
            : ReportReading(
                date: _str(r['date']),
                value: _str(r['value'])!,
                flag: _str(r['flag']),
              ),
      ),
      number: number == null
          ? null
          : (number is num && number == number.truncate()
                ? '${number.toInt()}'
                : '$number'),
      unit: _str(m['unit']),
      flag: _str(m['flag']),
      missing: m['missing'] == true,
      aiUnreviewed: m['ai_unreviewed'] == true,
      carriedUnconfirmed: m['carried_unconfirmed'] == true,
    );
  }
}

/// A group of a section's items that prints the same way.
class ReportBlock {
  const ReportBlock({
    required this.type,
    this.questionIds = const [],
    this.present = const [],
    this.absent = const [],
    this.unanswered = const [],
  });

  /// numbers, yes_no, pairs, readings, calculations or files.
  final String type;
  final List<int> questionIds;
  final List<int> present;
  final List<int> absent;
  final List<int> unanswered;

  static List<int> _ids(dynamic v) =>
      v is List ? v.map(_int).whereType<int>().toList() : <int>[];

  static ReportBlock? fromJson(Map m) {
    final type = _str(m['type']);
    if (type == null) return null;
    return ReportBlock(
      type: type,
      questionIds: _ids(m['question_ids']),
      present: _ids(m['present']),
      absent: _ids(m['absent']),
      unanswered: _ids(m['unanswered']),
    );
  }
}

/// The table of a repeating section (dialysis sessions, visits).
class ReportRecords {
  const ReportRecords({required this.columns, required this.rows});

  final List<String> columns;
  final List<({String? date, List<String> cells})> rows;

  static ReportRecords? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final columns = _list(raw['columns'], (c) {
      final q = _str(c['question']);
      if (q == null) return null;
      final unit = _str(c['unit']);
      return unit == null ? q : '$q ($unit)';
    });
    final rows = _list(raw['rows'], (r) {
      final cells = r['cells'] is List
          ? (r['cells'] as List).map((c) => _str(c) ?? '—').toList()
          : <String>[];
      return (date: _str(r['date']), cells: cells);
    });
    if (rows.isEmpty) return null;
    return ReportRecords(columns: columns, rows: rows);
  }
}

class ReportSection {
  const ReportSection({
    required this.name,
    this.depth = 0,
    this.sharedWith = const [],
    this.items = const [],
    this.blocks = const [],
    this.records,
  });

  final String name;
  final int depth;

  /// Episode names a patient-wide section is shared by.
  final List<String> sharedWith;
  final List<ReportItem> items;
  final List<ReportBlock> blocks;
  final ReportRecords? records;

  ReportItem? item(int id) {
    for (final i in items) {
      if (i.id == id) return i;
    }
    return null;
  }

  List<ReportItem> itemsOf(List<int> ids) =>
      ids.map(item).whereType<ReportItem>().toList();

  static ReportSection? fromJson(
    Map m,
    ReportLang lang, {
    String? hideFilesAs,
  }) {
    final name = lang == ReportLang.ar
        ? (_str(m['name_ar']) ?? _str(m['name']))
        : _str(m['name']);
    if (name == null) return null;
    return ReportSection(
      name: name,
      depth: _int(m['depth']) ?? 0,
      sharedWith: m['shared_with'] is List
          ? (m['shared_with'] as List).map(_str).whereType<String>().toList()
          : const [],
      items: _list(
        m['items'],
        (i) => ReportItem.fromJson(i, hideFilesAs: hideFilesAs),
      ),
      blocks: _list(m['blocks'], ReportBlock.fromJson),
      records: ReportRecords.fromJson(m['records']),
    );
  }
}

class ReportEpisode {
  const ReportEpisode({
    required this.id,
    required this.name,
    this.status,
    this.registryNo,
    this.startedAt,
    this.endedAt,
    this.completeness,
    this.focus = false,
  });

  final int id;
  final String name;

  /// open, submitted, ended …
  final String? status;
  final String? registryNo;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final int? completeness;
  final bool focus;

  static ReportEpisode? fromJson(Map m, ReportLang lang) {
    final id = _int(m['id']);
    final name = lang == ReportLang.ar
        ? (_str(m['name_ar']) ?? _str(m['name']))
        : _str(m['name']);
    if (id == null || name == null) return null;
    return ReportEpisode(
      id: id,
      name: name,
      status: _str(m['status']),
      registryNo: _str(m['registry_no']),
      startedAt: _date(m['started_at']),
      endedAt: _date(m['ended_at']),
      completeness: _int(m['completeness']),
      focus: m['focus'] == true,
    );
  }
}

class ReportEpisodeBlock {
  const ReportEpisodeBlock({required this.episode, required this.sections});

  final ReportEpisode episode;
  final List<ReportSection> sections;
}

/// A lab row of the by-date table.
class ReportLabRow {
  const ReportLabRow({
    required this.label,
    this.unit,
    this.refMin,
    this.refMax,
    this.values = const {},
    this.isVital = false,
  });

  /// `group: vital`: pulse, blood pressure, weight… have their own table.
  final bool isVital;
  final String label;
  final String? unit;
  final num? refMin;
  final num? refMax;

  /// date → (value, flag).
  final Map<String, ({String value, String? flag})> values;
}

class ReportMedicine {
  const ReportMedicine({
    required this.name,
    this.strength,
    this.dose,
    this.route,
    this.frequency,
    this.setting,
    this.startDate,
    this.endDate,
    this.ongoing = false,
  });

  final String name;
  final String? strength;
  final String? dose;
  final String? route;
  final String? frequency;

  /// current, discharge …
  final String? setting;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool ongoing;

  String get detail =>
      [?dose, ?route, ?frequency].where((s) => s.isNotEmpty).join(' · ');
}

class ReportCalculation {
  const ReportCalculation({
    required this.name,
    this.value,
    this.unit,
    this.message,
    this.method,
    this.date,
  });

  final String name;
  final String? value;
  final String? unit;

  /// Why it could not be worked out.
  final String? message;
  final String? method;
  final String? date;
}

class ReportKeyNumber {
  const ReportKeyNumber({
    required this.label,
    required this.value,
    this.unit,
    this.flag,
    this.date,
  });

  final String label;
  final String value;
  final String? unit;
  final String? flag;
  final String? date;
}

class ReportFile {
  const ReportFile({required this.name, this.question, this.date});

  final String name;
  final String? question;
  final String? date;
}

class ReportAttention {
  const ReportAttention({
    this.missingRequired = 0,
    this.outOfRange = 0,
    this.aiUnreviewed = 0,
    this.carriedUnconfirmed = 0,
  });

  final int missingRequired;
  final int outOfRange;
  final int aiUnreviewed;
  final int carriedUnconfirmed;

  int get total =>
      missingRequired + outOfRange + aiUnreviewed + carriedUnconfirmed;
}

class ReportDocument {
  const ReportDocument({
    required this.scope,
    required this.lang,
    this.masked = false,
    this.patientName,
    this.age,
    this.gender,
    this.hospital,
    this.department,
    this.center,
    this.registryNumbers = const [],
    this.doctor,
    this.careTeam = const [],
    this.focusEpisodeId,
    this.episodes = const [],
    this.sharedSections = const [],
    this.episodeBlocks = const [],
    this.keyNumbers = const [],
    this.labDates = const [],
    this.labs = const [],
    this.medicines = const [],
    this.calculations = const [],
    this.files = const [],
    this.followUpDate,
    this.diagnosis,
    this.note,
    this.noteDoctor,
    this.attention = const ReportAttention(),
    this.glance = const [],
    this.generatedAt,
  });

  final ReportScope scope;
  final ReportLang lang;
  final bool masked;
  final String? patientName;
  final int? age;
  final String? gender;
  final String? hospital;
  final String? department;
  final String? center;
  final List<String> registryNumbers;
  final String? doctor;
  final List<String> careTeam;
  final int? focusEpisodeId;
  final List<ReportEpisode> episodes;
  final List<ReportSection> sharedSections;
  final List<ReportEpisodeBlock> episodeBlocks;
  final List<ReportKeyNumber> keyNumbers;
  final List<String> labDates;
  final List<ReportLabRow> labs;
  final List<ReportMedicine> medicines;
  final List<ReportCalculation> calculations;
  final List<ReportFile> files;
  final DateTime? followUpDate;
  final String? diagnosis;
  final String? note;
  final String? noteDoctor;
  final ReportAttention attention;
  final List<String> glance;
  final DateTime? generatedAt;

  static List<String> _strings(dynamic v) =>
      v is List ? v.map(_str).whereType<String>().toList() : <String>[];

  static ReportDocument? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final lang = raw['locale'] == 'ar' ? ReportLang.ar : ReportLang.en;
    final scope = raw['scope'] == 'episode'
        ? ReportScope.episode
        : ReportScope.file;
    final patient = raw['patient'] is Map ? raw['patient'] as Map : const {};
    final labs = raw['labs'] is Map ? raw['labs'] as Map : const {};
    final att = raw['attention'] is Map ? raw['attention'] as Map : const {};
    final note = raw['note'] is Map ? raw['note'] as Map : null;
    final outOfRange = att['out_of_range'];
    // A file is often named after the patient: a masked report numbers them.
    final hideFilesAs = raw['masked'] == true
        ? (lang == ReportLang.ar ? 'ملف' : 'File')
        : null;
    var file = 0;
    return ReportDocument(
      scope: scope,
      lang: lang,
      masked: raw['masked'] == true,
      patientName: _str(patient['name']),
      age: _int(patient['age']),
      gender: _str(patient['gender']),
      hospital: _str(patient['hospital']),
      department: _str(patient['department']),
      center: _str(patient['center']),
      registryNumbers: _strings(patient['registry_numbers']),
      doctor: _str(patient['doctor']),
      careTeam: _strings(patient['care_team']),
      focusEpisodeId: _int(raw['focus_episode_id']),
      episodes: _list(raw['episodes'], (m) => ReportEpisode.fromJson(m, lang)),
      sharedSections: _list(
        raw['shared_sections'],
        (m) => ReportSection.fromJson(m, lang, hideFilesAs: hideFilesAs),
      ),
      episodeBlocks: _list(raw['episode_blocks'], (m) {
        final ep = m['episode'] is Map
            ? ReportEpisode.fromJson(m['episode'] as Map, lang)
            : null;
        if (ep == null) return null;
        return ReportEpisodeBlock(
          episode: ep,
          sections: _list(
            m['sections'],
            (s) => ReportSection.fromJson(s, lang, hideFilesAs: hideFilesAs),
          ),
        );
      }),
      keyNumbers: _list(raw['key_numbers'], (m) {
        final label = _str(m['label']);
        final value = _str(m['value']);
        if (label == null || value == null) return null;
        return ReportKeyNumber(
          label: label,
          value: value,
          unit: _str(m['unit']),
          flag: _str(m['flag']),
          date: _str(m['date']),
        );
      }),
      labDates: _strings(labs['dates']),
      labs: _list(labs['rows'], (m) {
        final label = _str(m['label']);
        if (label == null) return null;
        final values = <String, ({String value, String? flag})>{};
        final raws = m['values'];
        if (raws is Map) {
          raws.forEach((k, v) {
            if (v is Map && _str(v['value']) != null) {
              values['$k'] = (value: _str(v['value'])!, flag: _str(v['flag']));
            }
          });
        }
        return ReportLabRow(
          label: label,
          isVital: m['group'] == 'vital',
          unit: _str(m['unit']),
          refMin: m['ref_min'] is num ? m['ref_min'] as num : null,
          refMax: m['ref_max'] is num ? m['ref_max'] as num : null,
          values: values,
        );
      }),
      medicines: _list(raw['medicines'], (m) {
        final name = _str(m['name']);
        if (name == null) return null;
        return ReportMedicine(
          name: name,
          strength: _str(m['strength']),
          dose: _str(m['dose']),
          // The words; an older server sends the codes only.
          route: _str(m['route_label']) ?? _str(m['route']),
          frequency: _str(m['frequency_label']) ?? _str(m['frequency']),
          setting: _str(m['setting']),
          startDate: _date(m['start_date']),
          endDate: _date(m['end_date']),
          ongoing: m['ongoing'] == true,
        );
      }),
      calculations: _list(raw['calculations'], (m) {
        final name = lang == ReportLang.ar
            ? (_str(m['name_ar']) ?? _str(m['name']))
            : _str(m['name']);
        if (name == null) return null;
        return ReportCalculation(
          name: name,
          value: _str(m['value']),
          unit: _str(m['unit']),
          message: _str(m['message']),
          method: _str(m['method']),
          date: _str(m['date']),
        );
      }),
      files: _list(raw['files'], (m) {
        final name = _str(m['name']);
        if (name == null) return null;
        file++;
        return ReportFile(
          name: hideFilesAs == null ? name : '$hideFilesAs $file',
          question: _str(m['question']),
          date: _str(m['date']),
        );
      }),
      followUpDate: _date(raw['follow_up_date']),
      diagnosis: _str(raw['diagnosis']),
      note: note == null ? null : _str(note['text']),
      noteDoctor: note == null ? null : _str(note['doctor']),
      attention: ReportAttention(
        missingRequired: _int(att['missing_required']) ?? 0,
        outOfRange: outOfRange is List ? outOfRange.length : 0,
        aiUnreviewed: _int(att['ai_unreviewed']) ?? 0,
        carriedUnconfirmed: _int(att['carried_unconfirmed']) ?? 0,
      ),
      glance: _strings(raw['glance']),
      generatedAt: _date(raw['generated_at']),
    );
  }
}
