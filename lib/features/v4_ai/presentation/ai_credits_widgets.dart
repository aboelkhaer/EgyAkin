import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../data/ai_api.dart';

typedef AiTrack = void Function(String event, Map<String, Object> props);

void _defaultTrack(String e, Map<String, Object> p) =>
    unawaited(AppAnalytics.track(e, p));

/// Spec AI.1 messages: warning or info, never danger. Manual entry is
/// never blocked, so the line says so when the server's message does not.
class AiRefusalNotice extends StatelessWidget {
  const AiRefusalNotice({super.key, required this.refusal});

  final AiRefusal refusal;

  @override
  Widget build(BuildContext context) {
    final fallback = switch (refusal.code) {
      AiRefusal.dailyCap => context.tr(
        "You have used today's AI requests for this. They start again tomorrow; you can still enter the data by hand.",
      ),
      AiRefusal.paused => context.tr(
        'AI help is paused for the rest of the month. Your credits are kept. You can still enter the data by hand.',
      ),
      _ => context.tr(
        'You have no AI credits left. Free credits renew at the start of next month, and each complete case earns more.',
      ),
    };
    return NLNotice(
      key: ValueKey('ai-refusal-${refusal.code}'),
      text: refusal.message.trim().isEmpty ? fallback : refusal.message,
      kind: refusal.code == AiRefusal.noCredits
          ? NLNoticeKind.info
          : NLNoticeKind.warning,
      icon: switch (refusal.code) {
        AiRefusal.dailyCap => Icons.schedule_rounded,
        AiRefusal.paused => Icons.pause_circle_outline_rounded,
        _ => Icons.info_outline_rounded,
      },
    );
  }
}

/// The one card for a refused AI request, wherever it was asked: why, how
/// many credits are left, when the free ones come back, how to earn more,
/// and the way to the credits window. Reads the credits itself when the page
/// has not.
class AiRefusalCard extends StatefulWidget {
  const AiRefusalCard({
    super.key,
    required this.refusal,
    this.credits,
    this.api,
  });

  final AiRefusal refusal;
  final AiCredits? credits;
  final AiApi? api;

  @override
  State<AiRefusalCard> createState() => _AiRefusalCardState();
}

class _AiRefusalCardState extends State<AiRefusalCard> {
  AiCredits? _loaded;

  AiCredits? get _credits => widget.credits ?? _loaded;

  @override
  void initState() {
    super.initState();
    if (widget.credits == null) unawaited(_load());
  }

  Future<void> _load() async {
    final api = widget.api ?? (sl.isRegistered<AiApi>() ? sl<AiApi>() : null);
    if (api == null) return;
    try {
      final credits = await api.credits();
      if (mounted) setState(() => _loaded = credits);
    } catch (_) {
      // The reason still shows without the numbers.
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final credits = _credits;
    final renews = credits?.renewsAt?.toLocal();
    final lines = credits == null
        ? const <String>[]
        : [
            context
                .tr('AI credits: {n}')
                .replaceAll('{n}', '${credits.balance}'),
            if (renews != null)
              context
                  .tr('Your {n} free credits come back on {date}.')
                  .replaceAll('{n}', '${credits.allowance}')
                  .replaceAll('{date}', context.nlDates().format(renews)),
            if (credits.perCompleteCase > 0)
              context
                  .tr('Each complete case earns {n}.')
                  .replaceAll('{n}', '${credits.perCompleteCase}'),
          ];
    return Column(
      key: const ValueKey('ai-refusal-card'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AiRefusalNotice(refusal: widget.refusal),
        if (credits != null) ...[
          const SizedBox(height: 10),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                line,
                style: context.nlType.small.copyWith(color: c.text),
              ),
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const ValueKey('ai-refusal-credits'),
              onPressed: () => unawaited(showAiCreditsSheet(context, credits)),
              icon: Icon(
                Icons.receipt_long_outlined,
                size: 18,
                color: c.accent,
              ),
              label: Text(
                context.tr('My AI credits'),
                style: context.nlType.small.copyWith(color: c.accent),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Before a consultation: the balance and what one request costs.
class AiBalanceCard extends StatelessWidget {
  const AiBalanceCard({
    super.key,
    required this.credits,
    this.feature = 'case_consultation',
    this.onDetails,
  });

  final AiCredits credits;
  final String feature;
  final VoidCallback? onDetails;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final cost = credits.feature(feature)?.costNow ?? 1;
    return Container(
      key: const ValueKey('ai-balance-card'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.border),
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      ),
      child: Row(
        children: [
          Icon(Icons.auto_awesome_rounded, size: 18, color: c.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              context
                  .tr('AI credits: {n}')
                  .replaceAll('{n}', '${credits.balance}'),
              style: type.label.copyWith(color: c.text),
            ),
          ),
          Text(
            aiCostLabel(context, cost),
            key: const ValueKey('ai-cost'),
            style: type.small.copyWith(color: c.muted),
          ),
          if (onDetails != null)
            IconButton(
              key: const ValueKey('ai-balance-details'),
              tooltip: context.tr('AI credits'),
              onPressed: onDetails,
              icon: Icon(Icons.info_outline_rounded, size: 18, color: c.muted),
            ),
        ],
      ),
    );
  }
}

/// "1 credit" / "{n} credits" / "Free".
String aiCostLabel(BuildContext context, int cost) => cost == 0
    ? context.tr('Free')
    : cost == 1
    ? context.tr('1 credit')
    : context.trCount('{n} credits', cost);

/// Profile row "AI credits: 7"; opens the explanation sheet.
class AiCreditsRow extends StatefulWidget {
  const AiCreditsRow({super.key, required this.api, this.track});

  final AiApi api;
  final AiTrack? track;

  @override
  State<AiCreditsRow> createState() => _AiCreditsRowState();
}

class _AiCreditsRowState extends State<AiCreditsRow> {
  AiCredits? _credits;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final credits = await widget.api.credits();
      if (mounted) setState(() => _credits = credits);
    } catch (_) {
      // The row stays hidden when the balance cannot be read.
    }
  }

  @override
  Widget build(BuildContext context) {
    final credits = _credits;
    if (credits == null) return const SizedBox.shrink();
    final c = context.nl;
    final type = context.nlType;
    return InkWell(
      key: const ValueKey('ai-credits-row'),
      borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      onTap: () => showAiCreditsSheet(
        context,
        credits,
        track: widget.track ?? _defaultTrack,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            Icon(Icons.auto_awesome_rounded, size: 20, color: c.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                context
                    .tr('AI credits: {n}')
                    .replaceAll('{n}', '${credits.balance}'),
                style: type.label.copyWith(color: c.text),
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: c.muted),
          ],
        ),
      ),
    );
  }
}

Future<void> showAiCreditsSheet(
  BuildContext context,
  AiCredits credits, {
  AiTrack track = _defaultTrack,
}) {
  track('ai_credits_viewed', {'balance': credits.balance});
  return showNLSheet<void>(
    context,
    builder: (_) => NewLookTheme(child: AiCreditsSheet(credits: credits)),
  );
}

/// Spec AI.1: the monthly allowance, earned credits and the last 20
/// movements. No price, buy button or payment link (Apple 3.1.1).
class AiCreditsSheet extends StatelessWidget {
  const AiCreditsSheet({super.key, required this.credits});

  final AiCredits credits;

  /// What was used and for whom: "Ask AI · Mahmoud Ali Hassan".
  String _title(BuildContext context, AiLedgerRow r) {
    final feature = switch (r.feature) {
      null => null,
      'case_consultation' => context.tr(AppStrings.askAi),
      'case_entry' => context.tr('Add with AI'),
      final key => credits.feature(key)?.name,
    };
    final what = r.reason == 'spend' && feature != null
        ? feature
        : [_reason(context, r), if (r.reason == 'refund') ?feature].join(' · ');
    return [
      what,
      // A name in the other language must not turn the line around.
      if (r.patientName case final name?) '\u2068$name\u2069',
    ].join(' · ');
  }

  String _reason(BuildContext context, AiLedgerRow r) => switch (r.reason) {
    'monthly_allowance' => context.tr('Monthly free credits'),
    'spend' => context.tr('Used'),
    'refund' => context.tr('Returned'),
    'admin_grant' => context.tr('Added by EGYAKIN'),
    'complete_case' => context.tr('Earned: complete case'),
    _ => switch (r.kind) {
      'earned' => context.tr('Earned'),
      'granted' => context.tr('Added by EGYAKIN'),
      _ => r.reason,
    },
  };

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final renews = credits.renewsAt;
    final rows = credits.ledger.take(20).toList();
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: ListView(
          key: const ValueKey('ai-credits-sheet'),
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Text(
              context
                  .tr('AI credits: {n}')
                  .replaceAll('{n}', '${credits.balance}'),
              style: type.heading2.copyWith(fontSize: 20, color: c.text),
            ),
            const SizedBox(height: 12),
            if (credits.paused) ...[
              NLNotice(
                text: context.tr(
                  'AI help is paused for the rest of the month. Your credits are kept. You can still enter the data by hand.',
                ),
                icon: Icons.pause_circle_outline_rounded,
              ),
              const SizedBox(height: 12),
            ],
            _Line(
              key: const ValueKey('ai-credits-monthly'),
              title: context.tr('Monthly free credits'),
              value: '${credits.monthlyCredits} / ${credits.allowance}',
              note: renews == null
                  ? null
                  : context
                        .tr('Renew on {date}')
                        .replaceAll(
                          '{date}',
                          context.nlDates().format(renews.toLocal()),
                        ),
            ),
            _Line(
              key: const ValueKey('ai-credits-earned'),
              title: context.tr('Earned credits'),
              value: '${credits.earned}',
              note: credits.perCompleteCase > 0
                  ? context
                        .tr('Each complete case earns {n}.')
                        .replaceAll('{n}', '${credits.perCompleteCase}')
                  : null,
            ),
            if (credits.granted > 0)
              _Line(
                title: context.tr('Added by EGYAKIN'),
                value: '${credits.granted}',
              ),
            const SizedBox(height: 16),
            Text(
              context.tr('History'),
              style: type.label.copyWith(color: c.text),
            ),
            const SizedBox(height: 4),
            if (rows.isEmpty)
              Text(
                context.tr('Nothing yet.'),
                style: type.small.copyWith(color: c.muted),
              )
            else
              for (final r in rows)
                _Line(
                  key: ValueKey('ai-ledger-${r.id}'),
                  title: _title(context, r),
                  value: r.delta > 0 ? '+${r.delta}' : '${r.delta}',
                  note: r.createdAt == null
                      ? null
                      : context.nlDates().format(r.createdAt!.toLocal()),
                ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({super.key, required this.title, required this.value, this.note});

  final String title;
  final String value;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: type.small.copyWith(color: c.text)),
                if (note != null)
                  Text(
                    note!,
                    style: type.small.copyWith(fontSize: 12, color: c.muted),
                  ),
              ],
            ),
          ),
          Text(
            value,
            textDirection: TextDirection.ltr,
            style: type.label.copyWith(color: c.text),
          ),
        ],
      ),
    );
  }
}

/// Spec AI.2: the four fixed sections, a "From saved answer · 0 credits"
/// pill when cached and the "AI can be wrong" footer.
class AiConsultationSections extends StatefulWidget {
  const AiConsultationSections({
    super.key,
    required this.sections,
    this.cached = false,
    this.track,
    this.textColor,
    this.mutedColor,
  });

  final List<AiSection> sections;
  final bool cached;
  final AiTrack? track;

  /// For hosts outside the new look (the old consultation card).
  final Color? textColor;
  final Color? mutedColor;

  @override
  State<AiConsultationSections> createState() => _AiConsultationSectionsState();
}

class _AiConsultationSectionsState extends State<AiConsultationSections> {
  @override
  void initState() {
    super.initState();
    (widget.track ?? _defaultTrack)('ai_consultation_viewed', {
      'cached': widget.cached,
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final text = widget.textColor ?? c.text;
    final muted = widget.mutedColor ?? c.muted;
    return Column(
      key: const ValueKey('ai-sections'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.cached) ...[
          Container(
            key: const ValueKey('ai-cached-pill'),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: c.infoFill,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              context.tr('From saved answer · 0 credits'),
              style: type.small.copyWith(fontSize: 12, color: c.info),
            ),
          ),
          const SizedBox(height: 10),
        ],
        for (final s in widget.sections)
          if (s.body.trim().isNotEmpty) ...[
            Text(
              context.tr(AiSection.titles[s.key] ?? s.title),
              key: ValueKey('ai-section-${s.key}'),
              style: type.label.copyWith(color: text),
            ),
            const SizedBox(height: 4),
            Text(s.body.trim(), style: type.small.copyWith(color: text)),
            const SizedBox(height: 12),
          ],
        Text(
          context.tr(
            'AI can be wrong. The treating doctor decides; check before you act.',
          ),
          key: const ValueKey('ai-footer'),
          style: type.small.copyWith(fontSize: 12, color: muted),
        ),
      ],
    );
  }
}
