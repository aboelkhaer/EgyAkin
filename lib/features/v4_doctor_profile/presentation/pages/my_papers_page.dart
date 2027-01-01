import 'dart:async';

import 'package:egy_akin/app/network/page_reads.dart';
import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/app/shared/widgets/ask_first.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../../../v4_centers/presentation/widgets/choice_row.dart';
import '../../../v4_patient_api/patient_api_exception.dart';
import '../../data/doctor_papers_api.dart';
import '../../data/doctor_papers_models.dart';
import '../../data/doctor_profile_models.dart';
import '../sheets/paper_sheet.dart';
import '../widgets/paper_parts.dart';
import '../widgets/profile_parts.dart';
import '../widgets/profile_sections.dart';
import 'find_papers_page.dart';

/// Opens the form for a paper typed by hand; answers my whole list, or null
/// when nothing was saved.
Future<MyPapers?> showPaperSheet(
  BuildContext context, {
  required DoctorPapersApi api,
  required List<ProfileLabel> types,
  ProfilePaper? paper,
}) => showCentersSheet<MyPapers>(
  context,
  builder: (_) => NewLookTheme(
    child: PaperSheet(api: api, types: types, paper: paper),
  ),
);

/// The papers I added: find more on PubMed, type one by hand, edit or remove.
class MyPapersPage extends StatefulWidget {
  const MyPapersPage({
    super.key,
    required this.api,
    required this.onOpenUrl,
    this.saveOrcid,
  });

  final DoctorPapersApi api;
  final ValueChanged<String> onOpenUrl;

  /// See [FindPapersPage.saveOrcid].
  final Future<void> Function(String orcid)? saveOrcid;

  @override
  State<MyPapersPage> createState() => _MyPapersPageState();
}

class _MyPapersPageState extends State<MyPapersPage>
    with StopsPageReads<MyPapersPage> {
  MyPapers? _mine;
  Object? _error;

  /// The paper being removed.
  int? _removing;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    if (_error != null) setState(() => _error = null);
    try {
      final mine = await reading(widget.api.mine);
      if (mounted) setState(() => _mine = mine);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  void _show(MyPapers? saved) {
    if (saved == null || !mounted) return;
    setState(() => _mine = saved);
    final message = saved.message;
    if (message != null) showProfileSnack(context, message);
  }

  Future<void> _edit(MyPapers mine, [ProfilePaper? paper]) async => _show(
    await showPaperSheet(
      context,
      api: widget.api,
      types: mine.types,
      paper: paper,
    ),
  );

  Future<void> _find(MyPapers mine) async {
    final route = MaterialPageRoute<MyPapers>(
      builder: (_) => NewLookTheme(
        child: FindPapersPage(
          api: widget.api,
          mine: mine,
          onOpenUrl: widget.onOpenUrl,
          saveOrcid: widget.saveOrcid,
        ),
      ),
    );
    final address = WebAddress.of(ModalRoute.of(context));
    _show(await Navigator.of(context).push(WebAddress.tag(route, address)));
  }

  Future<void> _remove(ProfilePaper paper) async {
    final id = paper.id;
    if (id == null || _removing != null) return;
    final sure = await askToDelete(
      context,
      title: context.tr('Remove this paper?'),
      message: paper.title,
      yes: context.tr('Remove'),
    );
    if (!sure || !mounted) return;
    setState(() => _removing = id);
    try {
      final saved = await widget.api.delete(id);
      if (mounted) _show(saved);
    } catch (e) {
      if (mounted) showProfileSnack(context, papersErrorText(context, e));
    } finally {
      if (mounted) setState(() => _removing = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final mine = _mine;
    final error = _error;
    return NLPageScaffold(
      title: context.tr('My papers'),
      maxWidth: 760,
      desktopMaxWidth: ContentWidth.wide,
      child: mine != null
          ? _body(context, mine)
          : error == null
          ? const ProfileSkeleton(
              key: ValueKey('papers-loading'),
              heights: [96, 72, 72, 72],
            )
          : ProfileLoadProblem(
              offline:
                  error is PatientApiException &&
                  error.failure == PatientApiFailure.offline,
              onRetry: _load,
            ),
    );
  }

  Widget _body(BuildContext context, MyPapers mine) {
    final c = context.nl;
    final type = context.nlType;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.tr(
            'Your papers show on your profile. Nothing is added until you confirm it.',
          ),
          style: type.body.copyWith(color: c.text),
        ),
        const SizedBox(height: 16),
        if (mine.isFull)
          NLNotice(
            key: const ValueKey('papers-full'),
            kind: NLNoticeKind.info,
            text: context
                .tr('Your list is full ({max} papers). Remove one to add more.')
                .replaceAll('{max}', '${mine.max}'),
          )
        else
          _buttons(context, mine),
        const SizedBox(height: 16),
        if (mine.papers.isEmpty)
          Padding(
            key: const ValueKey('papers-empty'),
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Column(
              children: [
                Icon(Icons.article_outlined, size: 40, color: c.muted),
                const SizedBox(height: 12),
                Text(
                  context.tr('No papers yet'),
                  style: type.label.copyWith(color: c.text),
                ),
                const SizedBox(height: 4),
                Text(
                  context.tr(
                    'Add a thesis or a poster by hand; PubMed does not have them.',
                  ),
                  textAlign: TextAlign.center,
                  style: type.small.copyWith(color: c.muted),
                ),
              ],
            ),
          )
        else
          NLCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: ProfileRows(
              rows: [
                for (final paper in mine.papers) _row(context, mine, paper),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buttons(BuildContext context, MyPapers mine) {
    final find = NLPrimaryButton(
      key: const ValueKey('papers-find'),
      label: context.tr('Find my papers on PubMed'),
      icon: Icons.search_rounded,
      arrow: false,
      fontSize: 16,
      height: 52,
      onPressed: () => _find(mine),
    );
    final add = NLSecondaryButton(
      key: const ValueKey('papers-add'),
      label: context.tr('Add by hand'),
      icon: Icons.add_rounded,
      onPressed: () => _edit(mine),
    );
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth < 520
          ? Column(children: [find, const SizedBox(height: 8), add])
          : Align(
              alignment: AlignmentDirectional.centerStart,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Row(
                  children: [
                    Expanded(flex: 3, child: find),
                    const SizedBox(width: 12),
                    Expanded(flex: 2, child: add),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _row(BuildContext context, MyPapers mine, ProfilePaper paper) {
    final url = paper.url;
    return ProfileRow(
      key: ValueKey('paper-${paper.id}'),
      title: paper.title,
      lines: paperLines(context, paper),
      onTap: paper.canEdit
          ? () => _edit(mine, paper)
          : url == null
          ? null
          : () => widget.onOpenUrl(url),
      trailing: paper.canEdit
          ? Icon(Icons.edit_outlined, size: 18, color: context.nl.muted)
          : _removing == paper.id
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : ProfileIconAction(
              key: ValueKey('paper-remove-${paper.id}'),
              icon: Icons.delete_outline_rounded,
              label: context.tr('Remove'),
              onTap: () => unawaited(_remove(paper)),
            ),
    );
  }
}
