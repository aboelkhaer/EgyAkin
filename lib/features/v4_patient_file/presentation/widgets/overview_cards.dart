import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/v4_completeness/presentation/widgets/completeness_ring.dart';
import 'package:intl/intl.dart' as intl;

import '../../../../exports.dart';
import '../../../v4_ai_entry/presentation/add_data_sheet.dart' show AddDataOption;
import '../../domain/patient_overview.dart';
import '../../domain/patient_summary.dart';
import 'journey_timeline.dart';
import '../../../v4_registries/presentation/registry_badge.dart';

/// Card frame for the overview: title, optional action, body.
class OverviewCard extends StatelessWidget {
  const OverviewCard({
    super.key,
    required this.title,
    required this.child,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final Widget child;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return NLCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: context.nlType.label.copyWith(
                    fontWeight: FontWeight.w700,
                    color: c.text,
                  ),
                ),
              ),
              if (actionLabel != null && onAction != null)
                TextButton(
                  onPressed: onAction,
                  style: TextButton.styleFrom(
                    foregroundColor: c.accent,
                    minimumSize: const Size(44, 36),
                  ),
                  child: Text(actionLabel!),
                ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    super.key,
    required this.label,
    this.detail,
    this.leading,
    this.onTap,
    this.badge,
  });

  final String label;
  final String? badge;
  final String? detail;
  final Widget? leading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 10)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (badge == null)
                      Text(label, style: type.small.copyWith(color: c.text))
                    else
                      Wrap(
                        spacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(label, style: type.small.copyWith(color: c.text)),
                          RegistryBadge(label: badge!),
                        ],
                      ),
                    if (detail != null)
                      Text(
                        detail!,
                        style: type.small.copyWith(
                          fontSize: 12,
                          color: c.muted,
                        ),
                      ),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.chevron_left_rounded
                      : Icons.chevron_right_rounded,
                  color: c.muted,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Stage and other suggestions (spec 2.5, first card).
class SuggestionsCard extends StatelessWidget {
  const SuggestionsCard({super.key, required this.suggestions});

  final List<PatientSuggestion> suggestions;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final s in suggestions)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: NLNotice(
              text: s.message,
              kind: NLNoticeKind.info,
              icon: Icons.lightbulb_outline_rounded,
            ),
          ),
      ],
    );
  }
}

/// Completeness of the main episode: ring, missing count, "Fill missing".
class CompletenessCard extends StatelessWidget {
  const CompletenessCard({
    super.key,
    required this.episode,
    required this.onFillMissing,
    this.onQuickAdd,
  });

  final PatientEpisode episode;
  final VoidCallback onFillMissing;

  /// Record / Photo / Paste / Files: open Add data on that option (4.1).
  final ValueChanged<AddDataOption?>? onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final comp = episode.completeness;
    final missing = comp?.missingCount ?? 0;
    final quick = onQuickAdd;
    final ring = Row(
        children: [
          CompletenessRing(percent: comp?.percent ?? 0),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  missing == 0
                      ? context.tr('Everything is filled in.')
                      : context.tr('{n} missing').replaceAll('{n}', '$missing'),
                  style: type.label.copyWith(color: c.text),
                ),
                if (comp?.minimumComplete != null) ...[
                  const SizedBox(height: 6),
                  StatusPill(
                    label: comp!.minimumComplete!
                        ? context.tr('Minimum reached')
                        : context.tr('Below minimum case'),
                    success: comp.minimumComplete!,
                  ),
                ],
              ],
            ),
          ),
          if (missing > 0)
            IntrinsicWidth(
              child: NLSecondaryButton(
                key: const ValueKey('overview-fill-missing'),
                label: context.tr('Fill missing'),
                height: NewLookMetrics.denseButtonHeight,
                fontSize: 14,
                onPressed: onFillMissing,
              ),
            ),
        ],
      );
    return OverviewCard(
      key: const ValueKey('overview-completeness'),
      title: context.tr('Completeness'),
      child: quick == null
          ? ring
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ring,
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (o, icon, label) in [
                      (AddDataOption.record, Icons.mic_none_rounded, 'Record'),
                      (AddDataOption.photos, Icons.photo_camera_outlined, 'Photo'),
                      (AddDataOption.paste, Icons.content_paste_rounded, 'Paste'),
                      (AddDataOption.files, Icons.attach_file_rounded, 'Files'),
                    ])
                      OutlinedButton.icon(
                        key: ValueKey('overview-quick-${o.name}'),
                        onPressed: () => quick(o),
                        icon: Icon(icon, size: 16, color: c.accent),
                        label: Text(
                          context.tr(label),
                          style: type.small.copyWith(color: c.text),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: c.hairline),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              NewLookMetrics.radius,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
    );
  }
}

/// "To do on this file": follow-up due and missing (spec 2.5).
class ToDoCard extends StatelessWidget {
  const ToDoCard({
    super.key,
    required this.overview,
    required this.onFollowUp,
    required this.onFillMissing,
    this.items = const [],
    this.onOpenItem,
  });

  final PatientOverview overview;
  final VoidCallback onFollowUp;
  final VoidCallback onFillMissing;

  /// The server's list (`/summary` todo). When set it replaces the rows
  /// worked out from the overview, so nothing shows twice.
  final List<SummaryToDo> items;
  final ValueChanged<SummaryToDo>? onOpenItem;

  static bool hasItems(PatientOverview o, [List<SummaryToDo> items = const []]) =>
      items.isNotEmpty || o.followUpDue || o.missingCount > 0;

  IconData _icon(SummaryToDo t) => switch (t.key) {
    'follow_up' => Icons.event_repeat_rounded,
    'contradiction' => Icons.rule_rounded,
    'insight' => Icons.lightbulb_outline_rounded,
    _ => Icons.checklist_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final o = overview;
    return OverviewCard(
      key: const ValueKey('overview-todo'),
      title: context.tr('To do on this file'),
      child: Column(
        children: [
          for (final (i, t) in items.indexed)
            _Row(
              key: ValueKey('todo-item-$i'),
              leading: Icon(_icon(t), color: c.warning),
              label: t.label,
              onTap: onOpenItem == null ? null : () => onOpenItem!(t),
            ),
          if (items.isEmpty && o.followUpDue)
            _Row(
              key: const ValueKey('todo-follow-up'),
              leading: Icon(Icons.event_repeat_rounded, color: c.warning),
              label: context.tr('3-month follow-up due'),
              detail: o.followUpDate == null
                  ? null
                  : intl.DateFormat('d MMM yyyy').format(o.followUpDate!),
              onTap: onFollowUp,
            ),
          if (items.isEmpty && o.missingCount > 0)
            _Row(
              key: const ValueKey('todo-missing'),
              leading: Icon(Icons.checklist_rounded, color: c.warning),
              label: context
                  .tr('{n} missing')
                  .replaceAll('{n}', '${o.missingCount}'),
              onTap: onFillMissing,
            ),
        ],
      ),
    );
  }
}

/// Registry tiles, one per episode; populations dashed (spec 2.5, 2.10).
class RegistriesCard extends StatelessWidget {
  const RegistriesCard({
    super.key,
    required this.episodes,
    required this.onOpenEpisode,
    this.onManage,
  });

  final List<PatientEpisode> episodes;
  final ValueChanged<PatientEpisode> onOpenEpisode;
  final VoidCallback? onManage;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return OverviewCard(
      key: const ValueKey('overview-registries'),
      title: context.tr('Registries'),
      actionLabel: context.tr('Manage'),
      onAction: onManage,
      child: episodes.isEmpty
          ? Text(
              context.tr('No registry yet.'),
              style: context.nlType.small.copyWith(color: c.muted),
            )
          : Column(
              children: [
                for (final e in _ordered(episodes))
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start:
                          e.parentEpisodeId != null &&
                              episodes.any((p) => p.id == e.parentEpisodeId)
                          ? 24
                          : 0,
                    ),
                    child: _Row(
                      key: ValueKey('registry-${e.id}'),
                      leading: Icon(
                        e.status == EpisodeStatus.open
                            ? Icons.folder_open_rounded
                            : Icons.lock_outline_rounded,
                        color: e.isPopulation ? c.muted : c.accent,
                      ),
                      label: e.stageLabel == null
                          ? e.name
                          : '${e.name} · ${e.stageLabel}',
                      badge: e.badge,
                      detail: [
                        switch (e.status) {
                          EpisodeStatus.open => context.tr('Open'),
                          EpisodeStatus.submitted => context.tr('Submitted'),
                          EpisodeStatus.ended => context.tr('Ended'),
                        },
                        if (e.registryNo != null) e.registryNo!,
                        if (e.completeness?.percent != null)
                          '${e.completeness!.percent}%',
                      ].join(' · '),
                      onTap: () => onOpenEpisode(e),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// Each population episode right after the episode it sits in.
List<PatientEpisode> _ordered(List<PatientEpisode> episodes) {
  final ids = episodes.map((e) => e.id).toSet();
  final roots = episodes
      .where(
        (e) => e.parentEpisodeId == null || !ids.contains(e.parentEpisodeId),
      )
      .toList();
  return [
    for (final r in roots) ...[
      r,
      ...episodes.where((e) => e.parentEpisodeId == r.id),
    ],
  ];
}

/// Journey timeline (spec 2.11): the first five steps, then "Show all".
class JourneyCard extends StatefulWidget {
  const JourneyCard({
    super.key,
    required this.items,
    required this.onOpenEpisode,
  });

  final List<JourneyItem> items;
  final ValueChanged<String> onOpenEpisode;

  static const shown = 5;

  @override
  State<JourneyCard> createState() => _JourneyCardState();
}

class _JourneyCardState extends State<JourneyCard> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final more = items.length > JourneyCard.shown;
    return OverviewCard(
      key: const ValueKey('overview-journey'),
      title: context.tr('Journey'),
      actionLabel: more
          ? (_all ? context.tr('Show less') : context.tr('Show all'))
          : null,
      onAction: more ? () => setState(() => _all = !_all) : null,
      child: JourneyTimeline(
        items: _all || !more ? items : items.take(JourneyCard.shown).toList(),
        onOpenEpisode: widget.onOpenEpisode,
      ),
    );
  }
}

/// Care team, consent and studies.
class CareTeamCard extends StatelessWidget {
  const CareTeamCard({
    super.key,
    required this.overview,
    this.onAddStudy,
    this.onAddConsentPhoto,
  });

  final PatientOverview overview;

  /// Opens the study / thesis tag sheet; null hides "Add to study".
  final VoidCallback? onAddStudy;

  /// Uploads the signed consent photo; null hides it.
  final VoidCallback? onAddConsentPhoto;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final o = overview;
    return OverviewCard(
      key: const ValueKey('overview-care-team'),
      title: context.tr('Care team'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final m in o.careTeam)
            _Row(
              leading: CircleAvatar(
                radius: 14,
                backgroundColor: c.segmentTrack,
                child: Text(
                  m.name.isEmpty ? '?' : m.name.characters.first.toUpperCase(),
                  style: type.small.copyWith(color: c.text),
                ),
              ),
              label: m.name,
              detail: m.isOwner
                  ? context.tr('Owner')
                  : context.tr('Contributor'),
            ),
          if (o.consentGiven != null)
            _Row(
              leading: Icon(
                o.consentGiven!
                    ? Icons.verified_outlined
                    : Icons.do_not_disturb_alt_rounded,
                color: o.consentGiven! ? c.success : c.warning,
              ),
              label: o.consentGiven!
                  ? context.tr('Consent given')
                  : context.tr('Consent refused'),
            ),
          if (onAddConsentPhoto != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: NLLink(
                key: const ValueKey('overview-add-consent'),
                label: context.tr('Add signed consent photo'),
                onTap: onAddConsentPhoto!,
              ),
            ),
          for (final s in o.studies)
            _Row(
              leading: Icon(Icons.school_outlined, color: c.muted),
              label: s,
            ),
          if (onAddStudy != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: NLLink(
                key: const ValueKey('overview-add-study'),
                label: context.tr('Add to a study'),
                onTap: onAddStudy!,
              ),
            ),
        ],
      ),
    );
  }

  static bool hasItems(PatientOverview o) =>
      o.careTeam.isNotEmpty || o.consentGiven != null || o.studies.isNotEmpty;
}
