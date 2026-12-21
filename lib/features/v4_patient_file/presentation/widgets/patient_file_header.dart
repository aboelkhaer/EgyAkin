import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:intl/intl.dart' as intl;

import '../../../../exports.dart';
import '../../domain/patient_overview.dart';

/// Header: name, details line ending with "Saved … ago", summary-bar chips
/// (spec 2.4).
class PatientFileHeader extends StatelessWidget {
  const PatientFileHeader({super.key, required this.overview});

  final PatientOverview overview;

  static String nameOf(BuildContext context, PatientOverview o) =>
      o.name ?? context.tr('Patient #{id}').replaceAll('{id}', o.id);

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final o = overview;
    final details = [
      if (o.age != null) context.tr('{n} y').replaceAll('{n}', '${o.age}'),
      if (o.gender != null) context.tr(_cap(o.gender!)),
      if (o.hospital != null) o.hospital!,
      if (o.updatedAt != null) savedAgo(context, o.updatedAt!),
    ].join(' · ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (!o.isOwner) ...[
              Icon(Icons.lock_outline_rounded, size: 18, color: c.muted),
              const SizedBox(width: 6),
            ],
            Expanded(
              child: Text(
                nameOf(context, o),
                key: const ValueKey('patient-file-name'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: type.heading2.copyWith(color: c.text),
              ),
            ),
          ],
        ),
        if (details.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(details, style: type.small.copyWith(color: c.muted)),
        ],
        const SizedBox(height: 12),
        PatientSummaryBar(overview: o),
      ],
    );
  }

  static String _cap(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1).toLowerCase();
}

/// "Saved 2 days ago" from the last change.
String savedAgo(BuildContext context, DateTime at, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(at.toLocal());
  final String ago;
  if (diff.inMinutes < 1) {
    ago = context.tr('just now');
  } else if (diff.inHours < 1) {
    ago = context.tr('{n} min ago').replaceAll('{n}', '${diff.inMinutes}');
  } else if (diff.inDays < 1) {
    ago = context.tr('{n} h ago').replaceAll('{n}', '${diff.inHours}');
  } else {
    ago = context.tr('{n} days ago').replaceAll('{n}', '${diff.inDays}');
  }
  return '${context.tr('Saved')} $ago';
}

/// Chips: episode + stage, last eGFR + date ("—" when null), flags
/// (allergy in warning colors), populations dashed.
class PatientSummaryBar extends StatelessWidget {
  const PatientSummaryBar({super.key, required this.overview});

  final PatientOverview overview;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final o = overview;
    final egfr = o.lastEgfr == null
        ? '—'
        : (o.lastEgfr! % 1 == 0
              ? o.lastEgfr!.toInt().toString()
              : o.lastEgfr!.toStringAsFixed(1));
    final egfrDate = o.lastEgfrDate == null
        ? ''
        : ' · ${context.nlDates('d MMM').format(o.lastEgfrDate!)}';
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final e in o.episodes)
          _Chip(
            label: [e.name, ?e.stageLabel, ?e.badge].join(' · '),
            dashed: e.isPopulation,
            fg: c.text,
            bg: c.surface,
            border: c.border,
          ),
        _Chip(
          key: const ValueKey('summary-egfr'),
          label: 'eGFR $egfr$egfrDate',
          ltr: true,
          fg: c.text,
          bg: c.surface,
          border: c.border,
        ),
        for (final f in o.flags)
          _Chip(
            label: f.label,
            icon: f.kind == FlagKind.allergy
                ? Icons.warning_amber_rounded
                : Icons.flag_outlined,
            fg: f.kind == FlagKind.allergy ? c.warning : c.danger,
            bg: f.kind == FlagKind.allergy ? c.warningFill : c.dangerFill,
            border: Colors.transparent,
          ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.label,
    required this.fg,
    required this.bg,
    required this.border,
    this.icon,
    this.dashed = false,
    this.ltr = false,
  });

  final String label;
  final Color fg;
  final Color bg;
  final Color border;
  final IconData? icon;
  final bool dashed;
  final bool ltr;

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
        ],
        Text(
          label,
          textDirection: ltr ? TextDirection.ltr : null,
          style: context.nlType.small.copyWith(
            fontWeight: FontWeight.w600,
            color: fg,
          ),
        ),
      ],
    );
    return CustomPaint(
      painter: dashed ? _DashedBorder(color: context.nl.muted) : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: dashed ? null : Border.all(color: border),
        ),
        child: content,
      ),
    );
  }
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.height / 2),
    );
    final path = Path()..addRRect(rrect.deflate(0.5));
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 4), paint);
        d += 7;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}
