import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/my_research_api.dart';
import 'query_fix_sheet.dart';
import 'snapshot_study.dart' show ResearchTrack;

void _defaultTrack(String event, Map<String, Object> props) =>
    unawaited(AppAnalytics.track(event, props));

/// My research (spec 5.6): my numbers, data quality, open queries, my
/// studies, papers that used my cases and the certificate. Plain bars,
/// two columns on desktop.
class MyResearchPage extends StatefulWidget {
  const MyResearchPage({
    super.key,
    required this.api,
    required this.onOpenPlace,
    this.certificate,
    this.openUrl,
    this.track,
  });

  final MyResearchApi api;

  /// Opens the patient file at an answer (quality Fix, query "Open case").
  final ValueChanged<AnswerPlace> onOpenPlace;

  /// The certificate card (5.7), without the opt-in switch.
  final Widget? certificate;
  final ValueChanged<String>? openUrl;
  final ResearchTrack? track;

  @override
  State<MyResearchPage> createState() => _MyResearchPageState();
}

class _MyResearchPageState extends State<MyResearchPage> {
  MyResearch? _me;
  List<QualityIssue> _quality = const [];
  List<DataQuery> _queries = const [];
  bool _failed = false;

  void _track(String e, Map<String, Object> p) =>
      (widget.track ?? _defaultTrack)(e, p);

  @override
  void initState() {
    super.initState();
    _track('my_research_opened', const {});
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _failed = false;
      _me = null;
    });
    try {
      final me = await widget.api.me();
      // Quality and queries are optional parts: a failure hides them.
      final quality = await widget.api.quality().catchError(
        (Object _) => <QualityIssue>[],
      );
      final queries = await widget.api.openQueries().catchError(
        (Object _) => <DataQuery>[],
      );
      if (!mounted) return;
      setState(() {
        _me = me;
        _quality = quality;
        _queries = queries;
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _fixIssue(QualityIssue issue) {
    final place = issue.first;
    if (place == null) return;
    _track('quality_fix_opened', {'issue': issue.type});
    widget.onOpenPlace(place);
  }

  Future<void> _answer(DataQuery q, {required bool fix}) async {
    final done = await showCentersSheet<bool>(
      context,
      builder: (_) => NewLookTheme(
        child: fix
            ? QueryFixSheet(
                query: q,
                api: widget.api,
                onOpenCase: () => widget.onOpenPlace(q.place),
              )
            : QueryReplySheet(query: q, api: widget.api),
      ),
    );
    if (done == true && mounted) {
      _track('query_answered', {'kind': fix ? 'fix' : 'reply'});
      setState(() => _queries = [..._queries.where((x) => x.id != q.id)]);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.tr('Sent'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final me = _me;
    Widget body;
    if (_failed) {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLNotice(
            text: context.tr("Couldn't load. Try again."),
            icon: Icons.warning_amber_rounded,
          ),
          const SizedBox(height: 12),
          NLSecondaryButton(
            key: const ValueKey('my-research-retry'),
            label: context.tr('Retry'),
            onPressed: _load,
          ),
        ],
      );
    } else if (me == null) {
      body = Column(
        key: const ValueKey('my-research-skeleton'),
        children: [
          for (final h in const [84.0, 140.0, 120.0])
            Container(
              height: h,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: c.segmentTrack,
                borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
              ),
            ),
        ],
      );
    } else if (me.isNew) {
      body = Padding(
        key: const ValueKey('my-research-empty'),
        padding: const EdgeInsets.symmetric(vertical: 48),
        child: Column(
          children: [
            Icon(Icons.science_outlined, size: 40, color: c.muted),
            const SizedBox(height: 12),
            Text(
              context.tr(
                'Your research numbers start with your first complete case',
              ),
              textAlign: TextAlign.center,
              style: type.label.copyWith(color: c.text),
            ),
          ],
        ),
      );
    } else {
      final start = <Widget>[
        _numbers(context, me),
        if (_quality.isNotEmpty) _qualityCard(context),
        if (_queries.isNotEmpty) _queriesCard(context),
      ];
      final end = <Widget>[
        if (me.studies.isNotEmpty) _studiesCard(context, me),
        if (me.papers.isNotEmpty) _papersCard(context, me),
        ?widget.certificate,
      ];
      body = LayoutBuilder(
        builder: (context, box) {
          Widget column(List<Widget> items) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final w in items) ...[w, const SizedBox(height: 12)],
            ],
          );
          if (box.maxWidth >= 900) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: column(start)),
                const SizedBox(width: 16),
                Expanded(child: column(end)),
              ],
            );
          }
          return column([...start, ...end]);
        },
      );
    }
    return NLPageScaffold(
      title: context.tr('My research'),
      maxWidth: 1100,
      desktopMaxWidth: ContentWidth.dashboard,
      child: body,
    );
  }

  Widget _card(
    BuildContext context,
    String key,
    String title,
    List<Widget> children,
  ) {
    final c = context.nl;
    return NLCard(
      key: ValueKey(key),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: context.nlType.label.copyWith(
              color: c.text,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Widget _numbers(BuildContext context, MyResearch me) {
    final c = context.nl;
    final type = context.nlType;
    Widget number(String key, String value, String label) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            key: ValueKey('my-research-$key'),
            textDirection: TextDirection.ltr,
            style: type.label.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: type.small.copyWith(fontSize: 12, color: c.muted),
          ),
        ],
      ),
    );
    return NLCard(
      key: const ValueKey('my-research-numbers'),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Row(
        children: [
          number('cases', '${me.cases}', context.tr('Cases')),
          number('complete', '${me.completeCases}', context.tr('Complete')),
          number(
            'completeness',
            '${me.completenessPct}%',
            context.tr('Completeness'),
          ),
          number('points', '${me.points}', context.tr('Points')),
        ],
      ),
    );
  }

  Widget _qualityCard(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final lang = context.currentLocale?.languageCode ?? 'en';
    return _card(context, 'my-research-quality', context.tr('Data quality'), [
      for (final i in _quality)
        Row(
          children: [
            Expanded(
              child: Text(
                i.labelFor(lang),
                style: type.body.copyWith(color: c.text),
              ),
            ),
            Text(
              '${i.count}',
              style: type.label.copyWith(
                color: c.warning,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (i.first != null)
              TextButton(
                key: ValueKey('quality-fix-${i.type}'),
                onPressed: () => _fixIssue(i),
                style: TextButton.styleFrom(foregroundColor: c.accent),
                child: Text(context.tr('Fix')),
              ),
          ],
        ),
    ]);
  }

  Widget _queriesCard(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return _card(context, 'my-research-queries', context.tr('Open queries'), [
      for (final q in _queries)
        Container(
          key: ValueKey('query-${q.id}'),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.hairline)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(q.text, style: type.body.copyWith(color: c.text)),
              Text(
                [
                  if (q.askedBy != null)
                    context
                        .tr('Asked by {name}')
                        .replaceAll('{name}', q.askedBy!),
                  context
                      .tr('Case #{id}')
                      .replaceAll('{id}', q.place.patientId),
                ].join(' · '),
                style: type.small.copyWith(color: c.muted),
              ),
              Wrap(
                spacing: 4,
                children: [
                  TextButton(
                    key: ValueKey('query-fix-${q.id}'),
                    onPressed: () => _answer(q, fix: true),
                    style: TextButton.styleFrom(foregroundColor: c.accent),
                    child: Text(context.tr('Fix')),
                  ),
                  TextButton(
                    key: ValueKey('query-reply-${q.id}'),
                    onPressed: () => _answer(q, fix: false),
                    style: TextButton.styleFrom(foregroundColor: c.accent),
                    child: Text(context.tr('Reply')),
                  ),
                  TextButton(
                    key: ValueKey('query-open-${q.id}'),
                    onPressed: () => widget.onOpenPlace(q.place),
                    style: TextButton.styleFrom(foregroundColor: c.muted),
                    child: Text(context.tr('Open case')),
                  ),
                ],
              ),
            ],
          ),
        ),
    ]);
  }

  Widget _studiesCard(BuildContext context, MyResearch me) {
    final c = context.nl;
    final type = context.nlType;
    return _card(context, 'my-research-studies', context.tr('My studies'), [
      for (final s in me.studies)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: NLOwnText(
                      s.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.body.copyWith(color: c.text),
                    ),
                  ),
                  Text(
                    s.target == null
                        ? '${s.enrolled}'
                        : context
                              .tr('{x} of {y}')
                              .replaceAll('{x}', '${s.enrolled}')
                              .replaceAll('{y}', '${s.target}'),
                    key: ValueKey('study-counter-${s.id}'),
                    style: type.small.copyWith(
                      color: c.text,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (s.target != null && s.target! > 0) ...[
                const SizedBox(height: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: (s.enrolled / s.target!).clamp(0, 1).toDouble(),
                    minHeight: 6,
                    backgroundColor: c.segmentTrack,
                    valueColor: AlwaysStoppedAnimation(c.accent),
                  ),
                ),
              ],
              Text(
                context.tr('My cases: {n}').replaceAll('{n}', '${s.myCases}'),
                style: type.small.copyWith(fontSize: 12, color: c.muted),
              ),
            ],
          ),
        ),
    ]);
  }

  Widget _papersCard(BuildContext context, MyResearch me) {
    final c = context.nl;
    final type = context.nlType;
    return _card(
      context,
      'my-research-papers',
      context.tr('Papers my cases were used in'),
      [
        for (final p in me.papers)
          InkWell(
            onTap: p.url == null || widget.openUrl == null
                ? null
                : () => widget.openUrl!(p.url!),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.title, style: type.body.copyWith(color: c.text)),
                  if (p.journal != null || p.year != null)
                    Text(
                      [?p.journal, if (p.year != null) '${p.year}'].join(' · '),
                      style: type.small.copyWith(color: c.muted),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// Reply to a query.
class QueryReplySheet extends StatefulWidget {
  const QueryReplySheet({
    super.key,
    required this.query,
    required this.api,
  });

  final DataQuery query;
  final MyResearchApi api;

  @override
  State<QueryReplySheet> createState() => _QueryReplySheetState();
}

class _QueryReplySheetState extends State<QueryReplySheet> {
  final _text = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _text.text.trim();
    if (_sending || text.isEmpty) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    final failed = context.tr("Couldn't save. Try again.");
    try {
      await widget.api.replyQuery(widget.query.id, text);
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      final message = e is PatientApiException ? e.message : null;
      setState(() {
        _sending = false;
        _error = message ?? failed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final q = widget.query;
    return SingleChildScrollView(
      key: const ValueKey('query-answer-sheet'),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.tr('Reply'),
            style: type.label.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: c.text,
            ),
          ),
          const SizedBox(height: 8),
          Text(q.text, style: type.body.copyWith(color: c.text)),
          if (q.question != null || q.value != null) ...[
            const SizedBox(height: 6),
            Text(
              [?q.question, if (q.value != null) '“${q.value}”'].join(': '),
              style: type.small.copyWith(color: c.muted),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('query-answer-text'),
            controller: _text,
            autofocus: true,
            minLines: 2,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: '${context.tr('Your reply')} *',
            ),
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
          ListenableBuilder(
            listenable: _text,
            builder: (context, _) => NLPrimaryButton(
              key: const ValueKey('query-answer-send'),
              label: context.tr('Send'),
              arrow: false,
              loading: _sending,
              missing: [
                if (_text.text.trim().isEmpty) context.tr('Your reply'),
              ],
              onPressed: _send,
            ),
          ),
        ],
      ),
    );
  }
}
