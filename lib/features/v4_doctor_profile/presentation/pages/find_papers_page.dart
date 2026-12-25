import 'dart:async';

import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/shared/widgets/ask_first.dart';
import 'package:egy_akin/app/shared/widgets/leave_guard.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../v4_research/data/research_api.dart' show isValidOrcid;
import '../../data/doctor_papers_api.dart';
import '../../data/doctor_papers_models.dart';
import '../widgets/paper_parts.dart';
import '../widgets/profile_parts.dart';
import '../widgets/profile_sections.dart';
import 'my_papers_page.dart';

/// "0000-0002-1825-0097" from an ORCID typed without dashes or pasted as a
/// link; other text comes back as it is, for the check to refuse.
String plainOrcid(String text) {
  final plain = text
      .trim()
      .toUpperCase()
      .replaceFirst(RegExp(r'^(HTTPS?://)?(WWW\.)?ORCID\.ORG/'), '')
      .replaceAll(RegExp(r'[\s-]'), '');
  return RegExp(r'^\d{15}[\dX]$').hasMatch(plain)
      ? [for (var i = 0; i < 16; i += 4) plain.substring(i, i + 4)].join('-')
      : text.trim();
}

/// Looks for my papers on PubMed by ORCID or by name. Names clash often, so
/// nothing is ticked at the start and only what I tick is added. Closes with
/// my whole list once something was added.
class FindPapersPage extends StatefulWidget {
  const FindPapersPage({
    super.key,
    required this.api,
    required this.mine,
    required this.onOpenUrl,
    this.saveOrcid,
  });

  final DoctorPapersApi api;
  final MyPapers mine;
  final ValueChanged<String> onOpenUrl;

  /// Keeps a new ORCID on my account: the search reads it from there. Null
  /// leaves only the ORCID already saved.
  final Future<void> Function(String orcid)? saveOrcid;

  @override
  State<FindPapersPage> createState() => _FindPapersPageState();
}

class _FindPapersPageState extends State<FindPapersPage> {
  /// From this width the search stays beside its results.
  static const _twoColumns = 860.0;

  final _form = GlobalKey<FormState>();
  late final _orcid = TextEditingController(text: widget.mine.search.orcid);
  late final _name = TextEditingController(text: widget.mine.search.name);
  late final _place = TextEditingController(
    text: widget.mine.search.affiliation,
  );
  late PaperSearchBy _by = _canUseOrcid
      ? widget.mine.search.by
      : PaperSearchBy.name;
  late String? _savedOrcid = widget.mine.search.orcid;

  PaperSearchResult? _result;
  final _ticked = <int>{};
  bool _searching = false;
  bool _adding = false;
  String? _error;

  bool get _canUseOrcid =>
      widget.saveOrcid != null || widget.mine.search.orcid != null;

  @override
  void dispose() {
    _orcid.dispose();
    _name.dispose();
    _place.dispose();
    super.dispose();
  }

  void _searchBy(PaperSearchBy by) {
    if (by == _by || _searching) return;
    setState(() {
      _by = by;
      _result = null;
      _ticked.clear();
      _error = null;
    });
  }

  Future<void> _search() async {
    if (_searching || _adding || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _searching = true;
      _result = null;
      _ticked.clear();
      _error = null;
    });
    try {
      if (_by == PaperSearchBy.orcid) await _keepOrcid();
      final result = await widget.api.search(
        PaperSearchTerms(by: _by, name: _name.text, affiliation: _place.text),
      );
      unawaited(
        AppAnalytics.track('papers_searched', {
          'type': _by.name,
          'filled_count': result.papers.length,
        }),
      );
      if (mounted) setState(() => _result = result);
    } catch (e) {
      if (mounted) setState(() => _error = papersErrorText(context, e));
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _keepOrcid() async {
    final orcid = plainOrcid(_orcid.text);
    final save = widget.saveOrcid;
    if (orcid == _savedOrcid || save == null) return;
    await save(orcid);
    _savedOrcid = orcid;
    if (mounted) _orcid.text = orcid;
  }

  Future<void> _add() async {
    if (_adding || _ticked.isEmpty) return;
    setState(() {
      _adding = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    try {
      final count = _ticked.length;
      final mine = await widget.api.confirm(_ticked.toList());
      unawaited(
        AppAnalytics.track('papers_added', {
          'type': 'pubmed',
          'filled_count': count,
        }),
      );
      if (mounted) navigator.pop(mine);
    } catch (e) {
      if (!mounted) return;
      setState(() => _adding = false);
      showProfileSnack(context, papersErrorText(context, e));
    }
  }

  Future<void> _addByHand() async {
    if (_ticked.isNotEmpty) {
      final leave = await askToLeave(context, message: context.tr(_notAdded));
      if (!leave || !mounted) return;
    }
    final navigator = Navigator.of(context);
    final mine = await showPaperSheet(
      context,
      api: widget.api,
      types: widget.mine.types,
    );
    if (mine != null && mounted) navigator.pop(mine);
  }

  @override
  Widget build(BuildContext context) => LeaveGuard(
    unsaved: _ticked.isNotEmpty,
    message: context.tr(_notAdded),
    child: _page(context),
  );

  static const _notAdded =
      'The papers you ticked are not in your list yet.';

  Widget _page(BuildContext context) {
    final page = NLPageScaffold(
      title: context.tr('Find my papers'),
      maxWidth: 760,
      desktopMaxWidth: ContentWidth.wide,
      child: LayoutBuilder(
        builder: (context, box) {
          final search = _searchCard(context);
          if (box.maxWidth < _twoColumns) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                search,
                const SizedBox(height: 16),
                ..._answer(context),
              ],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 400, child: search),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _answer(context),
                ),
              ),
            ],
          );
        },
      ),
    );
    if (_ticked.isEmpty) return page;
    return ColoredBox(
      color: context.nl.surface,
      child: Column(
        children: [
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: page,
            ),
          ),
          _addBar(context),
        ],
      ),
    );
  }

  Widget _addBar(BuildContext context) => Material(
    color: context.nl.surface,
    child: DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.nl.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: Align(
          alignment: context.isDesktopLayout
              ? AlignmentDirectional.centerStart
              : Alignment.center,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: context.isDesktopLayout ? 480 : 800,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.isDesktopLayout
                    ? NLDesktopPageHeader.gutter
                    : 20,
                vertical: 12,
              ),
              child: NLPrimaryButton(
                key: const ValueKey('papers-confirm'),
                label: context
                    .tr('Add to my papers ({count})')
                    .replaceAll('{count}', '${_ticked.length}'),
                icon: Icons.add_rounded,
                arrow: false,
                loading: _adding,
                onPressed: _add,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _searchCard(BuildContext context) => NLCard(
    padding: const EdgeInsets.all(16),
    child: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_canUseOrcid) ...[
            NLSegmented(
              key: const ValueKey('papers-search-by'),
              options: [context.tr('By ORCID'), context.tr('By name')],
              selected: _by.index,
              onSelect: (i) => _searchBy(PaperSearchBy.values[i]),
            ),
            const SizedBox(height: 16),
          ],
          if (_by == PaperSearchBy.orcid)
            ..._orcidFields(context)
          else
            ..._nameFields(context),
          const SizedBox(height: 16),
          ListenableBuilder(
            listenable: Listenable.merge([_orcid, _name]),
            builder: (context, _) => NLPrimaryButton(
              key: const ValueKey('papers-search'),
              label: context.tr('Search PubMed'),
              icon: Icons.search_rounded,
              loadingLabel: context.tr('Searching…'),
              arrow: false,
              loading: _searching,
              missing: [
                if (_by == PaperSearchBy.orcid && _orcid.text.trim().isEmpty)
                  'ORCID',
                if (_by == PaperSearchBy.name && _name.text.trim().isEmpty)
                  context.tr('Your name as it is on your papers'),
              ],
              onPressed: _search,
            ),
          ),
        ],
      ),
    ),
  );

  List<Widget> _orcidFields(BuildContext context) => [
    NLTextField(
      key: const ValueKey('papers-orcid'),
      label: 'ORCID',
      required: true,
      hint: '0000-0000-0000-0000',
      controller: _orcid,
      ltr: true,
      readOnly: widget.saveOrcid == null,
      textInputAction: TextInputAction.search,
      onFieldSubmitted: (_) => _search(),
      validator: (v) => isValidOrcid(plainOrcid(v ?? ''))
          ? null
          : context.tr('Check the ORCID iD (0000-0000-0000-0000).'),
    ),
    const SizedBox(height: 6),
    _hint(
      context,
      'Your own number from orcid.org. It is saved and shown with your papers.',
    ),
  ];

  List<Widget> _nameFields(BuildContext context) => [
    NLTextField(
      key: const ValueKey('papers-name'),
      label: context.tr('Your name as it is on your papers'),
      required: true,
      hint: 'Mona Fathy',
      controller: _name,
      ltr: true,
      inputFormatters: [LengthLimitingTextInputFormatter(150)],
      validator: (v) => _latinName(v ?? '')
          ? null
          : context.tr('Write your first and last name in English letters'),
    ),
    const SizedBox(height: 16),
    NLTextField(
      key: const ValueKey('papers-place'),
      label: context.tr('Country, city or hospital, in English'),
      controller: _place,
      ltr: true,
      textInputAction: TextInputAction.search,
      onFieldSubmitted: (_) => _search(),
      inputFormatters: [LengthLimitingTextInputFormatter(150)],
    ),
    const SizedBox(height: 6),
    _hint(context, 'Leave the place empty to search everywhere.'),
  ];

  static bool _latinName(String name) =>
      name.trim().split(RegExp(r'\s+')).length > 1 &&
      !RegExp(r'[\u0600-\u06FF]').hasMatch(name);

  Widget _hint(BuildContext context, String text) => Text(
    context.tr(text),
    style: context.nlType.small.copyWith(color: context.nl.muted),
  );

  List<Widget> _answer(BuildContext context) {
    final error = _error;
    final result = _result;
    if (_searching) {
      return [
        _hint(context, 'PubMed can take up to half a minute.'),
        const SizedBox(height: 12),
        const ProfileSkeleton(
          key: ValueKey('papers-searching'),
          heights: [72, 72, 72],
        ),
      ];
    }
    if (error != null) {
      return [
        NLNotice(
          key: const ValueKey('papers-search-problem'),
          icon: Icons.warning_amber_rounded,
          text: error,
        ),
        _byHandLink(context),
      ];
    }
    if (result == null) return const [];
    if (result.papers.isEmpty) {
      return [
        NLNotice(
          key: const ValueKey('papers-none-found'),
          kind: NLNoticeKind.info,
          text: context.tr(
            _by == PaperSearchBy.orcid
                ? 'PubMed has no papers under this ORCID. Try your name.'
                : 'PubMed has no papers for this name. Try another spelling, or leave the place empty.',
          ),
        ),
        _byHandLink(context),
      ];
    }
    return [
      NLNotice(
        kind: NLNoticeKind.warning,
        icon: Icons.fact_check_outlined,
        text: context.tr(
          'Tick only your own papers. Another doctor can have the same name.',
        ),
      ),
      if (result.more) ...[
        const SizedBox(height: 8),
        NLNotice(
          key: const ValueKey('papers-more'),
          kind: NLNoticeKind.info,
          text: context
              .tr(
                'Only the newest {count} are shown. Write your full name or a place to find the rest.',
              )
              .replaceAll('{count}', '${result.papers.length}'),
        ),
      ],
      const SizedBox(height: 12),
      NLCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: ProfileRows(
          rows: [
            for (final paper in result.papers)
              _FoundRow(
                key: ValueKey('found-${paper.pmid}'),
                paper: paper,
                ticked: _ticked.contains(paper.pmid),
                onTick: paper.added || _adding
                    ? null
                    : () => setState(
                        () => _ticked.remove(paper.pmid)
                            ? null
                            : _ticked.add(paper.pmid),
                      ),
                onOpen: widget.onOpenUrl,
              ),
          ],
        ),
      ),
      _byHandLink(context),
    ];
  }

  Widget _byHandLink(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: NLLink(
      key: const ValueKey('papers-by-hand'),
      label: context.tr('Not on PubMed? Add it by hand'),
      icon: Icons.add_rounded,
      onTap: _addByHand,
    ),
  );
}

/// One paper from PubMed with its tick box, and a button that opens it there
/// to check.
class _FoundRow extends StatelessWidget {
  const _FoundRow({
    super.key,
    required this.paper,
    required this.ticked,
    required this.onTick,
    required this.onOpen,
  });

  final FoundPaper paper;
  final bool ticked;
  final VoidCallback? onTick;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final url = paper.url;
    final muted = type.small.copyWith(color: c.muted);
    final place = paperPlace([paper.journal, paper.year?.toString()]);
    return Row(
      children: [
        Expanded(
          child: Semantics(
            checked: ticked || paper.added,
            enabled: onTick != null,
            child: InkWell(
              onTap: onTick,
              borderRadius: BorderRadius.circular(NewLookMetrics.radius),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NLCheckMark(
                      selected: ticked || paper.added,
                      enabled: !paper.added,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          NLOwnText(
                            paper.title,
                            style: type.label.copyWith(
                              color: paper.added ? c.muted : c.text,
                            ),
                          ),
                          if (place != null) NLOwnText(place, style: muted),
                          if (paper.authors != null)
                            NLOwnText(paper.authors!, style: muted),
                          if (paper.added)
                            Text(
                              context.tr('Already in your list'),
                              style: type.small.copyWith(color: c.success),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (url != null)
          ProfileIconAction(
            key: ValueKey('found-open-${paper.pmid}'),
            icon: Icons.open_in_new_rounded,
            label: context.tr('Open on PubMed'),
            onTap: () => onOpen(url),
          ),
      ],
    );
  }
}
