import 'dart:math' as math;

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/material.dart';

import '../domain/report_document.dart';

/// Words of the report itself. They follow the report's language (the one
/// chosen for the PDF), not the app's, so the preview matches the PDF.
const _words = <String, (String, String)>{
  'title': ('Patient medical report', 'التقرير الطبي للمريض'),
  'patient': ('Patient', 'المريض'),
  'agesex': ('Age / sex', 'السن / النوع'),
  'hospital': ('Hospital', 'المستشفى'),
  'doctor': ('Doctor', 'الطبيب'),
  'registry': ('Registry no.', 'رقم السجل'),
  'male': ('Male', 'ذكر'),
  'female': ('Female', 'أنثى'),
  'glance': ('At a glance', 'ملخص سريع'),
  'keynumbers': ('Key numbers', 'أرقام رئيسية'),
  'labs': ('Laboratory', 'التحاليل'),
  'vitals': ('Vital signs and measurements', 'العلامات الحيوية والقياسات'),
  'vital': ('Measurement', 'القياس'),
  'lab': ('Test', 'التحليل'),
  'range': ('Reference', 'الطبيعي'),
  'lastdates': ('Last 5 of {n} dates', 'آخر 5 تواريخ من {n}'),
  'alldates': ('Show all dates', 'عرض كل التواريخ'),
  'fewdates': ('Show the last 5 dates', 'عرض آخر 5 تواريخ'),
  'meds': ('Medicines', 'الأدوية'),
  'calcs': ('Calculations', 'الحسابات'),
  'files': ('Files', 'الملفات'),
  'episodes': ('Episodes', 'الحلقات'),
  'shared': ('Patient data', 'بيانات المريض'),
  'sharedwith': ('Shared with', 'مشترك مع'),
  'present': ('Present', 'موجود'),
  'absent': ('Absent', 'غير موجود'),
  'unanswered': ('Not answered', 'بدون إجابة'),
  'high': ('high', 'مرتفع'),
  'low': ('low', 'منخفض'),
  'followup': ('Follow-up', 'المتابعة'),
  'note': ("Doctor's note", 'ملاحظة الدكتور'),
  'open': ('open', 'مفتوحة'),
  'ended': ('closed', 'مغلقة'),
  'submitted': ('submitted', 'تم الإرسال'),
  'ongoing': ('ongoing', 'مستمر'),
  'current': ('Current', 'حالي'),
  'discharge': ('Discharge', 'عند الخروج'),
  'in_hospital': ('In hospital', 'أثناء الإقامة'),
  'icu': ('ICU', 'العناية المركزة'),
  'ai': ('AI answer, not reviewed', 'إجابة ذكاء اصطناعي لم تُراجع'),
  'carried': ('Carried over, not confirmed', 'منقولة وغير مؤكدة'),
  'masked': ('Identity hidden', 'الاسم مخفي'),
  'generated': ('Generated', 'تاريخ الإصدار'),
  'whole': ('Whole file', 'الملف كله'),
  'none': ('Nothing recorded', 'لا يوجد'),
  'cannot': ('Could not be calculated', 'تعذر الحساب'),
};

String _w(ReportDocument d, String key) {
  final w = _words[key];
  if (w == null) return key;
  return d.lang == ReportLang.ar ? w.$2 : w.$1;
}

const _monthsEn = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];
const _monthsAr = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

// Dates are written by hand: no locale data to load, and the report's
// language (not the app's) decides the month names. Digits stay Latin, as
// in the PDF.
String _short(ReportDocument d, String iso) {
  final v = DateTime.tryParse(iso);
  return v == null ? iso : _dm(d, v);
}

String _dm(ReportDocument d, DateTime v) =>
    '${v.day} ${(d.lang == ReportLang.ar ? _monthsAr : _monthsEn)[v.month - 1]}';

String _day(ReportDocument d, DateTime v) => '${_dm(d, v)} ${v.year}';

/// The report document laid out for the screen: key numbers, labs by date,
/// sections by episode, medicines, calculations, timeline and the doctor's
/// note. Plain cards on the new look; high values red, low blue, and a word
/// beside the colour.
class ReportDocumentView extends StatelessWidget {
  const ReportDocumentView({super.key, required this.document, this.note});

  final ReportDocument document;

  /// The note as the doctor has it now (the document's copy can be older).
  final String? note;

  @override
  Widget build(BuildContext context) {
    final d = document;
    final c = context.nl;
    final type = context.nlType;
    final noteText = note ?? d.note;
    return Directionality(
      textDirection: d.lang == ReportLang.ar
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: Column(
        key: const ValueKey('report-document'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(d),
          if (d.glance.isNotEmpty) ...[const SizedBox(height: 12), _Glance(d)],
          if (d.keyNumbers.isNotEmpty) ...[
            _Heading(_w(d, 'keynumbers')),
            _KeyNumbers(d),
          ],
          for (final (key, vital) in const [('vitals', true), ('labs', false)])
            if (d.labs.any((r) => r.isVital == vital)) ...[
              _Heading(_w(d, key)),
              _Labs(d, vital: vital),
            ],
          if (d.sharedSections.isNotEmpty) ...[
            for (final s in d.sharedSections) _Section(d, s, shared: true),
          ],
          for (final b in d.episodeBlocks) ...[
            _Heading(
              b.episode.name,
              trailing: _EpisodeStatus(d, b.episode),
              key: ValueKey('report-episode-${b.episode.id}'),
            ),
            for (final s in b.sections) _Section(d, s),
          ],
          if (d.medicines.isNotEmpty) ...[
            _Heading(_w(d, 'meds')),
            _Medicines(d),
          ],
          if (d.calculations.isNotEmpty) ...[
            _Heading(_w(d, 'calcs')),
            _Calculations(d),
          ],
          if (d.files.isNotEmpty) ...[_Heading(_w(d, 'files')), _Files(d)],
          if (d.followUpDate != null) ...[
            _Heading(_w(d, 'followup')),
            Text(
              _day(d, d.followUpDate!),
              key: const ValueKey('report-follow-up'),
              style: type.body.copyWith(color: c.text),
            ),
          ],
          if (d.episodes.length > 1) ...[
            _Heading(_w(d, 'episodes')),
            _Timeline(d),
          ],
          if (noteText != null) ...[
            _Heading(_w(d, 'note')),
            _NoteBox(d, noteText),
          ],
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, {this.trailing, super.key});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Row(
        children: [
          Text(
            text.toUpperCase(),
            style: type.small.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
              color: c.accent,
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
          const SizedBox(width: 8),
          Expanded(child: Container(height: 1, color: c.hairline)),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, {required this.fill, required this.color});

  final String text;
  final Color fill;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      text,
      style: context.nlType.small.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    ),
  );
}

/// Colour and word for a high/low flag.
({Color color, Color fill, String word})? _flag(
  BuildContext context,
  ReportDocument d,
  String? flag,
) {
  final c = context.nl;
  return switch (flag) {
    'high' => (color: c.danger, fill: c.dangerFill, word: _w(d, 'high')),
    'low' => (color: c.info, fill: c.infoFill, word: _w(d, 'low')),
    _ => null,
  };
}

class _Header extends StatelessWidget {
  const _Header(this.d);

  final ReportDocument d;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final sex = switch (d.gender?.toLowerCase()) {
      'male' => _w(d, 'male'),
      'female' => _w(d, 'female'),
      final g => g,
    };
    Widget cell(String label, String? value) => value == null
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsetsDirectional.only(end: 20, top: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: type.small.copyWith(fontSize: 11, color: c.muted),
                ),
                Text(
                  value,
                  style: type.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: c.text,
                  ),
                ),
              ],
            ),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _w(d, 'title'),
                style: type.label.copyWith(
                  fontWeight: FontWeight.w700,
                  color: c.text,
                ),
              ),
            ),
            if (d.masked)
              Container(
                key: const ValueKey('report-masked'),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: c.segmentTrack,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  _w(d, 'masked'),
                  style: type.small.copyWith(fontSize: 12, color: c.muted),
                ),
              ),
          ],
        ),
        Wrap(
          children: [
            cell(_w(d, 'patient'), d.patientName),
            cell(
              _w(d, 'agesex'),
              [?d.age?.toString(), ?sex].join(' · ').nullIfEmpty,
            ),
            cell(_w(d, 'hospital'), d.hospital ?? d.center),
            cell(_w(d, 'doctor'), d.doctor),
            cell(_w(d, 'registry'), d.registryNumbers.join(', ').nullIfEmpty),
          ],
        ),
      ],
    );
  }
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}

class _Glance extends StatelessWidget {
  const _Glance(this.d);

  final ReportDocument d;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final a = d.attention;
    return Container(
      key: const ValueKey('report-glance'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.segmentTrack,
        borderRadius: BorderRadius.circular(10),
        border: BorderDirectional(start: BorderSide(color: c.accent, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _w(d, 'glance'),
            style: type.small.copyWith(
              fontWeight: FontWeight.w700,
              color: c.muted,
            ),
          ),
          const SizedBox(height: 4),
          for (final line in d.glance)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text('•  $line', style: type.body.copyWith(color: c.text)),
            ),
          if (a.aiUnreviewed > 0 || a.carriedUnconfirmed > 0)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  if (a.aiUnreviewed > 0)
                    _Pill(
                      '${_w(d, 'ai')}: ${a.aiUnreviewed}',
                      fill: c.warningFill,
                      color: c.warning,
                    ),
                  if (a.carriedUnconfirmed > 0)
                    _Pill(
                      '${_w(d, 'carried')}: ${a.carriedUnconfirmed}',
                      fill: c.warningFill,
                      color: c.warning,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _KeyNumbers extends StatelessWidget {
  const _KeyNumbers(this.d);

  final ReportDocument d;

  @override
  Widget build(BuildContext context) => Wrap(
    key: const ValueKey('report-key-numbers'),
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final k in d.keyNumbers)
        _NumberCard(
          d,
          label: k.label,
          value: k.value,
          unit: k.unit,
          flag: k.flag,
          date: k.date,
        ),
    ],
  );
}

class _NumberCard extends StatelessWidget {
  const _NumberCard(
    this.d, {
    required this.label,
    required this.value,
    this.unit,
    this.flag,
    this.date,
  });

  final ReportDocument d;
  final String label;
  final String value;
  final String? unit;
  final String? flag;
  final String? date;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final f = _flag(context, d, flag);
    return Container(
      constraints: const BoxConstraints(minWidth: 130),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: type.small.copyWith(color: c.muted)),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: type.heading2.copyWith(
                    fontSize: 22,
                    color: f?.color ?? c.text,
                  ),
                ),
                if (unit != null)
                  TextSpan(
                    text: ' $unit',
                    style: type.small.copyWith(color: c.muted),
                  ),
              ],
            ),
          ),
          if (f != null || date != null)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (f != null) ...[
                  _Pill(f.word, fill: f.fill, color: f.color),
                  const SizedBox(width: 6),
                ],
                if (date != null)
                  Text(
                    _short(d, date!),
                    style: type.small.copyWith(fontSize: 11, color: c.muted),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// A card with a title bar, the frame of every table and list.
class _Panel extends StatelessWidget {
  const _Panel({this.title, this.subtitle, required this.child, super.key});

  final String? title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: c.segmentTrack,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title!,
                      style: type.small.copyWith(
                        fontWeight: FontWeight.w700,
                        color: c.text,
                      ),
                    ),
                  ),
                  if (subtitle != null)
                    Flexible(
                      child: Text(
                        subtitle!,
                        textAlign: TextAlign.end,
                        style: type.small.copyWith(
                          fontSize: 11,
                          color: c.muted,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          child,
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.children, this.last = false, this.flex});

  final List<Widget> children;
  final bool last;
  final List<int>? flex;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(
      border: last
          ? null
          : Border(bottom: BorderSide(color: context.nl.hairline)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, w) in children.indexed)
          Expanded(flex: flex?[i] ?? 1, child: w),
      ],
    ),
  );
}

class _Labs extends StatefulWidget {
  const _Labs(this.d, {required this.vital});

  final ReportDocument d;

  /// Vital signs, else the laboratory table.
  final bool vital;

  @override
  State<_Labs> createState() => _LabsState();
}

class _LabsState extends State<_Labs> {
  bool _all = false;
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  List<ReportLabRow> get _rows => [
    for (final r in widget.d.labs)
      if (r.isVital == widget.vital) r,
  ];

  @override
  Widget build(BuildContext context) {
    final d = widget.d;
    final c = context.nl;
    final type = context.nlType;
    // The newest five dates fit a phone. The PDF has them all, so the table
    // says when it leaves some out.
    final rows = _rows;
    // Only the days this table has something on.
    final days = [
      for (final date in d.labDates)
        if (rows.any((r) => r.values[date] != null)) date,
    ];
    final total = days.length;
    final dates = total > 5 && !_all ? days.sublist(total - 5) : days;
    TextStyle head() => type.small.copyWith(fontSize: 11, color: c.muted);
    return _Panel(
      key: ValueKey(widget.vital ? 'report-vitals' : 'report-labs'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (total > 5)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _all
                          ? ''
                          : _w(d, 'lastdates').replaceAll('{n}', '$total'),
                      key: ValueKey(
                        widget.vital
                            ? 'report-vitals-count'
                            : 'report-labs-count',
                      ),
                      style: head(),
                    ),
                  ),
                  TextButton(
                    key: ValueKey(
                      widget.vital ? 'report-vitals-all' : 'report-labs-all',
                    ),
                    onPressed: () => setState(() => _all = !_all),
                    style: TextButton.styleFrom(foregroundColor: c.accent),
                    child: Text(_w(d, _all ? 'fewdates' : 'alldates')),
                  ),
                ],
              ),
            ),
          _table(d, rows, dates, head()),
        ],
      ),
    );
  }

  Widget _table(
    ReportDocument d,
    List<ReportLabRow> rows,
    List<String> dates,
    TextStyle head,
  ) {
    final c = context.nl;
    final type = context.nlType;
    // The columns share the width there is; a table too wide for it shows a
    // scrollbar, so no value is cut without a sign of more.
    return LayoutBuilder(
      builder: (context, box) {
        const first = 140.0, least = 76.0;
        final n = dates.isEmpty ? 1 : dates.length;
        final column = box.maxWidth.isFinite
            ? math.max(least, (box.maxWidth - first) / n)
            : least;
        final table = Table(
          defaultColumnWidth: FixedColumnWidth(column),
          columnWidths: const {0: FixedColumnWidth(first)},
          border: TableBorder(horizontalInside: BorderSide(color: c.hairline)),
          children: [
            TableRow(
              decoration: BoxDecoration(color: c.segmentTrack),
              children: [
                _Cell(_w(d, widget.vital ? 'vital' : 'lab'), style: head),
                for (final dt in dates) _Cell(_short(d, dt), style: head),
              ],
            ),
            for (final r in rows)
              TableRow(
                children: [
                  _Cell(
                    [r.label, if (r.unit != null) ' (${r.unit})'].join(),
                    style: type.small.copyWith(
                      fontWeight: FontWeight.w600,
                      color: c.text,
                    ),
                    sub: _refText(d, r),
                  ),
                  for (final dt in dates)
                    _ValueCell(d, r.values[dt]?.value, r.values[dt]?.flag),
                ],
              ),
          ],
        );
        if (first + column * n <= box.maxWidth + 0.5) return table;
        return Scrollbar(
          controller: _scroll,
          thumbVisibility: true,
          child: SingleChildScrollView(
            controller: _scroll,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(bottom: 10),
            child: table,
          ),
        );
      },
    );
  }

  String? _refText(ReportDocument d, ReportLabRow r) {
    String f(num v) => v == v.truncate() ? '${v.toInt()}' : '$v';
    if (r.refMin != null && r.refMax != null) {
      return '${_w(d, 'range')} ${f(r.refMin!)} – ${f(r.refMax!)}';
    }
    return null;
  }
}

class _Cell extends StatelessWidget {
  const _Cell(this.text, {required this.style, this.sub});

  final String text;
  final TextStyle style;
  final String? sub;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text, style: style),
        if (sub != null)
          Text(
            sub!,
            style: context.nlType.small.copyWith(
              fontSize: 10,
              color: context.nl.muted,
            ),
          ),
      ],
    ),
  );
}

class _ValueCell extends StatelessWidget {
  const _ValueCell(this.d, this.value, this.flag);

  final ReportDocument d;
  final String? value;
  final String? flag;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final f = _flag(context, d, flag);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: value == null
          ? Text('—', style: type.small.copyWith(color: c.muted))
          : Text(
              f == null ? value! : '$value ${f.word}',
              style: type.small.copyWith(
                fontWeight: f == null ? FontWeight.w500 : FontWeight.w700,
                color: f?.color ?? c.text,
              ),
            ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.d, this.section, {this.shared = false});

  final ReportDocument d;
  final ReportSection section;
  final bool shared;

  @override
  Widget build(BuildContext context) {
    final body = <Widget>[];
    // Which of the section's items a block already printed.
    for (final b in section.blocks) {
      switch (b.type) {
        case 'numbers':
          final items = section.itemsOf(b.questionIds);
          if (items.isNotEmpty) {
            body.add(
              Padding(
                padding: const EdgeInsets.all(10),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final i in items)
                      _NumberCard(
                        d,
                        label: i.question,
                        value: i.number ?? i.shown,
                        unit: i.unit,
                        flag: i.flag,
                      ),
                  ],
                ),
              ),
            );
          }
        case 'yes_no':
          body.add(_YesNo(d, section, b));
        case 'pairs' || 'calculations' || 'files':
          final items = section.itemsOf(b.questionIds);
          for (final (i, item) in items.indexed) {
            body.add(_Pair(d, item, last: i == items.length - 1));
          }
        case 'readings':
          body.add(_ReadingsTable(d, section.itemsOf(b.questionIds)));
      }
    }
    if (section.records != null) body.add(_Records(section.records!));
    if (body.isEmpty) return const SizedBox.shrink();
    return _Panel(
      title: section.name,
      subtitle: section.sharedWith.isEmpty
          ? null
          : '${_w(d, 'sharedwith')} ${section.sharedWith.join(', ')}',
      key: ValueKey('report-section-${section.name}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: body,
      ),
    );
  }
}

class _Pair extends StatelessWidget {
  const _Pair(this.d, this.item, {this.last = false});

  final ReportDocument d;
  final ReportItem item;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final f = _flag(context, d, item.flag);
    final missing = item.missing || item.shown.isEmpty;
    return _Row(
      last: last,
      flex: const [5, 6],
      children: [
        Text(item.question, style: type.small.copyWith(color: c.muted)),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              missing ? '—' : item.shown,
              style: type.small.copyWith(
                fontWeight: FontWeight.w600,
                color: missing ? c.muted : (f?.color ?? c.text),
              ),
            ),
            if (item.aiUnreviewed || item.carriedUnconfirmed)
              Text(
                item.aiUnreviewed ? _w(d, 'ai') : _w(d, 'carried'),
                style: type.small.copyWith(fontSize: 10, color: c.warning),
              ),
          ],
        ),
      ],
    );
  }
}

class _YesNo extends StatelessWidget {
  const _YesNo(this.d, this.section, this.block);

  final ReportDocument d;
  final ReportSection section;
  final ReportBlock block;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    Widget line(String label, List<int> ids, Color color) {
      final items = section.itemsOf(ids);
      if (items.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: type.small.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final i in items)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: c.segmentTrack,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      i.question,
                      style: type.small.copyWith(color: c.text),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        key: const ValueKey('report-yes-no'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          line(_w(d, 'present'), block.present, c.danger),
          line(_w(d, 'absent'), block.absent, c.success),
          line(_w(d, 'unanswered'), block.unanswered, c.muted),
        ],
      ),
    );
  }
}

class _ReadingsTable extends StatelessWidget {
  const _ReadingsTable(this.d, this.items);

  final ReportDocument d;
  final List<ReportItem> items;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final dates = <String>{
      for (final i in items)
        for (final r in i.readings) ?r.date,
    }.toList()..sort();
    final shown = dates.length > 5 ? dates.sublist(dates.length - 5) : dates;
    if (items.isEmpty) return const SizedBox.shrink();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Table(
        key: const ValueKey('report-readings'),
        defaultColumnWidth: const FixedColumnWidth(88),
        columnWidths: const {0: FixedColumnWidth(140)},
        border: TableBorder(horizontalInside: BorderSide(color: c.hairline)),
        children: [
          TableRow(
            decoration: BoxDecoration(
              color: c.segmentTrack.withValues(alpha: .5),
            ),
            children: [
              const SizedBox.shrink(),
              for (final dt in shown)
                _Cell(
                  _short(d, dt),
                  style: type.small.copyWith(fontSize: 11, color: c.muted),
                ),
            ],
          ),
          for (final i in items)
            TableRow(
              children: [
                _Cell(
                  i.unit == null ? i.question : '${i.question} (${i.unit})',
                  style: type.small.copyWith(
                    fontWeight: FontWeight.w600,
                    color: c.text,
                  ),
                ),
                for (final dt in shown)
                  () {
                    final r = i.readings.where((r) => r.date == dt);
                    return _ValueCell(
                      d,
                      r.isEmpty ? null : r.last.value,
                      r.isEmpty ? null : r.last.flag,
                    );
                  }(),
              ],
            ),
        ],
      ),
    );
  }
}

class _Records extends StatelessWidget {
  const _Records(this.records);

  final ReportRecords records;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final n = records.columns.length;
    return SingleChildScrollView(
      key: const ValueKey('report-records'),
      scrollDirection: Axis.horizontal,
      child: Table(
        defaultColumnWidth: const FixedColumnWidth(110),
        border: TableBorder(horizontalInside: BorderSide(color: c.hairline)),
        children: [
          TableRow(
            decoration: BoxDecoration(
              color: c.segmentTrack.withValues(alpha: .5),
            ),
            children: [
              const SizedBox.shrink(),
              for (final col in records.columns)
                _Cell(
                  col,
                  style: type.small.copyWith(fontSize: 11, color: c.muted),
                ),
            ],
          ),
          for (final r in records.rows)
            TableRow(
              children: [
                _Cell(
                  r.date ?? '',
                  style: type.small.copyWith(
                    fontWeight: FontWeight.w600,
                    color: c.text,
                  ),
                ),
                for (var i = 0; i < n; i++)
                  _Cell(
                    i < r.cells.length ? r.cells[i] : '—',
                    style: type.small.copyWith(color: c.text),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Medicines extends StatelessWidget {
  const _Medicines(this.d);

  final ReportDocument d;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    String? setting(String? s) => switch (s) {
      'current' => _w(d, 'current'),
      'discharge' => _w(d, 'discharge'),
      'in_hospital' => _w(d, 'in_hospital'),
      'icu' => _w(d, 'icu'),
      final x => x,
    };
    return _Panel(
      key: const ValueKey('report-medicines'),
      child: Column(
        children: [
          for (final (i, m) in d.medicines.indexed)
            _Row(
              last: i == d.medicines.length - 1,
              flex: const [5, 4],
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [m.name, ?m.strength].join(' '),
                      style: type.small.copyWith(
                        fontWeight: FontWeight.w600,
                        color: c.text,
                      ),
                    ),
                    if (m.detail.isNotEmpty)
                      Text(
                        m.detail,
                        style: type.small.copyWith(color: c.muted),
                      ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (setting(m.setting) != null)
                      Text(
                        setting(m.setting)!,
                        style: type.small.copyWith(color: c.muted),
                      ),
                    Text(
                      [
                        if (m.startDate != null) _day(d, m.startDate!),
                        if (m.endDate != null)
                          _day(d, m.endDate!)
                        else if (m.ongoing)
                          _w(d, 'ongoing'),
                      ].join(' → '),
                      style: type.small.copyWith(fontSize: 11, color: c.muted),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Calculations extends StatelessWidget {
  const _Calculations(this.d);

  final ReportDocument d;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return _Panel(
      key: const ValueKey('report-calculations'),
      child: Column(
        children: [
          for (final (i, k) in d.calculations.indexed)
            _Row(
              last: i == d.calculations.length - 1,
              flex: const [5, 4],
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      k.name,
                      style: type.small.copyWith(
                        fontWeight: FontWeight.w600,
                        color: c.text,
                      ),
                    ),
                    if (k.method != null)
                      Text(
                        k.method!,
                        style: type.small.copyWith(
                          fontSize: 11,
                          color: c.muted,
                        ),
                      ),
                  ],
                ),
                Text(
                  k.value == null
                      ? (k.message ?? _w(d, 'cannot'))
                      : [k.value!, ?k.unit].join(' '),
                  textAlign: TextAlign.end,
                  style: type.small.copyWith(
                    fontWeight: FontWeight.w600,
                    color: k.value == null ? c.muted : c.text,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Files extends StatelessWidget {
  const _Files(this.d);

  final ReportDocument d;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return _Panel(
      key: const ValueKey('report-files'),
      child: Column(
        children: [
          for (final (i, f) in d.files.indexed)
            _Row(
              last: i == d.files.length - 1,
              flex: const [5, 3],
              children: [
                Text(f.name, style: type.small.copyWith(color: c.text)),
                Text(
                  [
                    ?f.question,
                    if (f.date != null) _short(d, f.date!),
                  ].join(' · '),
                  textAlign: TextAlign.end,
                  style: type.small.copyWith(fontSize: 11, color: c.muted),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _EpisodeStatus extends StatelessWidget {
  const _EpisodeStatus(this.d, this.episode);

  final ReportDocument d;
  final ReportEpisode episode;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final open = episode.status == 'open';
    return _Pill(
      switch (episode.status) {
        'open' => _w(d, 'open'),
        'submitted' => _w(d, 'submitted'),
        _ => _w(d, 'ended'),
      },
      fill: open ? c.infoFill : c.successFill,
      color: open ? c.info : c.success,
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline(this.d);

  final ReportDocument d;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final eps = [...d.episodes]
      ..sort(
        (a, b) =>
            (a.startedAt ?? DateTime(0)).compareTo(b.startedAt ?? DateTime(0)),
      );
    return Column(
      key: const ValueKey('report-timeline'),
      children: [
        for (final (i, e) in eps.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 20,
                  child: Column(
                    children: [
                      const SizedBox(height: 5),
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: e.focus ? c.accent : c.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: c.accent, width: 2),
                        ),
                      ),
                      if (i < eps.length - 1)
                        Expanded(child: Container(width: 2, color: c.hairline)),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              e.name,
                              style: type.small.copyWith(
                                fontWeight: FontWeight.w700,
                                color: c.text,
                              ),
                            ),
                            const SizedBox(width: 6),
                            _EpisodeStatus(d, e),
                          ],
                        ),
                        Text(
                          [
                            if (e.startedAt != null) _day(d, e.startedAt!),
                            if (e.endedAt != null) _day(d, e.endedAt!),
                          ].join(' → '),
                          style: type.small.copyWith(
                            fontSize: 11,
                            color: c.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _NoteBox extends StatelessWidget {
  const _NoteBox(this.d, this.text);

  final ReportDocument d;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Container(
      key: const ValueKey('report-note-preview'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(text, style: type.body.copyWith(color: c.text)),
          if (d.noteDoctor != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                d.noteDoctor!,
                style: type.small.copyWith(color: c.muted),
              ),
            ),
        ],
      ),
    );
  }
}
