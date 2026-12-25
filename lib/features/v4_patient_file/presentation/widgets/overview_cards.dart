import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../../v4_ai_entry/presentation/add_data_sheet.dart'
    show AddDataOption;
import '../../domain/patient_overview.dart';
import '../registry_names.dart';
import '../reopen_request.dart';
import 'journey_timeline.dart';
import '../../../v4_registries/presentation/registry_badge.dart';

/// Card frame for the overview: title, optional action, body.
class OverviewCard extends StatelessWidget {
  const OverviewCard({
    super.key,
    required this.title,
    required this.child,
    this.icon,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
  });

  final String title;

  /// Before the title.
  final IconData? icon;
  final Widget child;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final hasAction = actionLabel != null && onAction != null;
    return NLCard(
      // The link is taller than the title: titles of cards beside each other
      // stay on one line with and without it.
      padding: EdgeInsets.fromLTRB(16, hasAction ? 6 : 16, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: NLCardTitle(title, icon: icon)),
              if (hasAction)
                TextButton.icon(
                  onPressed: onAction,
                  style: TextButton.styleFrom(
                    foregroundColor: c.accent,
                    minimumSize: const Size(44, 44),
                    padding: const EdgeInsetsDirectional.only(start: 12),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: actionIcon == null ? null : Icon(actionIcon, size: 18),
                  label: Text(actionLabel!),
                ),
            ],
          ),
          SizedBox(height: hasAction ? 0 : 10),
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
                      NLOwnText(
                        label,
                        style: type.small.copyWith(color: c.text),
                      )
                    else
                      Wrap(
                        spacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          NLOwnText(
                            label,
                            style: type.small.copyWith(color: c.text),
                          ),
                          RegistryBadge(label: badge!),
                        ],
                      ),
                    if (detail != null)
                      NLOwnText(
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
                  Icons.chevron_right_rounded,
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

/// Record / Photo / Paste / Files: open Add data on that option (4.1). On a
/// phone the icon sits over the label, so all four share one row.
class QuickAddButtons extends StatelessWidget {
  const QuickAddButtons({super.key, required this.onAdd});

  final ValueChanged<AddDataOption?> onAdd;

  static const _options = [
    (AddDataOption.record, Icons.mic_none_rounded, 'Record'),
    (AddDataOption.photos, Icons.photo_camera_outlined, 'Photo'),
    (AddDataOption.paste, Icons.content_paste_rounded, 'Paste'),
    (AddDataOption.files, Icons.attach_file_rounded, 'Files'),
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Icon(Icons.auto_awesome_rounded, size: 18, color: context.nl.accent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.tr('Let AI fill it for you'),
              style: context.nlType.small.copyWith(
                fontWeight: FontWeight.w700,
                color: context.nl.text,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      LayoutBuilder(builder: _row),
    ],
  );

  Widget _row(BuildContext context, BoxConstraints box) {
    if (box.maxWidth >= 460) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [for (final o in _options) _button(context, o)],
      );
    }
    return Row(
      children: [
        for (final (i, o) in _options.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: _button(context, o, stacked: true)),
        ],
      ],
    );
  }

  Widget _button(
    BuildContext context,
    (AddDataOption, IconData, String) option, {
    bool stacked = false,
  }) {
    final c = context.nl;
    final (o, icon, name) = option;
    final glyph = Icon(icon, size: stacked ? 18 : 16, color: c.accent);
    final label = Text(
      context.tr(name),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.nlType.small.copyWith(
        fontSize: stacked ? 13 : null,
        color: c.text,
      ),
    );
    return OutlinedButton(
      key: ValueKey('overview-quick-${o.name}'),
      onPressed: () => onAdd(o),
      style: OutlinedButton.styleFrom(
        padding: stacked
            ? const EdgeInsets.symmetric(horizontal: 4, vertical: 6)
            : null,
        side: BorderSide(color: c.hairline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(NewLookMetrics.radius),
        ),
      ),
      child: stacked
          ? Column(children: [glyph, const SizedBox(height: 2), label])
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [glyph, const SizedBox(width: 8), label],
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
    this.onReview,
    this.onAskReopen,
  });

  /// Reviews one open registry; null hides the button (view only).
  final ValueChanged<PatientEpisode>? onReview;

  /// Asks the administrator to open a submitted registry again.
  final ValueChanged<PatientEpisode>? onAskReopen;

  final List<PatientEpisode> episodes;
  final ValueChanged<PatientEpisode> onOpenEpisode;
  final VoidCallback? onManage;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return OverviewCard(
      key: const ValueKey('overview-registries'),
      icon: Icons.folder_copy_outlined,
      title: context.tr('Registries'),
      actionLabel: context.tr('Manage'),
      actionIcon: Icons.tune_rounded,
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
                    child: _withActions(
                      context,
                      e,
                      _Row(
                        key: ValueKey('registry-${e.id}'),
                        leading: Icon(
                          e.status == EpisodeStatus.open
                              ? Icons.folder_open_rounded
                              : Icons.lock_outline_rounded,
                          color: e.isPopulation ? c.muted : c.accent,
                        ),
                        label: registryName(context, episodes, e),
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
                  ),
              ],
            ),
    );
  }

  Widget _withActions(BuildContext context, PatientEpisode e, Widget row) {
    final review = onReview;
    final ask = onAskReopen;
    final reviews =
        review != null &&
        e.isOpen &&
        !e.isPopulation &&
        e.parentEpisodeId == null;
    final asks = ReopenRequestLine.hasContent(
      canRequest: e.canRequestReopen,
      requestedAt: e.reopenRequestedAt,
      onAsk: ask == null ? null : () => ask(e),
    );
    if (!reviews && !asks) return row;
    if (reviews) {
      return Row(
        children: [
          Expanded(child: row),
          const SizedBox(width: 8),
          NLLink(
            key: ValueKey('registry-review-${e.id}'),
            icon: Icons.fact_check_outlined,
            label: context.tr('Review'),
            onTap: () => review(e),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row,
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 34),
          child: ReopenRequestLine(
            episodeId: e.id,
            canRequest: e.canRequestReopen,
            requestedAt: e.reopenRequestedAt,
            onAsk: ask == null ? null : () => ask(e),
          ),
        ),
      ],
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
    this.onFollowUp,
  });

  final List<JourneyItem> items;
  final ValueChanged<String> onOpenEpisode;

  /// The follow-up that is still to do opens its own section.
  final VoidCallback? onFollowUp;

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
      icon: Icons.timeline_rounded,
      title: context.tr('Journey'),
      actionLabel: more
          ? (_all ? context.tr('Show less') : context.tr('Show all'))
          : null,
      actionIcon: _all ? Icons.unfold_less_rounded : Icons.unfold_more_rounded,
      onAction: more ? () => setState(() => _all = !_all) : null,
      child: JourneyTimeline(
        items: _all || !more ? items : items.take(JourneyCard.shown).toList(),
        onOpenEpisode: widget.onOpenEpisode,
        onFollowUp: widget.onFollowUp,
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
    this.onOpenConsentPhoto,
    this.team,
    this.showStudies = true,
  });

  /// False when the Studies tile next to it names them.
  final bool showStudies;

  /// The doctors with what may be done about them; the plain list without it.
  final Widget? team;

  final PatientOverview overview;

  /// Opens the study / thesis tag sheet; null hides "Add to study".
  final VoidCallback? onAddStudy;

  /// Uploads the signed consent photo; null hides it.
  final VoidCallback? onAddConsentPhoto;

  /// Opens the signed form that is saved.
  final ValueChanged<String>? onOpenConsentPhoto;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final o = overview;
    final consentFile = o.consentFileUrl;
    final consentDate = o.consentFileDate;
    return OverviewCard(
      key: const ValueKey('overview-care-team'),
      icon: Icons.groups_outlined,
      title: context.tr('Care team'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (team case final team?)
            team
          else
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
              detail: context.tr(
                m.isOwner
                    ? 'Owner'
                    : m.isAssistant
                    ? 'Data assistant'
                    : 'Contributor',
              ),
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
          if (consentFile != null && onOpenConsentPhoto != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: NLLink(
                key: const ValueKey('overview-open-consent'),
                icon: Icons.description_outlined,
                label: [
                  context.tr('Consent photo'),
                  if (consentDate != null)
                    context.nlDates().format(consentDate),
                ].join(' · '),
                onTap: () => onOpenConsentPhoto!(consentFile),
              ),
            ),
          if (onAddConsentPhoto != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: NLLink(
                key: const ValueKey('overview-add-consent'),
                icon: Icons.add_a_photo_outlined,
                label: context.tr(
                  consentFile == null
                      ? 'Add signed consent photo'
                      : 'Change the consent photo',
                ),
                onTap: onAddConsentPhoto!,
              ),
            ),
          if (showStudies)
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
                icon: Icons.add_rounded,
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
