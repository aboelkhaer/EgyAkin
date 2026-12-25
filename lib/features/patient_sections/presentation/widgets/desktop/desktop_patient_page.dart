import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_actions.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_patients_table.dart';

/// Builds the editor of one section for the centre pane.
typedef DesktopSectionEditorBuilder =
    Widget Function(SectionModel section, String subtitle);

/// Desktop patient page: header card, the sections list, the selected
/// section edited in place, and kidney function plus discussion cards.
///
/// Every action comes from the phone screen through the callbacks, and
/// [footer] carries the same delete / final submit / report rules as the
/// phone footer.
class DesktopPatientPage extends StatefulWidget {
  const DesktopPatientPage({
    super.key,
    required this.response,
    required this.patientId,
    required this.patientName,
    required this.savedLabel,
    required this.canConsult,
    required this.footer,
    required this.isDownloadingReport,
    required this.onBack,
    required this.onAskDoctor,
    required this.onAskAi,
    required this.onCaseChat,
    required this.onBookmark,
    required this.sectionEditor,
    required this.discussion,
  });

  final GetPatientSectionsModelResponse response;
  final String patientId;
  final String patientName;
  final String? savedLabel;
  final bool canConsult;

  /// `null` when the phone screen shows no footer (no delete or submit).
  final FooterButtons? footer;
  final bool isDownloadingReport;
  final VoidCallback onBack;
  final VoidCallback onAskDoctor;
  final VoidCallback onAskAi;
  final VoidCallback onCaseChat;
  final VoidCallback onBookmark;
  final DesktopSectionEditorBuilder sectionEditor;
  final Widget discussion;

  /// From this content width the kidney and discussion cards get their own
  /// column; below it they sit under the sections list.
  static const double threeColumnWidth = 1180;

  @override
  State<DesktopPatientPage> createState() => _DesktopPatientPageState();
}

class _DesktopPatientPageState extends State<DesktopPatientPage> {
  int? _selectedId;

  List<SectionModel> get _sections => widget.response.data ?? const [];

  /// The picked section, else the first pending one, else the first.
  SectionModel? get _selected {
    final sections = _sections;
    if (sections.isEmpty) return null;
    for (final s in sections) {
      if (s.sectionId == _selectedId) return s;
    }
    return sections.firstWhere(
      (s) => s.sectionStatus != true,
      orElse: () => sections.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final sections = _sections;
    final selected = _selected;
    final done = sections.where((s) => s.sectionStatus == true).length;

    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= DesktopPatientPage.threeColumnWidth;
        final sectionsCard = _SectionsCard(
          sections: sections,
          done: done,
          selectedId: selected?.sectionId,
          onPick: (s) => setState(() => _selectedId = s.sectionId),
        );
        final sideCards = <Widget>[
          if (_KidneyFunctionCard.hasData(widget.response))
            _KidneyFunctionCard(response: widget.response),
          widget.discussion,
        ];

        Widget column(List<Widget> children) => ListView.separated(
          padding: EdgeInsets.zero,
          itemCount: children.length,
          separatorBuilder: (_, __) => const SizedBox(height: AppSpace.lg),
          itemBuilder: (_, i) => children[i],
        );

        final editor = selected == null
            ? const SizedBox.shrink()
            : KeyedSubtree(
                key: ValueKey('section-${selected.sectionId}'),
                child: widget.sectionEditor(
                  selected,
                  '${context.tr(AppStrings.sectionLabel)} '
                  '${sections.indexOf(selected) + 1} '
                  '${context.tr(AppStrings.of)} ${sections.length} · '
                  '${context.tr(selected.sectionStatus == true ? AppStrings.completed : AppStrings.pending)}',
                ),
              );

        return Align(
          alignment: AlignmentDirectional.topStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: ContentWidth.dashboard),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 20, 28, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Breadcrumb(name: widget.patientName, onBack: widget.onBack),
                  const SizedBox(height: AppSpace.md),
                  _PatientHeader(
                    page: widget,
                    done: done,
                    total: sections.length,
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 280,
                          child: column([
                            sectionsCard,
                            if (!wide) ...sideCards,
                          ]),
                        ),
                        const SizedBox(width: AppSpace.xl),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(
                              color: t.surface,
                              borderRadius: BorderRadius.circular(
                                AppRadius.card,
                              ),
                              border: Border.all(color: t.border),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: sections.isEmpty
                                ? Padding(
                                    padding: const EdgeInsets.all(AppSpace.xl),
                                    child: AppEmptyState(
                                      message: context.tr(
                                        AppStrings.noDataAvailable,
                                      ),
                                    ),
                                  )
                                : editor,
                          ),
                        ),
                        if (wide) ...[
                          const SizedBox(width: AppSpace.xl),
                          SizedBox(width: 300, child: column(sideCards)),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Breadcrumb extends StatelessWidget {
  const _Breadcrumb({required this.name, required this.onBack});

  final String name;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final muted = AppText.secondary.copyWith(color: t.muted);
    return Row(
      children: [
        AppLink(label: context.tr(AppStrings.patients), onTap: onBack),
        Text('  /  ', style: muted),
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: muted,
          ),
        ),
      ],
    );
  }
}

String _initials(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '#';
  final first = parts.first.characters.first;
  final last = parts.length > 1 ? parts.last.characters.first : '';
  return (first + last).toUpperCase();
}

class _PatientHeader extends StatelessWidget {
  const _PatientHeader({
    required this.page,
    required this.done,
    required this.total,
  });

  final DesktopPatientPage page;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final submitted = page.response.submitStatus == true;
    final meta = [
      '#${page.patientId}',
      if (page.savedLabel != null)
        '${context.tr(AppStrings.saved)} ${page.savedLabel}',
    ].join(' · ');

    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Wrap(
        spacing: AppSpace.lg,
        runSpacing: AppSpace.md,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: t.primarySoft,
                child: Text(
                  _initials(page.patientName),
                  style: AppText.cardTitle.copyWith(
                    color: t.primaryText,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.lg),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 10,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          page.patientName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.pageTitle.copyWith(color: t.ink),
                        ),
                        submitted
                            ? AppStatusPill.submitted(
                                label: context.tr(AppStrings.submittedLabel),
                              )
                            : AppStatusPill.draft(
                                label:
                                    '${context.tr(AppStrings.draftLabel)} · '
                                    '$done ${context.tr(AppStrings.of)} $total',
                              ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      meta,
                      style: AppText.secondary.copyWith(color: t.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          _HeaderActions(page: page),
        ],
      ),
    );
  }
}

class _HeaderActions extends StatelessWidget {
  const _HeaderActions({required this.page});

  final DesktopPatientPage page;

  @override
  Widget build(BuildContext context) {
    final footer = page.footer;
    final marked = page.response.isMarked ?? false;
    final showDelete = footer != null && !footer.hideDelete;

    Widget? primary;
    if (footer != null) {
      if (footer.finalSubmit) {
        primary = AppButton(
          label: context.tr(AppStrings.requestReport),
          icon: Icons.picture_as_pdf_outlined,
          isLoading: page.isDownloadingReport,
          onPressed: footer.reportDisabled ? null : footer.onReportTap,
        );
      } else {
        primary = AppButton(
          label: context.tr(AppStrings.finalSubmit),
          icon: Icons.check_rounded,
          onPressed: footer.submitDisabled
              ? null
              : () => footer.onFinalSubmitTap(context),
        );
      }
    } else if (page.isDownloadingReport) {
      primary = AppButton(
        label: context.tr(AppStrings.requestReport),
        icon: Icons.description_outlined,
        isLoading: true,
        onPressed: null,
      );
    }

    return Wrap(
      spacing: AppSpace.sm,
      runSpacing: AppSpace.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (page.canConsult) ...[
          AppButton.secondary(
            label: context.tr(AppStrings.askADoctor),
            icon: Icons.forum_outlined,
            onPressed: page.onAskDoctor,
          ),
          AppButton.secondary(
            label: context.tr(AppStrings.askAi),
            icon: Icons.auto_awesome_outlined,
            onPressed: page.onAskAi,
          ),
        ],
        AppButton.secondary(
          label: context.tr(AppStrings.caseChat),
          icon: Icons.chat_bubble_outline_rounded,
          onPressed: page.onCaseChat,
        ),
        AppIconButton(
          icon: marked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          tooltip: context.tr(
            marked ? AppStrings.unmarkPatient : AppStrings.markPatient,
          ),
          onPressed: page.onBookmark,
        ),
        if (showDelete) _MoreMenu(footer: footer),
        if (primary != null) primary,
      ],
    );
  }
}

class _MoreMenu extends StatelessWidget {
  const _MoreMenu({required this.footer});

  final FooterButtons footer;

  Future<void> _open(BuildContext context) async {
    final t = context.tokens;
    final box = context.findRenderObject()! as RenderBox;
    final overlay =
        Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
    final topLeft = box.localToGlobal(
      Offset(0, box.size.height + 4),
      ancestor: overlay,
    );
    final picked = await showMenu<String>(
      context: context,
      color: t.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        side: BorderSide(color: t.border),
      ),
      position: RelativeRect.fromRect(
        topLeft & box.size,
        Offset.zero & overlay.size,
      ),
      items: [
        PopupMenuItem<String>(
          value: 'delete',
          enabled: !footer.deleteDisabled,
          child: Row(
            children: [
              Icon(Icons.delete_outline_rounded, size: 18, color: t.danger),
              const SizedBox(width: AppSpace.sm),
              Text(
                context.tr(AppStrings.delete),
                style: AppText.table.copyWith(color: t.danger),
              ),
            ],
          ),
        ),
      ],
    );
    if (picked == 'delete' && context.mounted) {
      await footer.onDeleteTap(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) => AppIconButton(
        icon: Icons.more_horiz_rounded,
        tooltip: context.tr(AppStrings.moreActions),
        onPressed: () => _open(context),
      ),
    );
  }
}

class _SectionsCard extends StatelessWidget {
  const _SectionsCard({
    required this.sections,
    required this.done,
    required this.selectedId,
    required this.onPick,
  });

  final List<SectionModel> sections;
  final int done;
  final int? selectedId;
  final ValueChanged<SectionModel> onPick;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final total = sections.length;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.tr(AppStrings.sections),
                        style: AppText.secondary.copyWith(
                          color: t.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      '$done ${context.tr(AppStrings.of)} $total '
                      '${context.tr(AppStrings.doneLower)}',
                      style: AppText.secondary.copyWith(color: t.muted),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: LinearProgressIndicator(
                    value: total == 0 ? 0 : done / total,
                    minHeight: 6,
                    backgroundColor: t.primarySoft,
                    color: t.primary,
                  ),
                ),
              ],
            ),
          ),
          for (final section in sections)
            _SectionTile(
              number: sections.indexOf(section) + 1,
              section: section,
              selected: section.sectionId == selectedId,
              onTap: () => onPick(section),
            ),
        ],
      ),
    );
  }
}

class _SectionTile extends StatelessWidget {
  const _SectionTile({
    required this.number,
    required this.section,
    required this.selected,
    required this.onTap,
  });

  final int number;
  final SectionModel section;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final completed = section.sectionStatus == true;
    final when = desktopTimeAgo(context, section.updatedAt?.toString());
    final sub = completed
        ? [
            context.tr(AppStrings.completed),
            if (when.isNotEmpty) when,
          ].join(' · ')
        : context.tr(AppStrings.pending);

    return Material(
      color: selected ? t.primarySoft : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.control),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.control),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: completed ? t.successSoft : t.warningSoft,
                ),
                child: completed
                    ? Icon(Icons.check_rounded, size: 16, color: t.successText)
                    : Text(
                        '$number',
                        style: AppText.caption.copyWith(
                          color: t.warningText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      section.sectionName ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.table.copyWith(
                        color: selected ? t.primaryText : t.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      sub,
                      style: AppText.caption.copyWith(
                        color: completed ? t.successText : t.warningText,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KidneyFunctionCard extends StatelessWidget {
  const _KidneyFunctionCard({required this.response});

  final GetPatientSectionsModelResponse response;

  static bool _hasBmi(GetPatientSectionsModelResponse r) =>
      r.bmi != null && r.bmi != 0;

  static bool hasData(GetPatientSectionsModelResponse r) =>
      r.gfr != null || _hasBmi(r);

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final gfr = response.gfr;
    final head = AppText.caption.copyWith(color: t.muted);
    final rows = <(String, EquationModel?)>[
      (context.tr(AppStrings.ckdEpiShort), gfr?.ckd),
      (context.tr(AppStrings.sobhEquation), gfr?.sobh),
      (
        '${context.tr(AppStrings.mdrdShort)}\n'
            '${context.tr('Older formula, for comparison')}',
        gfr?.mdrd,
      ),
    ];

    Widget value(String? raw, {bool current = false}) {
      final text = raw?.trim() ?? '';
      final n = num.tryParse(text);
      if (text.isEmpty || text == 'null') {
        return Text('–', style: AppText.secondary.copyWith(color: t.muted));
      }
      return Text(
        n == null ? text : n.round().toString(),
        style: AppText.secondary.copyWith(
          color: current && n != null ? egfrColor(t, n) : t.ink,
          fontWeight: current ? FontWeight.w700 : FontWeight.w400,
        ),
      );
    }

    return AppCard(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  context.tr(AppStrings.kidneyFunction),
                  style: AppText.cardTitle.copyWith(fontSize: 16, color: t.ink),
                ),
              ),
              if (gfr != null)
                Text(context.tr(AppStrings.egfrUnit), style: head),
            ],
          ),
          if (gfr != null) ...[
            const SizedBox(height: AppSpace.md),
            Table(
              columnWidths: const {
                0: FlexColumnWidth(1.3),
                1: FlexColumnWidth(),
                2: FlexColumnWidth(),
                3: FlexColumnWidth(),
              },
              children: [
                TableRow(
                  children: [
                    const SizedBox.shrink(),
                    Text(context.tr(AppStrings.currentLabel), style: head),
                    Text(context.tr(AppStrings.basalLabel), style: head),
                    Text(context.tr(AppStrings.dischargeLabel), style: head),
                  ],
                ),
                for (final (name, eq) in rows)
                  TableRow(
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          name,
                          style: AppText.secondary.copyWith(
                            color: t.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: value(eq?.currentGFR?.value, current: true),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: value(eq?.basalCreatinine?.value),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: value(eq?.creatinineOnDischarge?.value),
                      ),
                    ],
                  ),
              ],
            ),
          ],
          if (_hasBmi(response)) ...[
            const SizedBox(height: AppSpace.md),
            Divider(height: 1, color: t.divider),
            const SizedBox(height: AppSpace.md),
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr(AppStrings.bmiUpper),
                    style: AppText.secondary.copyWith(color: t.ink),
                  ),
                ),
                Text(
                  response.bmi!.toStringAsFixed(1),
                  style: AppText.secondary.copyWith(
                    color: t.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if ((response.bmiCategory ?? '').trim().isNotEmpty) ...[
                  const SizedBox(width: AppSpace.sm),
                  AppStatusPill(
                    label: response.bmiCategory!.trim(),
                    tone: AppStatusTone.warning,
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
