import 'dart:math' as math;

import 'package:egy_akin/app/shared/functions/chat_text_direction.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

import '../../../../exports.dart';
import '../../../v4_centers/presentation/widgets/choice_row.dart'
    show showCentersSheet;
import '../../../v4_completeness/domain/completeness.dart';
import '../../../v4_completeness/presentation/widgets/completeness_ring.dart'
    show StatusPill;
import '../../../v4_insights/data/insights_api.dart';
import '../../../v4_insights/presentation/insights_widgets.dart';
import '../../domain/patient_attention.dart';
import '../../domain/patient_overview.dart';
import '../../domain/patient_summary.dart';
import '../attention_cubit.dart';
import '../registry_names.dart';
import 'overview_cards.dart' show OverviewLook, OverviewTitle;

/// What the card's rows do. A null callback leaves its row without a tap.
class AttentionActions {
  const AttentionActions({
    this.openQuestion,
    this.dismiss,
    this.restore,
    this.onShown,
    this.onRetry,
  });

  final void Function(String? episodeId, String? sectionId, String questionId)?
  openQuestion;

  /// Null for a viewer who may not edit.
  final Future<bool> Function(
    AttentionFinding finding,
    InsightDismissReason reason,
    String? note,
  )?
  dismiss;

  /// Brings a dismissed alert back; null for a viewer who may not edit.
  final Future<bool> Function(AttentionFinding finding)? restore;

  /// A rule's text is on screen (analytics).
  final ValueChanged<AttentionFinding>? onShown;
  final VoidCallback? onRetry;
}

/// The one place for what needs the doctor on this file: rule alerts, values
/// to check, missing answers (with whether the minimum is reached) and a
/// due follow-up. Critical alerts come first
/// and a long list stays behind "Show all".
class AttentionCard extends StatefulWidget {
  const AttentionCard({
    super.key,
    required this.overview,
    required this.state,
    required this.onFillMissing,
    required this.onFollowUp,
    this.actions = const AttentionActions(),
    this.wide = false,
    this.toDo = const [],
    this.onOpenToDo,
  });

  final PatientOverview overview;
  final AttentionState state;

  /// Shows what the registry misses; null is the main one.
  final ValueChanged<String?> onFillMissing;
  final VoidCallback onFollowUp;
  final AttentionActions actions;
  final bool wide;

  /// `/summary` to-do rows: shown only while the review cannot be read.
  final List<SummaryToDo> toDo;
  final ValueChanged<SummaryToDo>? onOpenToDo;

  static const shownAlerts = 3;

  /// Critical alerts are not cut at [shownAlerts].
  static const shownCritical = 6;
  static const shownChecks = 2;
  static const shownMissing = 3;
  static const shownShared = 6;

  /// The open registries whose completeness is known: none once the case is
  /// closed.
  static List<PatientEpisode> _known(PatientOverview o) => [
    for (final e in o.openRegistries)
      if (e.completeness != null) e,
  ];

  /// False only without a review to read and with nothing known to do.
  static bool hasItems(
    PatientOverview o,
    AttentionState s,
    List<SummaryToDo> toDo,
  ) =>
      s.loading ||
      s.failed ||
      s.data != null ||
      o.followUpDue ||
      o.missingCount > 0 ||
      _known(o).isNotEmpty ||
      toDo.isNotEmpty;

  @override
  State<AttentionCard> createState() => _AttentionCardState();
}

bool _isFollowUp(SummaryToDo t) => t.key == 'follow_up';

class _AttentionCardState extends State<AttentionCard> {
  bool _allAlerts = false;
  bool _allChecks = false;

  void _reportShown(Iterable<AttentionFinding> shown) {
    final onShown = widget.actions.onShown;
    if (onShown == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final f in shown) {
        if (f.isInsight) onShown(f);
      }
    });
  }

  VoidCallback? _open(AttentionFinding f) {
    final question = f.questionId;
    final open = widget.actions.openQuestion;
    if (f.isInsight) return () => _details(f);
    if (question == null || open == null) return null;
    return () => open(f.episodeIds.first, f.finding.sectionId, question);
  }

  Future<void> _details(AttentionFinding f) => showCentersSheet<void>(
    context,
    builder: (sheet) {
      final question = f.questionId;
      final open = widget.actions.openQuestion;
      final dismiss = widget.actions.dismiss;
      return _AlertDetails(
        finding: f,
        onGoToField: question == null || open == null
            ? null
            : () {
                Navigator.of(sheet).pop();
                open(f.episodeIds.first, f.finding.sectionId, question);
              },
        onDismiss: dismiss == null
            ? null
            : (reason, note) async {
                final ok = await dismiss(f, reason, note);
                if (ok && sheet.mounted) Navigator.of(sheet).pop();
                return ok;
              },
      );
    },
  );

  /// How many alerts show before "Show all", at most [limit].
  static int _alertsCut(PatientAttention data, [int? limit]) {
    final cut = math.max(
      AttentionCard.shownAlerts,
      math.min(data.criticalCount, AttentionCard.shownCritical),
    );
    return limit == null ? cut : math.min(cut, limit);
  }

  Widget _alerts(PatientAttention data) {
    final all = data.alerts;
    final critical = data.criticalCount;
    final cut = _alertsCut(data);
    final shown = _allAlerts ? all : all.take(cut).toList();
    _reportShown(shown);
    return _Group(
      key: const ValueKey('attention-alerts'),
      icon: Icons.notifications_active_outlined,
      title: context.tr('Alerts'),
      count: all.length,
      critical: critical,
      moreLabel: all.length <= cut
          ? null
          : _allAlerts
          ? context.tr('Show less')
          : context.tr('Show all ({n})').replaceAll('{n}', '${all.length}'),
      onMore: () => setState(() => _allAlerts = !_allAlerts),
      children: [
        for (final f in shown)
          _AlertRow(
            key: ValueKey('attention-alert-${f.rule ?? f.finding.message}'),
            finding: f,
            sharesTitle:
                all
                    .where((a) => a.finding.headline == f.finding.headline)
                    .length >
                1,
            onTap: _open(f),
          ),
      ],
    );
  }

  Widget? _dismissed(PatientAttention data) {
    if (data.dismissed.isEmpty) return null;
    final restore = widget.actions.restore;
    return DismissedAlertsList(
      alerts: [for (final d in data.dismissed) d.finding],
      onRestore: restore == null
          ? null
          : (alert) => restore(
              data.dismissed.firstWhere((d) => identical(d.finding, alert)),
            ),
    );
  }

  Widget _checks(PatientAttention data) {
    final all = data.checks;
    final shown = _allChecks
        ? all
        : all.take(AttentionCard.shownChecks).toList();
    _reportShown(shown);
    return _Group(
      key: const ValueKey('attention-checks'),
      icon: Icons.fact_check_outlined,
      title: context.tr('Readings to check'),
      count: all.length,
      moreLabel: all.length <= AttentionCard.shownChecks
          ? null
          : _allChecks
          ? context.tr('Show less')
          : context.tr('Show all ({n})').replaceAll('{n}', '${all.length}'),
      onMore: () => setState(() => _allChecks = !_allChecks),
      children: [
        for (final (i, f) in shown.indexed)
          _FindingRow(
            key: ValueKey('attention-check-$i'),
            finding: f,
            onTap: _open(f),
          ),
      ],
    );
  }

  /// "Minimum reached" or "Below minimum case" of one open registry, with its
  /// name when the patient has more than one.
  Widget? _minimum(PatientEpisode? e, {bool named = true}) {
    final o = widget.overview;
    final reached = e != null && e.isOpen
        ? e.completeness?.minimumComplete
        : null;
    if (reached == null) return null;
    final label = context.tr(
      reached ? 'Minimum reached' : 'Below minimum case',
    );
    final main = e!.id == o.mainEpisode?.id;
    return StatusPill(
      key: ValueKey(main ? 'attention-minimum' : 'attention-minimum-${e.id}'),
      label: named && o.episodes.length > 1
          ? '${registryName(context, o.episodes, e, stage: false)} · $label'
          : label,
      success: reached,
    );
  }

  PatientEpisode? _episode(String? id) =>
      widget.overview.episodes.where((e) => e.id == id).firstOrNull;

  List<Widget> _minimums() => [
    for (final e in AttentionCard._known(widget.overview)) ?_minimum(e),
  ];

  /// The state of the data when no answer is listed as missing.
  Widget? _complete() {
    final c = context.nl;
    final known = AttentionCard._known(widget.overview);
    if (known.isEmpty) return null;
    final minimums = _minimums();
    final full = known.every((e) => e.completeness!.missingCount == 0);
    if (!full && minimums.isEmpty) return null;
    return Wrap(
      key: const ValueKey('attention-complete'),
      spacing: 10,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (full) ...[
          Icon(Icons.check_circle_outline_rounded, size: 18, color: c.success),
          Text(
            context.tr('All required answers are filled in.'),
            style: context.nlType.small.copyWith(color: c.text),
          ),
        ],
        ...minimums,
      ],
    );
  }

  VoidCallback? _openOf(AttentionMissing m) {
    final open = widget.actions.openQuestion;
    return open == null
        ? null
        : () => open(m.episodeId, m.sectionId, m.questionId);
  }

  Widget _chips(Iterable<AttentionMissing> missing) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [
      for (final m in missing)
        _MissingChip(
          key: ValueKey('attention-missing-${m.questionId}'),
          text: m.question,
          onTap: _openOf(m),
        ),
    ],
  );

  /// What several registries miss, said once instead of under each.
  Widget _shared(List<AttentionMissing> shared) => _Group(
    key: const ValueKey('attention-missing-shared'),
    icon: Icons.checklist_rounded,
    title: context.tr('Missing in more than one registry'),
    count: shared.length,
    children: [_chips(shared.take(AttentionCard.shownShared))],
  );

  /// What only [r] misses, with any rule about it first.
  static List<AttentionMissing> _ownMissing(
    RegistryMissing r,
    List<AttentionMissing> shared,
  ) {
    final ids = {for (final m in shared) m.questionId};
    return r.missing
        .where((m) => !ids.contains(m.questionId))
        .take(AttentionCard.shownMissing)
        .toList();
  }

  /// One group per registry, so nothing of the second one stays unsaid.
  /// [shown] are its own missing answers.
  Widget _missing(
    RegistryMissing r,
    List<AttentionMissing> shown, {
    required bool first,
  }) {
    final o = widget.overview;
    final e = _episode(r.episodeId);
    final several = o.openRegistries.length > 1 && e != null;
    final chips = _asChips;
    final title = context.tr('Missing data');
    String key(String name) => first ? name : '$name-${r.episodeId}';
    return _Group(
      key: ValueKey(key('attention-missing')),
      icon: Icons.checklist_rounded,
      title: several
          // Its own direction, so the count stays after it in Arabic.
          ? '$title · ${ChatTextDirection.isolate(registryName(context, o.episodes, e, stage: false))}'
          : title,
      count: r.count,
      badge: _minimum(e, named: !several),
      moreLabel: context.tr(
        widget.overview.canEdit ? 'Fill missing' : 'Show all',
      ),
      moreKey: ValueKey(key('attention-fill-missing')),
      moreIcon: widget.overview.canEdit
          ? Icons.edit_note_rounded
          : Icons.list_rounded,
      onMore: () => widget.onFillMissing(r.episodeId),
      children: [
        for (final m in shown)
          if (!chips || m.note != null)
            _Line(
              key: ValueKey('attention-missing-${m.questionId}'),
              text: m.question,
              detail: m.note?.message,
              onTap: _openOf(m),
            ),
        if (chips && shown.any((m) => m.note == null))
          _chips(shown.where((m) => m.note == null)),
      ],
    );
  }

  /// Short names side by side on the desktop, and on the phone when several
  /// registries would each add a list.
  bool get _asChips =>
      widget.wide || (widget.state.data?.registries.length ?? 0) > 1;

  /// About how tall a group of [shown] is drawn, for [_columns].
  static double _missingHeight(List<AttentionMissing> shown) {
    final lines = shown.where((m) => m.note != null).length;
    return _Group.titleHeight + lines * 66 + (lines < shown.length ? 42 : 0);
  }

  /// The groups in two columns of about the same height, in their order: down
  /// the first, then the second. Counted before "Show all", so opening a list
  /// never moves a group to the other side.
  Widget _columns(List<({Widget child, double height})> parts) {
    double sum(Iterable<({Widget child, double height})> some) =>
        some.fold(0, (sum, p) => sum + p.height + 16);
    var cut = 1;
    var best = double.infinity;
    for (var i = 1; i < parts.length; i++) {
      final tallest = math.max(sum(parts.take(i)), sum(parts.skip(i)));
      if (tallest < best) {
        best = tallest;
        cut = i;
      }
    }
    Widget column(Iterable<({Widget child, double height})> some) =>
        Expanded(child: _stack([for (final p in some) p.child]));
    return Row(
      key: const ValueKey('attention-columns'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        column(parts.take(cut)),
        const SizedBox(width: 28),
        column(parts.skip(cut)),
      ],
    );
  }

  /// What the overview itself knows, when there is no review.
  List<Widget> _fallback() {
    final o = widget.overview;
    final rows = widget.toDo.where((t) => !_isFollowUp(t)).toList();
    return [
      if (rows.isNotEmpty || o.missingCount > 0)
        _Group(
          key: const ValueKey('attention-missing'),
          icon: Icons.checklist_rounded,
          title: context.tr('Missing data'),
          count: o.missingCount > 0 ? o.missingCount : null,
          badge: _minimum(o.mainEpisode),
          moreLabel: context.tr(o.canEdit ? 'Fill missing' : 'Show all'),
          moreKey: const ValueKey('attention-fill-missing'),
          moreIcon: o.canEdit ? Icons.edit_note_rounded : Icons.list_rounded,
          onMore: () => widget.onFillMissing(null),
          children: [
            for (final (i, t) in rows.indexed)
              _Line(
                key: ValueKey('todo-item-$i'),
                text: t.label,
                onTap: widget.onOpenToDo == null
                    ? null
                    : () => widget.onOpenToDo!(t),
              ),
          ],
        ),
    ];
  }

  Widget? _followUp() {
    final o = widget.overview;
    final server = widget.toDo.where(_isFollowUp).firstOrNull;
    if (!o.followUpDue && server == null) return null;
    final date = o.followUpDate;
    return _Line(
      key: const ValueKey('todo-follow-up'),
      leading: Icon(
        Icons.event_repeat_rounded,
        size: 18,
        color: context.nl.warning,
      ),
      text: date == null && server != null
          ? server.label
          : context.tr('3-month follow-up due'),
      detail: date == null ? null : context.nlDates().format(date),
      onTap: widget.onFollowUp,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final s = widget.state;
    final data = s.data;
    final followUp = _followUp();

    if (data != null && data.isEmpty && !s.failed && followUp == null) {
      final line = Row(
        children: [
          Icon(Icons.check_circle_outline_rounded, size: 20, color: c.success),
          const SizedBox(width: 10),
          Expanded(
            child: Wrap(
              spacing: 10,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  context.tr('No alerts and nothing missing right now.'),
                  style: type.small.copyWith(color: c.muted),
                ),
                ..._minimums(),
              ],
            ),
          ),
        ],
      );
      return HomeSurface(
        key: const ValueKey('attention-quiet'),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: _stack([line, ?_dismissed(data)], gap: 12),
      );
    }

    final alerts = data == null || data.alerts.isEmpty ? null : _alerts(data);
    final fallback = _fallback();
    final listsMissing = data == null
        ? !s.loading && fallback.isNotEmpty
        : data.missingCount > 0;
    double rows(int count) => _Group.titleHeight + count * 54;
    double alertRows(int count) => _Group.titleHeight + count * 68;
    final parts = <({Widget child, double height})>[
      if (alerts != null)
        (
          child: alerts,
          height: alertRows(_alertsCut(data!, data.alerts.length)),
        ),
      if (data != null && data.checks.isNotEmpty)
        (
          child: _checks(data),
          height: rows(math.min(data.checks.length, AttentionCard.shownChecks)),
        ),
      if (data != null)
        if (data.shared case final shared) ...[
          if (shared.isNotEmpty)
            (
              child: _shared(shared),
              height:
                  _Group.titleHeight +
                  (math.min(shared.length, AttentionCard.shownShared) / 3)
                          .ceil() *
                      46,
            ),
          for (final (i, r) in data.registries.indexed)
            if (_ownMissing(r, shared) case final own)
              (
                child: _missing(r, own, first: i == 0),
                height: _missingHeight(own),
              ),
        ],
      if (data == null && !s.loading)
        for (final group in fallback)
          (child: group, height: rows(widget.toDo.length)),
      if (!listsMissing && !(data == null && s.loading))
        if (_complete() case final complete?) (child: complete, height: 28),
      if (followUp != null) (child: followUp, height: 54),
      if (data != null)
        if (_dismissed(data) case final dismissed?)
          (child: dismissed, height: 44),
    ];

    return HomeSurface(
      key: const ValueKey('overview-attention'),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: OverviewTitle(
              context.tr('Needs your attention'),
              icon: Icons.notifications_active_outlined,
            ),
          ),
          const SizedBox(height: 12),
          if (s.failed) ...[
            _LoadProblem(hasOld: data != null, onRetry: widget.actions.onRetry),
            const SizedBox(height: 12),
          ],
          if (data == null && s.loading)
            const _Checking(key: ValueKey('attention-loading')),
          if (widget.wide && parts.length > 1)
            _columns(parts)
          else
            _stack([for (final p in parts) p.child]),
        ],
      ),
    );
  }

  Widget _stack(List<Widget> children, {double gap = 16}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, child) in children.indexed) ...[
        if (i > 0) SizedBox(height: gap),
        child,
      ],
    ],
  );
}

/// "Alerts · 12", its rows, and a link to the rest.
class _Group extends StatelessWidget {
  const _Group({
    super.key,
    required this.icon,
    required this.title,
    required this.children,
    this.count,
    this.critical = 0,
    this.badge,
    this.moreLabel,
    this.moreKey,
    this.moreIcon,
    this.onMore,
  });

  /// The title's line, for the height the card works out by itself.
  static const titleHeight = 42.0;

  final IconData icon;
  final String title;
  final int? count;
  final int critical;

  /// After the title, e.g. "Minimum reached".
  final Widget? badge;
  final String? moreLabel;
  final Key? moreKey;
  final IconData? moreIcon;
  final VoidCallback? onMore;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final badge = this.badge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (badge == null)
          _titleLine(context, more: _more(context))
        else
          LayoutBuilder(
            builder: (context, box) {
              final more = _more(context);
              if (box.maxWidth >= _oneLineWidth || more == null) {
                return _titleLine(context, badge: badge, more: more);
              }
              // On a phone the title has its own line, so neither it nor the
              // badge is squeezed by the button.
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _titleLine(context),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [badge, more],
                  ),
                ],
              );
            },
          ),
        for (final child in children) ...[const SizedBox(height: 6), child],
      ],
    );
  }

  /// From this width the title, the badge and the button share a line.
  static const _oneLineWidth = 440.0;

  Widget _titleLine(BuildContext context, {Widget? badge, Widget? more}) {
    final c = context.nl;
    final type = context.nlType;
    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: this.badge != null && badge == null ? 26 : 36,
      ),
      child: Row(
        children: [
          Icon(icon, size: 17, color: c.accent),
          const SizedBox(width: 8),
          Expanded(
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  count == null ? title : '$title · $count',
                  style: type.small.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: c.muted,
                  ),
                ),
                if (critical > 0)
                  Container(
                    key: const ValueKey('attention-critical-count'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: c.dangerFill,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${context.tr('Critical')} · $critical',
                      style: type.small.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: c.danger,
                      ),
                    ),
                  ),
                ?badge,
              ],
            ),
          ),
          ?more,
        ],
      ),
    );
  }

  Widget? _more(BuildContext context) => moreLabel == null || onMore == null
      ? null
      : TextButton.icon(
          key: moreKey,
          onPressed: onMore,
          style: TextButton.styleFrom(
            foregroundColor: context.nl.accent,
            minimumSize: const Size(44, 36),
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          icon: moreIcon == null ? null : Icon(moreIcon, size: 18),
          label: Text(
            moreLabel!,
            style: context.nlType.small.copyWith(
              color: context.nl.accent,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
}

/// How an alert reads on this card: red for critical, amber for a note or a
/// warning, grey for a finding about the entered data. Notes use the warning
/// colour so they ask for a look without the blue info style.
({Color color, Color fill, IconData icon}) _cardAlertLook(
  BuildContext context,
  ReviewWarning alert,
) {
  final c = context.nl;
  if (alert.isCritical) {
    return (
      color: c.danger,
      fill: c.dangerFill,
      icon: Icons.error_outline_rounded,
    );
  }
  if (alert.isDataQuality) {
    return (
      color: c.muted,
      fill: c.segmentTrack,
      icon: Icons.fact_check_outlined,
    );
  }
  if (alert.isInfo) {
    return (
      color: c.warning,
      fill: c.warningFill,
      icon: Icons.notifications_active_outlined,
    );
  }
  return (
    color: c.warning,
    fill: c.warningFill,
    icon: Icons.warning_amber_rounded,
  );
}

String? _alertLevel(BuildContext context, ReviewWarning alert) {
  if (alert.isCritical) return context.tr('Critical');
  if (alert.isDataQuality) return context.tr('Data quality');
  if (alert.isInfo) return context.tr('Note');
  return null;
}

/// One alert: a tinted row, a severity rail, and the level in words.
class _AlertRow extends StatelessWidget {
  const _AlertRow({
    super.key,
    required this.finding,
    this.sharesTitle = false,
    this.onTap,
  });

  final AttentionFinding finding;

  /// Two rules can speak about one reading ("Creatinine 1.9 · 23 Dec"); the
  /// first words of each say what differs.
  final bool sharesTitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final w = finding.finding;
    final look = _cardAlertLook(context, w);
    final level = _alertLevel(context, w);
    final type = context.nlType;
    final radius = BorderRadius.circular(14);
    final detail =
        w.notes.firstOrNull ??
        (sharesTitle && w.title != null ? w.message : null);
    return Material(
      color: look.fill,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: look.color.withValues(alpha: .22)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 4, color: look.color),
              Expanded(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 52),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      10,
                      10,
                      6,
                      10,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: look.color.withValues(alpha: .14),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Icon(look.icon, size: 18, color: look.color),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (level != null)
                                Text(
                                  level,
                                  style: type.small.copyWith(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: .2,
                                    color: look.color,
                                  ),
                                ),
                              NLOwnText(
                                w.headline,
                                maxLines: w.title == null ? 8 : 3,
                                overflow: TextOverflow.ellipsis,
                                style: type.small.copyWith(
                                  fontSize: 14,
                                  height: 1.3,
                                  color: context.nl.text,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (detail != null)
                                NLOwnText(
                                  detail,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: type.small.copyWith(
                                    fontSize: 12,
                                    color: context.nl.muted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (onTap != null)
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: look.color.withValues(alpha: .75),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A value to check: a plain row. A critical one is filled red with the word
/// "Critical".
class _FindingRow extends StatelessWidget {
  const _FindingRow({super.key, required this.finding, this.onTap});

  final AttentionFinding finding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final w = finding.finding;
    final look = alertLook(context, w);
    // The whole text is a tap away; without a short title it is all shown.
    return _Line(
      text: w.headline,
      detail: w.notes.firstOrNull,
      level: w.isCritical ? context.tr('Critical') : null,
      fill: w.isCritical ? look.fill : null,
      maxLines: w.title == null ? 8 : 3,
      leading: Icon(look.icon, size: w.isCritical ? 20 : 18, color: look.color),
      onTap: onTap,
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({
    super.key,
    required this.text,
    this.detail,
    this.level,
    this.leading,
    this.fill,
    this.maxLines = 2,
    this.onTap,
  });

  final String text;
  final String? detail;

  /// The severity in words, so it never rests on color alone.
  final String? level;
  final Widget? leading;
  final Color? fill;
  final int maxLines;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final radius = BorderRadius.circular(13);
    final leading = this.leading;
    return Material(
      color: fill ?? OverviewLook.inset(c),
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              leading == null ? 12 : 8,
              fill == null ? 8 : 10,
              6,
              fill == null ? 8 : 10,
            ),
            child: Row(
              children: [
                if (leading != null) ...[
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: leading is Icon && leading.color != null
                          ? leading.color!.withValues(alpha: .12)
                          : c.surface,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: leading,
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (level != null)
                        Text(
                          level!,
                          style: type.small.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: c.danger,
                          ),
                        ),
                      NLOwnText(
                        text,
                        maxLines: maxLines,
                        overflow: TextOverflow.ellipsis,
                        style: type.small.copyWith(
                          fontSize: 13.5,
                          height: 1.35,
                          color: c.text,
                          fontWeight: level == null
                              ? FontWeight.w500
                              : FontWeight.w600,
                        ),
                      ),
                      if (detail != null)
                        NLOwnText(
                          detail!,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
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
                    size: 20,
                    color: c.muted.withValues(alpha: .8),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A missing answer by its name; a tap opens its question.
class _MissingChip extends StatelessWidget {
  const _MissingChip({super.key, required this.text, this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final radius = BorderRadius.circular(12);
    return Semantics(
      button: onTap != null,
      child: Material(
        color: OverviewLook.inset(c),
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                12,
                6,
                onTap == null ? 12 : 6,
                6,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: NLOwnText(
                      text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.nlType.small.copyWith(
                        fontSize: 13,
                        height: 1.35,
                        fontWeight: FontWeight.w500,
                        color: c.text,
                      ),
                    ),
                  ),
                  if (onTap != null) ...[
                    const SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: c.muted.withValues(alpha: .8),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The alerts could not be read: said in words, never shown as "nothing".
class _LoadProblem extends StatelessWidget {
  const _LoadProblem({required this.hasOld, this.onRetry});

  final bool hasOld;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Column(
    key: const ValueKey('attention-failed'),
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      NLNotice(
        text: context.tr(
          hasOld
              ? "Couldn't refresh the alerts. This list may be incomplete."
              : "Couldn't load the alerts.",
        ),
        kind: NLNoticeKind.warning,
        icon: Icons.warning_amber_rounded,
      ),
      if (onRetry != null)
        TextButton.icon(
          key: const ValueKey('attention-retry'),
          onPressed: onRetry,
          style: TextButton.styleFrom(
            foregroundColor: context.nl.accent,
            minimumSize: const Size(44, 36),
          ),
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: Text(
            context.tr('Retry'),
            style: context.nlType.small.copyWith(
              color: context.nl.accent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
    ],
  );
}

class _Checking extends StatelessWidget {
  const _Checking({super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.tr('Loading the alerts'),
    child: const NLSkeletonBlocks([36, 36], gap: 8),
  );
}

/// The opened alert: the rule, what to do, and the source.
class _AlertDetails extends StatelessWidget {
  const _AlertDetails({
    required this.finding,
    this.onGoToField,
    this.onDismiss,
  });

  final AttentionFinding finding;
  final VoidCallback? onGoToField;
  final Future<bool> Function(InsightDismissReason reason, String? note)?
  onDismiss;

  String _level(BuildContext context, ReviewWarning insight) {
    if (insight.isCritical) return context.tr('Critical');
    if (insight.isDataQuality) return context.tr('Data quality');
    if (insight.isInfo) return context.tr('Note');
    return context.tr('Alerts');
  }

  Future<void> _dismiss(BuildContext context) async {
    final insight = finding.finding;
    final picked = await showDismissInsightSheet(
      context,
      explainReason: insight.isCritical || insight.severity == 'warning',
    );
    if (picked == null || !context.mounted) return;
    final ok = await onDismiss!(picked.$1, picked.$2);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr("Couldn't save. Try again."))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final insight = finding.finding;
    final c = context.nl;
    final type = context.nlType;
    final look = _cardAlertLook(context, insight);
    final lines = <String>[
      ...insight.notes,
      if (insight.title != null && insight.title != insight.message)
        insight.message,
      ...insight.also,
    ];
    return SingleChildScrollView(
      key: const ValueKey('attention-details'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLSheetHead(
            icon: look.icon,
            title: context.tr('Needs your attention'),
            subtitle: _level(context, insight),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            decoration: BoxDecoration(
              color: c.background,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: c.hairline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: look.color.withValues(alpha: .12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(look.icon, size: 20, color: look.color),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: NLOwnText(
                        insight.headline,
                        style: type.body.copyWith(
                          fontWeight: FontWeight.w700,
                          color: c.text,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
                if (lines.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  for (final line in lines) ...[
                    NLOwnText(
                      line,
                      style: type.small.copyWith(color: c.text, height: 1.4),
                    ),
                    const SizedBox(height: 6),
                  ],
                ],
              ],
            ),
          ),
          if (onGoToField != null) ...[
            const SizedBox(height: 14),
            NLPrimaryButton(
              key: ValueKey('insight-go-${insight.rule}'),
              label: context.tr('Go to field'),
              icon: Icons.edit_outlined,
              arrow: false,
              onPressed: onGoToField,
            ),
          ],
          if (insight.hasReference ||
              (onDismiss != null && insight.rule != null)) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                if (insight.hasReference)
                  Expanded(
                    child: NLSecondaryButton(
                      key: ValueKey('insight-reference-${insight.rule}'),
                      label: context.tr('Reference'),
                      icon: Icons.menu_book_outlined,
                      height: 46,
                      fontSize: 14,
                      onPressed: () => showInsightReference(context, insight),
                    ),
                  ),
                if (insight.hasReference &&
                    onDismiss != null &&
                    insight.rule != null)
                  const SizedBox(width: 8),
                if (onDismiss != null && insight.rule != null)
                  Expanded(
                    child: NLSecondaryButton(
                      key: ValueKey('insight-dismiss-${insight.rule}'),
                      label: context.tr('Dismiss'),
                      icon: Icons.close_rounded,
                      height: 46,
                      fontSize: 14,
                      onPressed: () => _dismiss(context),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          NLOwnText(
            context.tr('EgyAkin suggests; the doctor decides.'),
            style: type.small.copyWith(color: c.muted),
          ),
        ],
      ),
    );
  }
}
