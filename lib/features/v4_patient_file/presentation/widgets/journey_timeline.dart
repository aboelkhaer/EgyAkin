import 'package:egy_akin/app/utilities/counted_text.dart';
import 'dart:math' as math;

import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../domain/patient_overview.dart';

/// The patient's journey as a vertical timeline (spec 2.11): solid dots
/// done, dashed suggested, open circle due. A row with an episode opens
/// it in Data.
class JourneyTimeline extends StatelessWidget {
  const JourneyTimeline({
    super.key,
    required this.items,
    required this.onOpenEpisode,
    this.onFollowUp,
    this.now,
  });

  /// The follow-up that is still to do opens its own section; null opens
  /// its episode.
  final VoidCallback? onFollowUp;
  final DateTime? now;

  final List<JourneyItem> items;
  final ValueChanged<String> onOpenEpisode;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < items.length; i++)
          _Step(
            key: ValueKey('journey-$i'),
            item: items[i],
            first: i == 0,
            last: i == items.length - 1,
            now: now ?? DateTime.now(),
            onTap: _tapOf(items[i]),
          ),
      ],
    );
  }

  VoidCallback? _tapOf(JourneyItem j) {
    final followUp = onFollowUp;
    if (j.state == JourneyState.due && followUp != null) return followUp;
    final id = j.episodeId;
    return id == null ? null : () => onOpenEpisode(id);
  }
}

class _Step extends StatelessWidget {
  const _Step({
    super.key,
    required this.item,
    required this.first,
    required this.last,
    required this.now,
    this.onTap,
  });

  final JourneyItem item;
  final bool first;
  final bool last;
  final DateTime now;
  final VoidCallback? onTap;

  /// "In 3 months"; near dates are said in days.
  static String _ahead(BuildContext context, int days) {
    if (days < 60) {
      return context.trCount('In {n} days', days);
    }
    return context.trCount('In {n} months', (days / 30.4).round());
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final j = item;
    // A follow-up months away is a plan, not something to do now.
    final ahead = j.daysAhead(now);
    final due = j.state == JourneyState.due && ahead == null;
    final color = due
        ? c.warning
        : ahead != null
        ? c.muted
        : c.accent;
    final status = switch (j.state) {
      JourneyState.done => null,
      JourneyState.suggested => context.tr('Suggested'),
      JourneyState.due =>
        ahead == null ? context.tr('Due') : _ahead(context, ahead),
    };
    final detail = [
      if (j.date != null) context.nlDates().format(j.date!),
      ?status,
    ].join(' · ');
    final row = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 24,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                if (!(first && last))
                  Positioned(
                    top: first ? 25 : 0,
                    bottom: last ? null : 0,
                    height: last ? 25 : null,
                    child: Container(
                      width: 2,
                      color: c.accent.withValues(alpha: .18),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: 18),
                  child: _Dot(state: j.state, color: color),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 3),
              padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 6, 8),
              decoration: BoxDecoration(
                color: due
                    ? c.warningFill
                    : c.isDark
                    ? c.text.withValues(alpha: .06)
                    : c.background,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          NLOwnText(
                            j.label,
                            style: type.small.copyWith(
                              color: j.state == JourneyState.suggested
                                  ? c.muted
                                  : c.text,
                              fontWeight: due ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  if (detail.isNotEmpty)
                    NLOwnText(
                      detail,
                      style: type.small.copyWith(
                        fontSize: 12,
                        color: due ? c.warning : c.muted,
                      ),
                    ),
                ],
                    ),
                  ),
                  if (onTap != null)
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: c.muted.withValues(alpha: .8),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: onTap == null
          ? row
          : InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(NewLookMetrics.radius),
              child: row,
            ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.state, required this.color});

  final JourneyState state;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final bg = context.nl.surface;
    return SizedBox(
      width: 14,
      height: 14,
      child: CustomPaint(
        painter: _DotPainter(state: state, color: color, background: bg),
      ),
    );
  }
}

class _DotPainter extends CustomPainter {
  _DotPainter({
    required this.state,
    required this.color,
    required this.background,
  });

  final JourneyState state;
  final Color color;
  final Color background;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final r = size.width / 2 - 1;
    canvas.drawCircle(center, r + 1, Paint()..color = background);
    switch (state) {
      case JourneyState.done:
        canvas.drawCircle(center, r, Paint()..color = color);
      case JourneyState.due:
        canvas.drawCircle(
          center,
          r,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      case JourneyState.suggested:
        final paint = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
        const dashes = 8;
        const sweep = math.pi / dashes;
        for (var i = 0; i < dashes; i++) {
          canvas.drawArc(
            Rect.fromCircle(center: center, radius: r),
            i * 2 * sweep,
            sweep,
            false,
            paint,
          );
        }
    }
  }

  @override
  bool shouldRepaint(_DotPainter old) =>
      old.state != state || old.color != color || old.background != background;
}
