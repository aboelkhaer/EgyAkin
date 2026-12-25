import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/research_api.dart';

typedef ResearchTrack = void Function(String event, Map<String, Object> props);

void _defaultTrack(String event, Map<String, Object> props) =>
    unawaited(AppAnalytics.track(event, props));

/// Where the banner's "×" is remembered (7 days per study).
abstract class SnapshotBannerStore {
  Future<DateTime?> dismissedAt(String studyId);
  Future<void> dismiss(String studyId, DateTime at);
}

class PrefsSnapshotBannerStore implements SnapshotBannerStore {
  const PrefsSnapshotBannerStore();

  static String _key(String id) => 'v4_snapshot_banner_dismissed_$id';

  @override
  Future<DateTime?> dismissedAt(String studyId) async {
    final prefs = await SharedPreferences.getInstance();
    final ms = prefs.getInt(_key(studyId));
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  @override
  Future<void> dismiss(String studyId, DateTime at) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key(studyId), at.millisecondsSinceEpoch);
  }
}

String _dates(BuildContext context, OpenStudy s) {
  final f = context.nlDates('d MMM');
  if (s.startsAt == null && s.endsAt == null) return '';
  if (s.startsAt == null) return f.format(s.endsAt!);
  if (s.endsAt == null) return f.format(s.startsAt!);
  return '${f.format(s.startsAt!)} – ${f.format(s.endsAt!)}';
}

String _daysLeftText(BuildContext context, int? days) => days == null
    ? ''
    : days == 1
    ? context.tr('1 day left.')
    : context.trCount('{n} days left.', days);

/// Home: the "Join the study" banner for open snapshot studies not joined
/// yet, and a progress card per joined one (spec 5.1). Shows nothing
/// while loading or when the server has no open studies.
class SnapshotStudiesSection extends StatefulWidget {
  const SnapshotStudiesSection({
    super.key,
    required this.api,
    this.store = const PrefsSnapshotBannerStore(),
    this.track,
    this.now,
    this.onOpenStudy,
  });

  /// Opens a joined study's own page.
  final ValueChanged<OpenStudy>? onOpenStudy;

  final ResearchApi api;
  final SnapshotBannerStore store;
  final ResearchTrack? track;
  final DateTime Function()? now;

  @override
  State<SnapshotStudiesSection> createState() => _SnapshotStudiesSectionState();
}

class _SnapshotStudiesSectionState extends State<SnapshotStudiesSection> {
  List<OpenStudy> _studies = const [];
  final _hidden = <String>{};

  DateTime get _now => (widget.now ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final all = await widget.api.openStudies();
      final studies = [
        for (final s in all)
          if (s.type == null || s.type == 'snapshot')
            if (s.isRunning(_now)) s,
      ];
      final hidden = <String>{};
      for (final s in studies.where((s) => !s.joined)) {
        final at = await widget.store.dismissedAt(s.id);
        if (at != null && _now.difference(at) < const Duration(days: 7)) {
          hidden.add(s.id);
        }
      }
      if (!mounted) return;
      setState(() {
        _studies = studies;
        _hidden
          ..clear()
          ..addAll(hidden);
      });
    } catch (_) {
      // Hidden when the server has no snapshot studies.
    }
  }

  void _track(String e, Map<String, Object> p) =>
      (widget.track ?? _defaultTrack)(e, p);

  Future<void> _dismiss(OpenStudy s) async {
    setState(() => _hidden.add(s.id));
    _track('study_banner_dismissed', const {});
    await widget.store.dismiss(s.id, _now);
  }

  Future<void> _openJoin(OpenStudy s) async {
    final joined = await showCentersSheet<bool>(
      context,
      builder: (_) => JoinStudySheet(study: s, api: widget.api, now: _now),
    );
    if (joined == true && mounted) {
      _track('study_joined', {'type': s.type ?? 'snapshot'});
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.tr('You joined the study.'))),
        );
      await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final banner = _studies
        .where((s) => !s.joined && !_hidden.contains(s.id))
        .firstOrNull;
    final joined = _studies.where((s) => s.joined).toList();
    if (banner == null && joined.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (banner != null)
            _SnapshotBanner(
              study: banner,
              daysLeft: banner.daysLeft(_now),
              onJoin: () => _openJoin(banner),
              onDismiss: () => _dismiss(banner),
            ),
          for (final s in joined) ...[
            if (banner != null || s != joined.first) const SizedBox(height: 10),
            StudyProgressCard(
              study: s,
              api: widget.api,
              now: _now,
              onTap: widget.onOpenStudy == null
                  ? null
                  : () => widget.onOpenStudy!(s),
            ),
          ],
        ],
      ),
    );
  }
}

class _SnapshotBanner extends StatelessWidget {
  const _SnapshotBanner({
    required this.study,
    required this.daysLeft,
    required this.onJoin,
    required this.onDismiss,
  });

  final OpenStudy study;
  final int? daysLeft;
  final VoidCallback onJoin;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final text = [
      context.tr('Snapshot study: {name}.').replaceAll('{name}', study.name),
      _daysLeftText(context, daysLeft),
    ].where((t) => t.isNotEmpty).join(' ');
    return Container(
      key: const ValueKey('snapshot-banner'),
      padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 4, 10),
      decoration: BoxDecoration(
        color: c.infoFill,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      ),
      child: Row(
        children: [
          Icon(Icons.auto_awesome_outlined, color: c.info, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: type.body.copyWith(color: c.text)),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            key: const ValueKey('snapshot-join'),
            onPressed: onJoin,
            style: FilledButton.styleFrom(
              backgroundColor: c.primary,
              foregroundColor: c.onPrimary,
              visualDensity: VisualDensity.compact,
            ),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(context.tr('Join')),
          ),
          IconButton(
            key: const ValueKey('snapshot-dismiss'),
            tooltip: context.tr('Not now'),
            onPressed: onDismiss,
            icon: Icon(Icons.close_rounded, color: c.muted, size: 20),
          ),
        ],
      ),
    );
  }
}

/// What joining means, then Join (spec 5.1). Pops `true` once joined.
class JoinStudySheet extends StatefulWidget {
  const JoinStudySheet({
    super.key,
    required this.study,
    required this.api,
    this.now,
  });

  final OpenStudy study;
  final ResearchApi api;
  final DateTime? now;

  @override
  State<JoinStudySheet> createState() => _JoinStudySheetState();
}

class _JoinStudySheetState extends State<JoinStudySheet> {
  bool _joining = false;
  String? _error;

  Future<void> _join() async {
    setState(() {
      _joining = true;
      _error = null;
    });
    final failed = context.tr("Couldn't save. Try again.");
    try {
      await widget.api.joinStudy(widget.study.id);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      // 422 when the study ended or is full: the server says why.
      final message = e is PatientApiException ? e.message : null;
      if (mounted) {
        setState(() {
          _joining = false;
          _error = message ?? failed;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final s = widget.study;
    final description = s.descriptionFor(
      context.currentLocale?.languageCode ?? 'en',
    );
    final lang = context.currentLocale?.languageCode ?? 'en';
    Widget row(IconData icon, String label, String value) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: c.muted),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: type.small.copyWith(color: c.muted)),
                Text(value, style: type.body.copyWith(color: c.text)),
              ],
            ),
          ),
        ],
      ),
    );
    final registry = s.registryFor(lang);
    final dates = _dates(context, s);
    return SingleChildScrollView(
      key: const ValueKey('join-study-sheet'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLOwnText(
            s.name,
            style: type.label.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          if (description != null) ...[
            const SizedBox(height: 6),
            NLOwnText(
              description,
              key: const ValueKey('join-study-description'),
              style: type.body.copyWith(color: c.muted),
            ),
          ],
          const SizedBox(height: 14),
          if (dates.isNotEmpty)
            row(Icons.event_outlined, context.tr('Dates'), dates),
          row(
            Icons.rule_rounded,
            context.tr('What counts'),
            [
              if (registry != null) registry,
              if (dates.isNotEmpty)
                context
                    .tr('Cases registered {dates}')
                    .replaceAll('{dates}', dates),
            ].join(' · ').ifEmpty(context.tr('Cases you register')),
          ),
          if (s.targetN != null)
            row(
              Icons.flag_outlined,
              context.tr('Target'),
              context.trCount('{n} cases', s.targetN!),
            ),
          if (s.extraQuestions > 0)
            row(
              Icons.playlist_add_rounded,
              context.tr('Extra questions'),
              '${s.extraQuestions}',
            ),
          const SizedBox(height: 4),
          NLNotice(
            text: context.tr(
              'Cases you register in the window are added; you can remove any.',
            ),
            kind: NLNoticeKind.info,
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            NLNotice(
              text: _error!,
              kind: NLNoticeKind.danger,
              icon: Icons.warning_amber_rounded,
            ),
          ],
          const SizedBox(height: 16),
          NLPrimaryButton(
            key: const ValueKey('join-study-confirm'),
            label: context.tr('Join'),
            icon: Icons.group_add_outlined,
            loading: _joining,
            onPressed: _joining ? null : _join,
          ),
        ],
      ),
    );
  }
}

extension on String {
  String ifEmpty(String other) => isEmpty ? other : this;
}

/// My cases / my center / total against the target, and days left
/// (spec 5.1). Plain bars, no chart package.
class StudyProgressCard extends StatefulWidget {
  const StudyProgressCard({
    super.key,
    required this.study,
    required this.api,
    this.now,
    this.onTap,
  });

  final OpenStudy study;
  final ResearchApi api;
  final DateTime? now;

  /// Opens the study.
  final VoidCallback? onTap;

  @override
  State<StudyProgressCard> createState() => _StudyProgressCardState();
}

class _StudyProgressCardState extends State<StudyProgressCard> {
  StudyProgress? _p;

  @override
  void initState() {
    super.initState();
    widget.api.studyProgress(widget.study.id).then((p) {
      if (mounted) setState(() => _p = p);
    }, onError: (Object _) {});
  }

  @override
  Widget build(BuildContext context) {
    final p = _p;
    if (p == null) return const SizedBox.shrink();
    final c = context.nl;
    final type = context.nlType;
    final target = p.target ?? widget.study.targetN;
    final max = [
      target ?? 0,
      p.total,
      1,
    ].reduce((a, b) => a > b ? a : b).toDouble();
    Widget bar(String key, String label, int value) => Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(label, style: type.small.copyWith(color: c.muted)),
              ),
              Text(
                target == null || key != 'total' ? '$value' : '$value / $target',
                key: ValueKey('study-progress-$key'),
                style: type.small.copyWith(
                  color: c.text,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: (value / max).clamp(0, 1),
              minHeight: 6,
              backgroundColor: c.segmentTrack,
              valueColor: AlwaysStoppedAnimation(c.accent),
            ),
          ),
        ],
      ),
    );
    final days = p.daysLeft ?? widget.study.daysLeft(widget.now);
    final card = NLCard(
      key: ValueKey('study-progress-card-${widget.study.id}'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.science_outlined, color: c.accent, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.study.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.label.copyWith(color: c.text),
                ),
              ),
              if (days != null)
                Text(
                  _daysLeftText(context, days),
                  style: type.small.copyWith(color: c.muted),
                ),
              if (widget.onTap != null) ...[
                const SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded, size: 20, color: c.muted),
              ],
            ],
          ),
          bar('mine', context.tr('My cases'), p.mine),
          bar('center', context.tr('My center'), p.center),
          bar('total', context.tr('All centers'), p.total),
        ],
      ),
    );
    return widget.onTap == null
        ? card
        : InkWell(
            borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
            onTap: widget.onTap,
            child: card,
          );
  }
}

/// The study's short name as a muted pill on patient rows (spec 5.1).
class StudyBadge extends StatelessWidget {
  const StudyBadge({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: c.segmentTrack,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.nlType.small.copyWith(fontSize: 11, color: c.muted),
      ),
    );
  }
}
