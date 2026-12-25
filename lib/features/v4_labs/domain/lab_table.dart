import '../../v4_form/domain/form_models.dart';
import '../../v4_form/domain/number_range.dart';
import '../../v4_form/domain/question_search.dart';
import '../../v4_patient_api/patient_api_models.dart' show Observation;

/// One row of the lab × date table: a listed lab (a repeatable form
/// question) or an extra lab the doctor typed (G22).
class LabRow {
  const LabRow({
    required this.key,
    required this.name,
    this.questionId,
    this.code,
    this.unit,
    this.units = const [],
    this.range = const NumberRange(),
    this.extra = false,
    this.episodeIds = const {},
    this.isNumber = true,
    this.isChoice = false,
    this.searchTerms = const [],
    this.labRank,
  });

  /// Other names it is searched by: full, short and Arabic.
  final List<String> searchTerms;

  /// Its place among the usual kidney labs (the server's order).
  final int? labRank;

  /// Answered from a list of options.
  final bool isChoice;

  /// False for findings answered in words (casts, a CT summary).
  final bool isNumber;

  /// The vital signs of the question bank; every other lab row is a lab.
  static const _vitalQuestionIds = {
    '48', // Heart rate
    '49', // Respiratory rate
    '50', // SBP
    '51', // DBP
    '52', // GCS
    '53', // Oxygen saturation
    '54', // Temperature
    '159', // Total UOP per day
  };

  bool get isVital => _vitalQuestionIds.contains(questionId);

  /// The name without the unit written at its end ("Urea mg/dl"), for a row
  /// that shows the unit by itself.
  String get nameWithoutUnit {
    String plain(String s) =>
        s.toLowerCase().replaceAll('gm', 'g').replaceAll(RegExp(r'\s'), '');
    final own = unit;
    if (own == null) return name;
    final match = RegExp(r'^(.*\S)\s+[(/]?([^\s(]+?)\)?$').firstMatch(name);
    return match != null && plain(match[2]!) == plain(own) ? match[1]! : name;
  }

  /// `q{questionId}` for a listed lab, `x{typed name}` for an extra one.
  final String key;
  final String name;
  final String? questionId;
  final String? code;
  final String? unit;
  final List<UnitOption> units;
  final NumberRange range;

  /// Typed by a doctor; not reviewed by the admin yet.
  final bool extra;

  /// The open episodes whose form asks for this lab; empty when only one
  /// form was read.
  final Set<String> episodeIds;

  factory LabRow.of(FormQuestion q, {Set<String> episodeIds = const {}}) =>
      LabRow(
        key: 'q${q.id}',
        name: q.question,
        questionId: q.id,
        code: q.code,
        unit: q.unit,
        units: q.units,
        range: q.range,
        episodeIds: episodeIds,
        isNumber: q.readingType == null && q.keyboardType != 'text',
        isChoice:
            q.readingType == FormQuestionType.select ||
            q.readingType == FormQuestionType.multiple,
        searchTerms: q.searchTerms,
        labRank: q.labRank,
      );

  /// The usual kidney labs, the other labs, then the vital signs.
  static int inOrder(LabRow a, LabRow b) {
    int group(LabRow r) => r.labRank != null
        ? 0
        : r.isVital
        ? 2
        : 1;
    final byGroup = group(a) - group(b);
    return byGroup != 0 ? byGroup : (a.labRank ?? 0) - (b.labRank ?? 0);
  }

  SearchMatch? matchFor(QuestionSearch search) =>
      search.matchNames([name, ?code, ...searchTerms]);

  /// The main unit first, then the accepted ones (G23).
  List<String> get unitChoices => UnitOption.choices(unit, units);
}

/// The table: rows (labs), date columns (newest first) and the cells.
class LabTable {
  const LabTable({
    this.rows = const [],
    this.dates = const [],
    this.cells = const {},
    this.extraQuestionId,
  });

  final List<LabRow> rows;

  /// Day columns, newest first. A null entry is the "No date" column, last.
  final List<DateTime?> dates;

  /// `rowKey|yyyy-mm-dd` (or `rowKey|` for no date) → readings that day.
  final Map<String, List<Observation>> cells;

  /// The generic "additional lab" question (G22), when the form has one.
  final String? extraQuestionId;

  bool get isEmpty => cells.isEmpty;
  bool get hasNoDate => dates.contains(null);

  List<Observation> cell(LabRow row, DateTime? day) =>
      cells['${row.key}|${dayKey(day)}'] ?? const [];

  /// Rows that have at least one reading.
  List<LabRow> get rowsWithReadings => [
    for (final r in rows)
      if (dates.any((d) => cell(r, d).isNotEmpty)) r,
  ];

  static String dayKey(DateTime? d) => d == null
      ? ''
      : '${d.year.toString().padLeft(4, '0')}-'
            '${d.month.toString().padLeft(2, '0')}-'
            '${d.day.toString().padLeft(2, '0')}';

  /// The same value at the same time. One reading saved in two episodes, or
  /// once as an old single answer and once in the list, is still one.
  static bool isSameReading(Observation a, Observation b) =>
      a.value == b.value &&
      a.valueText == b.valueText &&
      a.observedAt == b.observedAt;

  /// "2", not "2.0".
  static String number(num n) =>
      n == n.roundToDouble() ? n.toInt().toString() : n.toString();

  /// Code of the generic question that holds extra labs (assumed, P2-L13).
  static const extraLabCode = 'additional_lab';

  /// Builds the table from the form's repeatable questions and the
  /// patient's observations. Readings of unknown questions without a
  /// typed name are left out. [episodesOf] says, by question id, which
  /// episodes' forms have the question.
  factory LabTable.build(
    Iterable<FormQuestion> questions,
    List<Observation> observations, {
    Map<String, Set<String>> episodesOf = const {},
  }) {
    final rows = <LabRow>[];
    final byQuestion = <String, LabRow>{};
    String? extraId;
    for (final q in questions) {
      if (q.code == extraLabCode) {
        extraId = q.id;
        continue;
      }
      if (q.type != FormQuestionType.repeatable ||
          byQuestion.containsKey(q.id)) {
        continue;
      }
      final row = LabRow.of(q, episodeIds: episodesOf[q.id] ?? const {});
      byQuestion[q.id] = row;
      rows.add(row);
    }
    final extras = <String, LabRow>{};
    final cells = <String, List<Observation>>{};
    final days = <String, DateTime?>{};
    for (final o in observations) {
      LabRow? row;
      final typed = o.typedName;
      if (typed != null) {
        final key = 'x${typed.toLowerCase()}';
        row = extras[key] ??= LabRow(
          key: key,
          name: typed,
          questionId: o.questionId,
          unit: o.typedUnit ?? o.unit,
          extra: true,
        );
      } else {
        row = byQuestion[o.questionId];
      }
      if (row == null) continue;
      final at = o.observedAt?.toLocal();
      final day = at == null ? null : DateTime(at.year, at.month, at.day);
      final dk = dayKey(day);
      days[dk] = day;
      final cell = cells['${row.key}|$dk'] ??= [];
      if (!cell.any((x) => isSameReading(x, o))) cell.add(o);
    }
    final dates = days.values.whereType<DateTime>().toList()
      ..sort((a, b) => b.compareTo(a));
    // List.sort may move equals, so their place in the form is compared too.
    final ordered = [...rows, ...extras.values].indexed.toList()
      ..sort((a, b) {
        final byOrder = LabRow.inOrder(a.$2, b.$2);
        return byOrder != 0 ? byOrder : a.$1 - b.$1;
      });
    return LabTable(
      rows: [for (final (_, row) in ordered) row],
      dates: [...dates, if (days.containsKey('')) null],
      cells: cells,
      extraQuestionId: extraId,
    );
  }
}
