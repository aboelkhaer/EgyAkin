import 'package:egy_akin/app/routes/page_steps.dart';
import 'package:egy_akin/app/shared/functions/chat_text_direction.dart';
import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../../v4_ai_entry/presentation/add_data_sheet.dart'
    show AddDataOption;
import '../../domain/patient_overview.dart';
import '../patient_file_actions.dart';
import '../registry_names.dart';
import 'patient_panel_parts.dart';

/// What the file's header can do; a null callback hides its button.
class PatientHeaderActions {
  const PatientHeaderActions({
    this.file,
    this.reviewLabel,
    this.onReview,
    this.onAddData,
  });

  /// Ask a doctor, Ask AI, case chat, mark and delete.
  final PatientFileActions? file;

  /// "Review AKI", or "Review" when more than one registry is open; null
  /// without one.
  final String? reviewLabel;
  final VoidCallback? onReview;
  final ValueChanged<AddDataOption?>? onAddData;
}

/// The header of the patient file: a dark panel with the name, a short
/// summary (registries, last eGFR, how complete the data is) and what the
/// doctor can do. A rounded card on the desktop, edge to edge on the phone.
class PatientFileHeader extends StatelessWidget {
  const PatientFileHeader({
    super.key,
    required this.overview,
    required this.wide,
    this.actions = const PatientHeaderActions(),
    this.covered = false,
  });

  final PatientOverview overview;
  final bool wide;
  final PatientHeaderActions actions;

  /// [PatientFileBar] took over at the top of the screen: this header's own
  /// buttons are scrolled away, so the keyboard and screen readers skip them.
  final bool covered;

  static String nameOf(BuildContext context, PatientOverview o) =>
      patientNameOf(context, o);

  @override
  Widget build(BuildContext context) {
    return PatientPanel(
      key: const ValueKey('patient-file-header'),
      borderRadius: wide
          ? BorderRadius.circular(22)
          : const BorderRadius.vertical(bottom: Radius.circular(26)),
      child: LayoutBuilder(
        builder: (context, box) {
          final file = actions.file;
          final buttons = file != null && file.hasButtons
              ? PatientFileActionsRow(
                  actions: file,
                  wide: wide,
                  short: box.maxWidth < 960,
                )
              : null;
          return wide ? _wide(context, buttons) : _phone(context, buttons);
        },
      ),
    );
  }

  Widget _topRow(BuildContext context, Widget title) {
    final row = _TopRow(
      wide: wide,
      actions: actions,
      keyed: !covered,
      title: title,
    );
    if (!covered) return row;
    return ExcludeFocus(child: ExcludeSemantics(child: row));
  }

  Widget _wide(BuildContext context, Widget? buttons) {
    final facts = _Facts(overview: overview, wide: true);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 20, 14, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _topRow(
            context,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Name(overview: overview, fontSize: 24),
                _Details(overview: overview, maxLines: 1),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 20, end: 10),
            child: Row(
              children: [
                Expanded(child: facts),
                if (buttons != null) ...[const SizedBox(width: 24), buttons],
              ],
            ),
          ),
          PatientFlags(
            flags: overview.flags,
            padding: const EdgeInsets.only(top: 14),
          ),
        ],
      ),
    );
  }

  Widget _phone(BuildContext context, Widget? buttons) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _topRow(context, _Name(overview: overview, fontSize: 20, maxLines: 2)),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Details(overview: overview),
            const SizedBox(height: 10),
            _Facts(overview: overview, wide: false),
            PatientFlags(
              flags: overview.flags,
              padding: const EdgeInsets.only(top: 10),
            ),
            if (buttons != null) ...[const SizedBox(height: 12), buttons],
          ],
        ),
      ),
    ],
  );
}

/// The slim bar that stays at the top while the file scrolls: the name, the
/// main registry and eGFR (desktop) and the same buttons.
class PatientFileBar extends StatelessWidget {
  const PatientFileBar({
    super.key,
    required this.overview,
    required this.wide,
    this.actions = const PatientHeaderActions(),
  });

  final PatientOverview overview;
  final bool wide;
  final PatientHeaderActions actions;

  static double heightOf({required bool wide}) => wide ? 68 : 56;

  @override
  Widget build(BuildContext context) {
    final main = overview.mainEpisode;
    return SizedBox(
      key: const ValueKey('patient-file-bar'),
      height: heightOf(wide: wide),
      child: PatientPanel(
        flat: true,
        padding: wide
            ? const EdgeInsetsDirectional.only(
                start: NLDesktopPageHeader.gutter,
                end: NLDesktopPageHeader.gutter - 10,
              )
            : EdgeInsets.zero,
        child: Center(
          child: _TopRow(
            wide: wide,
            actions: actions,
            title: LayoutBuilder(
              builder: (context, box) => Row(
                children: [
                  Flexible(
                    child: _Name(overview: overview, fontSize: wide ? 20 : 18),
                  ),
                  // The chips only where the name keeps most of the room.
                  if (wide && box.maxWidth >= 480) ...[
                    if (main != null) ...[
                      const SizedBox(width: 14),
                      // A long registry name leaves room for the patient's.
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: box.maxWidth * 0.45,
                        ),
                        child: PanelChip.episode(
                          context,
                          overview.episodes,
                          main,
                        ),
                      ),
                    ],
                    if (overview.lastEgfr != null) ...[
                      const SizedBox(width: 8),
                      PanelChip(label: _egfrLine(context, overview), ltr: true),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String _egfrLine(BuildContext context, PatientOverview o) => [
    'eGFR ${egfrText(o.lastEgfr)}',
    if (o.lastEgfrDate case final date?) context.nlDates('d MMM').format(date),
  ].join(' · ');
}

/// The header while the file loads or when it could not: the way back and
/// the page's title.
class PatientFilePlainHeader extends StatelessWidget {
  const PatientFilePlainHeader({super.key, required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    final panel = PatientPanel(
      borderRadius: wide
          ? BorderRadius.circular(22)
          : const BorderRadius.vertical(bottom: Radius.circular(22)),
      padding: wide
          ? const EdgeInsetsDirectional.fromSTEB(24, 20, 14, 20)
          : EdgeInsets.zero,
      child: _TopRow(
        wide: wide,
        actions: const PatientHeaderActions(),
        title: Text(
          context.tr('Patient file'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.nlType.heading2.copyWith(
            fontSize: wide ? 24 : 18,
            color: context.nl.panelText,
          ),
        ),
      ),
    );
    if (!wide) return panel;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        NLDesktopPageHeader.gutter,
        16,
        NLDesktopPageHeader.gutter,
        8,
      ),
      child: panel,
    );
  }
}

/// Back, [title], then (desktop) Add data and Review, mark and more.
class _TopRow extends StatelessWidget {
  const _TopRow({
    required this.wide,
    required this.actions,
    required this.title,
    this.keyed = true,
  });

  final bool wide;
  final PatientHeaderActions actions;
  final Widget title;

  /// Off for the copy that is scrolled away, so each key is there once.
  final bool keyed;

  Key? _key(String value) => keyed ? ValueKey(value) : null;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final file = actions.file;
    final reviewLabel = actions.reviewLabel;
    final onAddData = actions.onAddData;
    final onReview = actions.onReview;
    final ownBack = !PageTrail.isShown(context);
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: wide ? 44 : 56),
      child: Padding(
        // An icon button brings its own room; a name first in the row starts
        // where the lines under it do.
        padding: wide
            ? EdgeInsets.zero
            : EdgeInsetsDirectional.only(start: ownBack ? 12 : 16, end: 8),
        child: Row(
          children: [
            if (ownBack) ...[
              PanelIconButton(
                key: _key('patient-file-back'),
                icon: Icons.arrow_back_rounded,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                outlined: wide,
                onPressed: () => Navigator.of(context).maybePop(),
              ),
              SizedBox(width: wide ? 16 : 8),
            ],
            Expanded(
              child: PageFromLine(color: c.panelMuted, child: title),
            ),
            if (wide && onAddData != null) ...[
              const SizedBox(width: 12),
              PanelButton(
                key: _key('patient-file-add-data'),
                icon: Icons.auto_awesome_rounded,
                label: context.tr('Add with AI'),
                onPressed: () => onAddData(null),
              ),
            ],
            if (wide && reviewLabel != null && onReview != null) ...[
              const SizedBox(width: 8),
              PanelButton(
                key: _key('patient-file-review'),
                icon: Icons.fact_check_outlined,
                label: reviewLabel,
                paper: true,
                onPressed: onReview,
              ),
            ],
            SizedBox(width: wide ? 8 : 4),
            if (file?.onToggleMark case final toggle?)
              PanelIconButton(
                key: _key('patient-action-mark'),
                icon: file!.marked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                color: file.marked ? c.panelAccent : null,
                tooltip: context.tr(
                  file.marked
                      ? AppStrings.unmarkPatient
                      : AppStrings.markPatient,
                ),
                onPressed: toggle,
              ),
            if (file?.onDelete case final delete?) _more(context, delete),
          ],
        ),
      ),
    );
  }

  Widget _more(BuildContext context, VoidCallback delete) => NLMenuButton(
    key: _key('patient-action-more'),
    tooltip: context.tr(AppStrings.moreActions),
    color: context.nl.panelText,
    style: IconButton.styleFrom(
      fixedSize: const Size.square(40),
      minimumSize: const Size.square(40),
      padding: EdgeInsets.zero,
      backgroundColor: Colors.white.withValues(alpha: .1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
    ),
    items: [
      NLMenuItem(
        key: const ValueKey('patient-action-delete'),
        icon: Icons.delete_outline_rounded,
        label: context.tr('Delete patient'),
        destructive: true,
        onTap: delete,
      ),
    ],
  );
}

/// The patient's name, with a lock when the file is another doctor's.
class _Name extends StatelessWidget {
  const _Name({
    required this.overview,
    required this.fontSize,
    this.maxLines = 1,
  });

  final PatientOverview overview;
  final double fontSize;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    PageNames.report(context, PatientFileHeader.nameOf(context, overview));
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!overview.isOwner) ...[
          Icon(Icons.lock_outline_rounded, size: 18, color: c.panelMuted),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Semantics(
            header: true,
            child: Text(
              context.nameInLine(PatientFileHeader.nameOf(context, overview)),
              key: const ValueKey('patient-file-name'),
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: context.nlType.heading2.copyWith(
                fontSize: fontSize,
                height: 1.3,
                color: c.panelText,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// "58 y · Male · hospital · Saved 3 days ago", after "View only" when the
/// doctor can not change the file.
class _Details extends StatelessWidget {
  const _Details({required this.overview, this.maxLines});

  final PatientOverview overview;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final o = overview;
    final details = [
      if (o.age != null) context.trCount('{n} y', o.age!),
      if (o.gender != null) context.tr(_cap(o.gender!)),
      if (o.hospital != null) o.hospital!,
      // Moves to the next line as one piece.
      if (o.updatedAt != null)
        savedAgo(context, o.updatedAt!).replaceAll(' ', '\u00A0'),
    ].join(' · ');
    if (details.isEmpty && o.canEdit) return const SizedBox.shrink();
    return Text.rich(
      TextSpan(
        children: [
          if (!o.canEdit)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: PanelChip(
                  key: const ValueKey('patient-view-only'),
                  label: context.tr('View only'),
                  icon: Icons.visibility_outlined,
                  dense: true,
                ),
              ),
            ),
          TextSpan(text: details),
        ],
      ),
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
      style: context.nlType.small.copyWith(
        fontSize: 13,
        color: context.nl.panelMuted,
      ),
    );
  }

  static String _cap(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1).toLowerCase();
}

/// Registries, last eGFR, how complete the data is and, for a file of
/// another doctor on the desktop, whose case it is.
class _Facts extends StatelessWidget {
  const _Facts({required this.overview, required this.wide});

  final PatientOverview overview;
  final bool wide;

  /// More registries than this are one summary on the phone, where each chip
  /// would take a line. How complete each one is, is on its card in the Data
  /// tab.
  static const phoneChips = 2;

  @override
  Widget build(BuildContext context) {
    final o = overview;
    final open = o.openRegistries;
    final only = open.length == 1 ? open.first.completeness : null;
    final summed = !wide && o.episodes.length > phoneChips;
    final percent = summed ? o.averagePercent : only?.percent;
    final missing = only?.missingCount;
    final owner = o.careTeam.where((m) => m.isOwner).firstOrNull;
    final numbers = <Widget>[
      PanelFact(
        key: const ValueKey('summary-egfr'),
        icon: Icons.monitor_heart_outlined,
        label: context.tr('Last eGFR'),
        value: egfrText(o.lastEgfr),
        detail: o.lastEgfr == null
            ? context.tr('No eGFR yet')
            : o.lastEgfrDate == null
            ? null
            : context.nlDates('d MMM').format(o.lastEgfrDate!),
        ltr: true,
      ),
      if (percent != null)
        PanelFact(
          key: const ValueKey('summary-completeness'),
          icon: Icons.donut_large_rounded,
          progress: percent,
          label: context.tr('Data complete'),
          value: '$percent%',
          detail: summed && o.openPercents.length > 1
              ? context.trCount(
                  'Average of {n} registries',
                  o.openPercents.length,
                )
              : missing == null
              ? null
              : missing == 0
              ? context.tr('Nothing missing')
              : context.tr('{n} missing').replaceAll('{n}', '$missing'),
          ltr: true,
        ),
      if (wide && !o.isOwner && owner != null)
        PanelFact(
          key: const ValueKey('summary-owner'),
          label: context.tr('Case owner'),
          value: owner.name,
          detail: '${context.tr('Care team')} · ${o.careTeam.length}',
          maxWidth: 220,
        ),
    ];
    final registry = switch (o.episodes) {
      [] => null,
      [final only] => PanelFact(
        key: const ValueKey('summary-registry'),
        icon: Icons.folder_outlined,
        label: context.tr('Registry'),
        value: episodeLabel(only),
        detail: _episodeSince(context, only),
        maxLines: 2,
      ),
      final many when summed => _names(context, many),
      final many => _registries(context, many),
    };

    if (wide) {
      // What the facts need beside the registries, with an owner's long name.
      final room =
          (o.episodes.length > 1 ? 180 : 120) +
          130 * numbers.length +
          (!o.isOwner && owner != null ? 110 : 0);
      return LayoutBuilder(
        builder: (context, box) {
          // Little room or big text: the registries get their own line.
          if (registry != null &&
              box.maxWidth <
                  MediaQuery.textScalerOf(context).scale(room.toDouble())) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                registry,
                const SizedBox(height: 12),
                Wrap(spacing: 24, runSpacing: 12, children: numbers),
              ],
            );
          }
          // A small window keeps more room for the registries.
          final gap = box.maxWidth < 560 ? 14.0 : 24.0;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (registry != null) Flexible(child: registry),
              for (final (i, fact) in numbers.indexed)
                if (i == 0 && registry == null)
                  fact
                else
                  PanelDivided(gap: gap, child: fact),
            ],
          );
        },
      );
    }
    final columns = [if (o.episodes.length == 1) registry!, ...numbers];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (o.episodes.length > 1) ...[registry!, const SizedBox(height: 10)],
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: panelGlass(),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, fact) in columns.indexed)
                Expanded(
                  child: i == 0 ? fact : PanelDivided(gap: 10, child: fact),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// "4 registries" and their names, in two lines at most.
  Widget _names(BuildContext context, List<PatientEpisode> episodes) {
    final c = context.nl;
    final small = context.nlType.small;
    final open = episodes.where((e) => e.isOpen).length;
    final names = {for (final e in episodes) e.name};
    return MergeSemantics(
      key: const ValueKey('summary-registry-names'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              context.trCount('{n} registries', episodes.length),
              if (open < episodes.length)
                context.tr('{n} open').replaceAll('{n}', '$open'),
            ].join(' · '),
            style: small.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: c.panelMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            // Each name keeps its own direction in an Arabic line.
            names
                .map(ChatTextDirection.isolate)
                .join(context.isRTL ? '، ' : ', '),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: small.copyWith(
              fontSize: 13.5,
              height: 1.4,
              fontWeight: FontWeight.w600,
              color: c.panelText,
            ),
          ),
        ],
      ),
    );
  }

  /// A chip for each registry. With several open, each says how complete its
  /// own data is; one number would hide the others.
  Widget _registries(BuildContext context, List<PatientEpisode> episodes) {
    final open = overview.openRegistries;
    final percents = {
      if (open.length > 1)
        for (final e in open) e.id: ?e.completeness?.percent,
    };
    final chips = Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final e in episodes)
          PanelChip.episode(
            context,
            episodes,
            e,
            trailing: switch (percents[e.id]) {
              final percent? => '$percent%',
              null => null,
            },
            percent: percents[e.id],
          ),
      ],
    );
    final label = [
      context.tr('Registries'),
      if (percents.isNotEmpty) context.tr('Data complete'),
    ].join(' · ');
    // The phone leaves out the word "Registries" alone, not what a "9%" is.
    if (!wide && percents.isEmpty) {
      return Semantics(container: true, label: label, child: chips);
    }
    return Column(
      key: const ValueKey('summary-registries'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: context.nlType.small.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: context.nl.panelMuted,
          ),
        ),
        const SizedBox(height: 8),
        chips,
      ],
    );
  }

  static String? _episodeSince(BuildContext context, PatientEpisode e) {
    String day(DateTime d) => context.nlDates('d MMM').format(d);
    return switch (e.status) {
      EpisodeStatus.open =>
        e.startedAt == null
            ? null
            : context
                  .tr('Since {date}')
                  .replaceAll('{date}', day(e.startedAt!)),
      EpisodeStatus.submitted => [
        context.tr('Submitted'),
        if (e.submittedAt != null) day(e.submittedAt!),
      ].join(' · '),
      EpisodeStatus.ended => [
        context.tr('Ended'),
        if (e.endedAt != null) day(e.endedAt!),
      ].join(' · '),
    };
  }
}

/// "38.2", "40" or "—" when there is none.
String egfrText(num? value) => switch (value) {
  null => '—',
  final v when v % 1 == 0 => '${v.toInt()}',
  final v => v.toStringAsFixed(1),
};

/// "Saved yesterday", "Saved 3 days ago" from the last change.
String savedAgo(BuildContext context, DateTime at, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final local = at.toLocal();
  final days = DateTime.utc(
    today.year,
    today.month,
    today.day,
  ).difference(DateTime.utc(local.year, local.month, local.day)).inDays;
  final ago = days == 1 && today.difference(local).inHours >= 24
      ? context.tr('yesterday')
      : TimeAgoService.instance.formatTimeAgo(local, context);
  return '${context.tr('Saved')} $ago';
}
