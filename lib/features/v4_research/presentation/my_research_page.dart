import 'package:egy_akin/app/shared/widgets/no_access_view.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/shared/widgets/leave_guard.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_centers/presentation/widgets/choice_row.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/my_research_api.dart';
import 'quality_cases_page.dart';
import 'query_fix_sheet.dart';
import 'snapshot_study.dart' show ResearchTrack;
import 'study_page.dart' show studyStatusText;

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
    this.tools,
    this.onOpenStudy,
    this.onAddPatient,
    this.onOpenRegistries,
    this.certificate,
    this.openUrl,
    this.track,
  });

  final MyResearchApi api;

  /// Opens the patient file at an answer (quality Fix, query "Open case");
  /// done when the doctor is back, and the numbers are read again.
  final FutureOr<void> Function(AnswerPlace) onOpenPlace;

  /// The doors to the research pages, above the numbers.
  final Widget? tools;

  /// Opens a study's own page.
  final FutureOr<void> Function(MyStudy study)? onOpenStudy;

  /// Buttons for a doctor with no case yet.
  final VoidCallback? onAddPatient;
  final VoidCallback? onOpenRegistries;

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

  /// [quiet] keeps the page as it is until the new numbers are there.
  Future<void> _load({bool quiet = false}) async {
    if (!quiet) {
      setState(() {
        _failed = false;
        _me = null;
      });
    }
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
      if (mounted && !quiet) setState(() => _failed = true);
    }
  }

  /// Opens another page, then reads the numbers again.
  Future<void> _then(FutureOr<void> opened) async {
    await opened;
    if (mounted) await _load(quiet: true);
  }

  Future<void> _fixIssue(QualityIssue issue) async {
    final place = issue.cases.firstOrNull?.place ?? issue.first;
    if (place == null) return;
    _track('quality_fix_opened', {'issue': issue.type});
    await _then(
      issue.cases.length > 1
          ? Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => NewLookTheme(
                  child: QualityCasesPage(
                    issue: issue,
                    onOpenPlace: widget.onOpenPlace,
                  ),
                ),
              ),
            )
          : widget.onOpenPlace(place),
    );
  }

  Future<void> _answer(DataQuery q, {required bool fix}) async {
    final done = await showCentersSheet<bool>(
      context,
      builder: (_) => NewLookTheme(
        child: fix
            ? QueryFixSheet(
                query: q,
                api: widget.api,
                onOpenCase: () => _then(widget.onOpenPlace(q.place)),
              )
            : QueryReplySheet(query: q, api: widget.api),
      ),
    );
    if (done == true && mounted) {
      _track('query_answered', {'kind': fix ? 'fix' : 'reply'});
      setState(() => _queries = [..._queries.where((x) => x.id != q.id)]);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.tr(fix ? 'Saved' : 'Sent'))),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final me = _me;
    Widget body;
    final closed = _failed ? NoAccessView.ofAccount(context) : null;
    if (closed != null) {
      body = closed;
    } else if (_failed) {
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
            icon: Icons.refresh_rounded,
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
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            key: const ValueKey('my-research-empty'),
            padding: const EdgeInsets.symmetric(vertical: 32),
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
                const SizedBox(height: 16),
                FirstCaseButtons(
                  onAddPatient: widget.onAddPatient,
                  onOpenRegistries: widget.onOpenRegistries,
                ),
              ],
            ),
          ),
          // A study joined before the first case.
          if (me.studies.isNotEmpty) _studiesCard(context, me),
        ],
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
      child: widget.tools == null
          ? body
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [widget.tools!, const SizedBox(height: 12), body],
            ),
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
          number(
            'complete',
            '${me.completeCases}',
            context.tr('Minimum data reached'),
          ),
          number(
            'completeness',
            '${me.completenessPct}%',
            context.tr('Average filled'),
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
            if (i.first != null || i.cases.isNotEmpty)
              TextButton.icon(
                key: ValueKey('quality-fix-${i.type}'),
                onPressed: () => _fixIssue(i),
                style: TextButton.styleFrom(foregroundColor: c.accent),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: Text(context.tr('Fix')),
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
                        .replaceAll('{name}', context.nameInLine(q.askedBy!)),
                  researchCaseTitle(context, q.caseTitle, q.place),
                ].join(' · '),
                style: type.small.copyWith(color: c.muted),
              ),
              Wrap(
                spacing: 4,
                children: [
                  TextButton.icon(
                    key: ValueKey('query-fix-${q.id}'),
                    onPressed: () => _answer(q, fix: true),
                    style: TextButton.styleFrom(foregroundColor: c.accent),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: Text(context.tr('Fix')),
                  ),
                  TextButton.icon(
                    key: ValueKey('query-reply-${q.id}'),
                    onPressed: () => _answer(q, fix: false),
                    style: TextButton.styleFrom(foregroundColor: c.accent),
                    icon: const Icon(Icons.reply_rounded, size: 18),
                    label: Text(context.tr('Reply')),
                  ),
                  TextButton.icon(
                    key: ValueKey('query-open-${q.id}'),
                    onPressed: () => _then(widget.onOpenPlace(q.place)),
                    style: TextButton.styleFrom(foregroundColor: c.muted),
                    icon: const Icon(Icons.folder_open_outlined, size: 18),
                    label: Text(context.tr('Open case')),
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
        InkWell(
          key: ValueKey('my-study-${s.id}'),
          onTap: widget.onOpenStudy == null
              ? null
              : () => _then(widget.onOpenStudy!(s)),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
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
                    if (widget.onOpenStudy != null)
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: c.muted,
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
                  [
                    ?studyStatusText(context, s.status),
                    context
                        .tr('My cases: {n}')
                        .replaceAll('{n}', '${s.myCases}'),
                  ].join(' · '),
                  style: type.small.copyWith(fontSize: 12, color: c.muted),
                ),
              ],
            ),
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

/// "Add a patient" and "See the registries", for a doctor with no case yet.
class FirstCaseButtons extends StatelessWidget {
  const FirstCaseButtons({super.key, this.onAddPatient, this.onOpenRegistries});

  final VoidCallback? onAddPatient;
  final VoidCallback? onOpenRegistries;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onAddPatient != null)
          NLPrimaryButton(
            key: const ValueKey('first-case-add'),
            label: context.tr('Add a patient'),
            icon: Icons.person_add_alt_1_outlined,
            arrow: false,
            onPressed: onAddPatient,
          ),
        if (onAddPatient != null && onOpenRegistries != null)
          const SizedBox(height: 10),
        if (onOpenRegistries != null)
          NLSecondaryButton(
            key: const ValueKey('first-case-registries'),
            label: context.tr('See the registries'),
            icon: Icons.folder_open_outlined,
            onPressed: onOpenRegistries,
          ),
      ],
    ),
  );
}

/// Reply to a query.
class QueryReplySheet extends StatefulWidget {
  const QueryReplySheet({super.key, required this.query, required this.api});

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
    final sheet = SingleChildScrollView(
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
              icon: Icons.send_rounded,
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
    // A press outside the window does not lose what is typed.
    return ListenableBuilder(
      listenable: _text,
      builder: (context, child) => LeaveGuard(
        unsaved: _text.text.trim().isNotEmpty && !_sending,
        message: context.tr('What you wrote will be lost.'),
        child: child!,
      ),
      child: sheet,
    );
  }
}
