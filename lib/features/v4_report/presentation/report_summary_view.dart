import 'package:egy_akin/app/shared/functions/is_arabic.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/material.dart';

import '../domain/report_document.dart';

/// Words of the report itself. They follow the report's language (the one
/// chosen for the PDF), not the app's, so the preview matches the PDF.
const _words = <String, (String, String)>{
  'title': ('Patient medical report', 'التقرير الطبي للمريض'),
  'patient': ('Patient', 'المريض'),
  'agesex': ('Age / sex', 'العمر / الجنس'),
  'hospital': ('Hospital', 'المستشفى'),
  'doctor': ('Doctor', 'الطبيب'),
  'registry': ('Registry no.', 'رقم السجل'),
  'male': ('Male', 'ذكر'),
  'female': ('Female', 'أنثى'),
  'glance': ('At a glance', 'ملخص سريع'),
  'ai': ('AI answer, not reviewed', 'إجابة ذكاء اصطناعي لم تُراجع'),
  'carried': ('Carried over, not confirmed', 'منقولة وغير مؤكدة'),
  'note': ("Doctor's note", 'ملاحظة الطبيب'),
  'masked': ('Identity hidden', 'الاسم مخفي'),
};

String _w(ReportDocument d, String key) => _word(d.lang, key);

String _word(ReportLang lang, String key) {
  final w = _words[key];
  if (w == null) return key;
  return lang == ReportLang.ar ? w.$2 : w.$1;
}

/// The doctor's note as the report prints it; nothing while it is empty.
class ReportNoteView extends StatelessWidget {
  const ReportNoteView({super.key, required this.text, this.lang});

  final String text;

  /// The language of the report, when it is known.
  final ReportLang? lang;

  @override
  Widget build(BuildContext context) {
    final note = text.trim();
    if (note.isEmpty) return const SizedBox.shrink();
    final c = context.nl;
    final type = context.nlType;
    final language = lang ?? ReportLang.en;
    return Directionality(
      textDirection: language == ReportLang.ar
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: Padding(
        key: const ValueKey('report-note-preview'),
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _word(language, 'note'),
              style: type.small.copyWith(
                fontWeight: FontWeight.w700,
                color: c.muted,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              note,
              maxLines: 6,
              overflow: TextOverflow.ellipsis,
              // The note may be written in either language.
              textDirection: isArabic(note)
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              style: type.body.copyWith(color: c.text),
            ),
          ],
        ),
      ),
    );
  }
}

/// The top of the report as the PDF starts: whose it is, and the summary.
/// The rest of the report is in the PDF only.
class ReportSummaryView extends StatelessWidget {
  const ReportSummaryView({super.key, required this.document});

  final ReportDocument document;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: document.lang == ReportLang.ar
        ? TextDirection.rtl
        : TextDirection.ltr,
    child: Column(
      key: const ValueKey('report-summary'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(document),
        if (document.glance.isNotEmpty) ...[
          const SizedBox(height: 12),
          _Glance(document),
        ],
      ],
    ),
  );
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
              // A long line wraps under its own words, not under the bullet.
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('•', style: type.body.copyWith(color: c.muted)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(line, style: type.body.copyWith(color: c.text)),
                  ),
                ],
              ),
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
