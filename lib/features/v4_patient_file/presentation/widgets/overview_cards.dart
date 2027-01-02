import 'package:egy_akin/app/shared/widgets/photo_or_letters.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

import '../../../../exports.dart';
import '../../domain/patient_overview.dart';
import '../registry_names.dart';
import '../reopen_request.dart';
import 'journey_timeline.dart';

/// Marks the file's Overview, whose cards are drawn richer than the same
/// cards elsewhere.
class OverviewLook extends InheritedWidget {
  const OverviewLook({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<OverviewLook>() != null;

  /// The soft fill of a row inside a card.
  static Color inset(NewLookColors c) =>
      c.isDark ? c.text.withValues(alpha: .06) : c.background;

  @override
  bool updateShouldNotify(OverviewLook oldWidget) => false;
}

/// The title of a card on the Overview.
class OverviewTitle extends StatelessWidget {
  const OverviewTitle(this.title, {super.key, this.icon});

  final String title;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (icon != null) ...[
        NLIconTile(icon!, size: 34),
        const SizedBox(width: 10),
      ],
      Expanded(
        child: NLOwnText(
          title,
          style: context.nlType.label.copyWith(
            fontSize: 15.5,
            height: 1.3,
            fontWeight: FontWeight.w700,
            color: context.nl.text,
          ),
        ),
      ),
    ],
  );
}

/// A row on a soft strip, on the Overview only.
class OverviewInset extends StatelessWidget {
  const OverviewInset({super.key, required this.child, this.padding});

  final Widget child;

  /// Around [child] everywhere; on the Overview the strip adds its own.
  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final padding = this.padding;
    if (!OverviewLook.of(context)) {
      return padding == null
          ? child
          : Padding(padding: padding, child: child);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: OverviewLook.inset(context.nl),
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 2 + (padding?.top ?? 0),
          ),
          child: child,
        ),
      ),
    );
  }
}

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
    if (OverviewLook.of(context)) {
      return HomeSurface(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: OverviewTitle(title, icon: icon)),
                if (hasAction) ...[
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: onAction,
                    style: TextButton.styleFrom(
                      foregroundColor: c.accent,
                      backgroundColor: c.accent.withValues(
                        alpha: c.isDark ? .14 : .07,
                      ),
                      minimumSize: const Size(44, 34),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: const StadiumBorder(),
                      textStyle: context.nlType.label.copyWith(fontSize: 12.5),
                    ),
                    icon: Icon(
                      actionIcon ?? Icons.arrow_forward_rounded,
                      size: 15,
                    ),
                    label: Text(actionLabel!),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      );
    }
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
                  icon: Icon(actionIcon ?? Icons.arrow_forward_rounded, size: 18),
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
    this.percent,
  });

  final int? percent;
  final String label;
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
              if (leading case final leading?) ...[
                if (leading is Icon)
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: (leading.color ?? c.accent).withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(leading.icon, size: 18, color: leading.color),
                  )
                else
                  leading,
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NLOwnText(
                      label,
                      style: type.small.copyWith(
                        color: c.text,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (detail != null)
                      NLOwnText(
                        detail!,
                        style: type.small.copyWith(
                          fontSize: 12,
                          color: c.muted,
                        ),
                      ),
                    if (percent case final percent?)
                      Padding(
                        padding: const EdgeInsets.only(top: 6, bottom: 2),
                        child: ExcludeSemantics(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: (percent / 100).clamp(0, 1).toDouble(),
                              minHeight: 4,
                              color: c.accent,
                              backgroundColor: c.accent.withValues(alpha: .12),
                            ),
                          ),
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
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final s in suggestions)
          Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: context.nl.infoFill,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: context.nl.info.withValues(alpha: .18),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: context.nl.info.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 19,
                    color: context.nl.info,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: NLOwnText(
                    s.message,
                    style: context.nlType.small.copyWith(
                      fontSize: 13.5,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                      color: context.nl.text,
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
                    child: OverviewInset(
                      child: _withActions(
                        context,
                        e,
                        _Row(
                          key: ValueKey('registry-${e.id}'),
                          percent: e.isOpen ? e.completeness?.percent : null,
                          leading: Icon(
                            e.status == EpisodeStatus.open
                                ? Icons.folder_open_rounded
                                : Icons.lock_outline_rounded,
                            size: 21,
                            color: e.isPopulation ? c.muted : c.accent,
                          ),
                          label: registryName(context, episodes, e),
                          detail: [
                            switch (e.status) {
                              EpisodeStatus.open => context.tr('registry_open'),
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
            fontSize: 13,
            weight: FontWeight.w600,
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
          padding: const EdgeInsetsDirectional.only(start: 42),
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
                leading: PhotoOrLetters(
                  image: m.image,
                  size: 32,
                  letters: CircleAvatar(
                    radius: 16,
                    backgroundColor: c.primary,
                    child: Text(
                      m.name.isEmpty
                          ? '?'
                          : m.name.characters.first.toUpperCase(),
                      style: type.label.copyWith(
                        fontSize: 13,
                        color: c.onPrimary,
                      ),
                    ),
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
            Divider(height: 14, color: c.hairline),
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
                fontSize: 13.5,
                weight: FontWeight.w600,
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
                fontSize: 13.5,
                weight: FontWeight.w600,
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
                fontSize: 13.5,
                weight: FontWeight.w600,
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
