import '../../v4_form/domain/computed_details.dart';
import '../../v4_form/domain/form_models.dart';
import '../../v4_form/domain/number_range.dart';
import '../../v4_form/domain/question_search.dart';
import '../../v4_form/domain/reading_moment.dart';
import '../../v4_patient_api/patient_api_models.dart' show Observation;
import 'lab_trends.dart' show LabSeries;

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
    this.computed = false,
    this.closed = false,
  });

  /// Only a closed registry's form asks for it: its readings are shown, and
  /// no new one can be added.
  final bool closed;

  /// A lab of an open form that a number is typed for.
  bool get takesNumbers => !extra && !computed && !closed && isNumber;

  /// Worked out from another lab (eGFR): read only, no readings behind it.
  final bool computed;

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

  factory LabRow.of(
    FormQuestion q, {
    Set<String> episodeIds = const {},
    bool closed = false,
  }) => LabRow(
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
        closed: closed,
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

/// The table: rows (labs), date columns (oldest first, as in the chart) and
/// the cells.
class LabTable {
  const LabTable({
    this.rows = const [],
    this.dates = const [],
    this.cells = const {},
    this.extraQuestionId,
  });

  final List<LabRow> rows;

  /// Day columns, oldest first. A null entry is the "No date" column, last.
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

  /// A value as the table and the lists show it: 4.2986 is "4.3".
  static String shown(num n) =>
      formatComputedNumber(n, digits: n.abs() < 0.1 ? 3 : 2);

  /// "2", not "2.0"; every digit that is stored, for a box to correct.
  static String number(num n) =>
      n == n.roundToDouble() ? n.toInt().toString() : n.toString();

  /// The row of the eGFR, which stands under creatinine.
  static const egfrKey = 'egfr';
  static const creatinineId = '71';

  /// Code of the generic question that holds extra labs (assumed, P2-L13).
  static const extraLabCode = 'additional_lab';

  /// The readings of labs that are not among [questions].
  static List<Observation> withoutRow(
    Iterable<FormQuestion> questions,
    List<Observation> observations,
  ) {
    final asked = {
      for (final q in questions)
        if (q.type == FormQuestionType.repeatable) q.id,
    };
    return [
      for (final o in observations)
        if (o.typedName == null && !asked.contains(o.questionId)) o,
    ];
  }

  /// Builds the table from the form's repeatable questions and the
  /// patient's observations. Readings of unknown questions without a
  /// typed name are left out. [episodesOf] says, by question id, which
  /// episodes' forms have the question. [closedQuestions] are those of closed
  /// registries: one gets a row when it has a reading.
  factory LabTable.build(
    Iterable<FormQuestion> questions,
    List<Observation> observations, {
    Map<String, Set<String>> episodesOf = const {},
    Iterable<FormQuestion> closedQuestions = const [],
    LabSeries? egfr,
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
    final missing = withoutRow(questions, observations);
    for (final q in closedQuestions) {
      if (q.type != FormQuestionType.repeatable ||
          q.code == extraLabCode ||
          byQuestion.containsKey(q.id) ||
          !missing.any((o) => o.questionId == q.id)) {
        continue;
      }
      final row = LabRow.of(q, closed: true);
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
      final day = o.moment?.day;
      final dk = dayKey(day);
      days[dk] = day;
      final cell = cells['${row.key}|$dk'] ??= [];
      if (!cell.any((x) => isSameReading(x, o))) cell.add(o);
    }
    final dates = days.values.whereType<DateTime>().toList()
      ..sort();
    // List.sort may move equals, so their place in the form is compared too.
    final ordered = [...rows, ...extras.values].indexed.toList()
      ..sort((a, b) {
        final byOrder = LabRow.inOrder(a.$2, b.$2);
        return byOrder != 0 ? byOrder : a.$1 - b.$1;
      });
    final shownRows = [for (final (_, row) in ordered) row];
    if (egfr != null && !egfr.isEmpty) {
      final row = LabRow(
        key: egfrKey,
        name: egfr.label,
        unit: egfr.unit,
        range: NumberRange(
          unit: egfr.unit,
          refMin: egfr.refMin,
          refMax: egfr.refMax,
        ),
        computed: true,
      );
      for (final (i, p) in egfr.points.indexed) {
        // Under a day of the table only: it has no reading of its own.
        final dk = dayKey(p.date);
        if (!days.containsKey(dk)) continue;
        (cells['$egfrKey|$dk'] ??= []).add(
          Observation(
            id: 'egfr-$i',
            questionId: egfrKey,
            value: p.value,
            observedAt: p.observedAt,
            moment: ReadingMoment(p.date),
          ),
        );
      }
      final creatinine = shownRows.indexWhere(
        (r) => r.questionId == creatinineId,
      );
      shownRows.insert(creatinine + 1, row);
    }
    return LabTable(
      rows: shownRows,
      dates: [...dates, if (days.containsKey('')) null],
      cells: cells,
      extraQuestionId: extraId,
    );
  }
}
