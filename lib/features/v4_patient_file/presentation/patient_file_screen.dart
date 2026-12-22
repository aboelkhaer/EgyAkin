import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_ai_entry/presentation/add_data_sheet.dart' show AddDataOption;
import '../domain/patient_overview.dart';
import '../domain/patient_summary.dart';
import 'attention_cubit.dart';
import 'patient_file_actions.dart';
import 'patient_file_cubit.dart';
import 'widgets/attention_card.dart';
import 'widgets/overview_cards.dart';
import 'widgets/patient_file_header.dart';
import 'widgets/summary_cards.dart';

/// Another tab of the file (Data, Labs & trends, Discussion), added by the
/// packages that build it.
class PatientFileTab {
  const PatientFileTab({
    required this.key,
    required this.label,
    required this.builder,
  });

  /// Analytics value, e.g. `data`.
  final String key;
  final String label;
  final WidgetBuilder builder;
}

/// The v4 patient file: header, summary bar and Overview (specs 2.4, 2.5).
/// Needs a [PatientFileCubit] above it. Reached only when the server's
/// `patient_api_version` is 4 (P2-F1); v3 keeps today's patient screens.
class PatientFileScreen extends StatefulWidget {
  const PatientFileScreen({
    super.key,
    required this.onReview,
    required this.onFillMissing,
    required this.onOpenEpisode,
    this.onFollowUp,
    this.onManageRegistries,
    this.onAddStudy,
    this.onAddConsentPhoto,
    this.initialTab,
    this.onTab,
    this.notice,
    this.tabs = const [],
    this.episodeTabKey,
    this.onOpenToDo,
    this.onCalculators,
    this.onAllLabs,
    this.suggestions,
    this.onOpenDiscussion,
    this.onAddData,
    this.onAddDataWith,
    this.offerAddData = false,
    this.labsTabKey,
    this.studies,
    this.actions,
    this.attention,
    this.attentionActions,
  });

  /// Alerts, values to check and missing answers for the overview's first
  /// card. Without it the card shows what the overview and summary know.
  final AttentionCubit? attention;
  final AttentionActions Function(PatientOverview overview)? attentionActions;

  /// Ask a doctor, Ask AI, case chat, mark and delete; null hides them.
  final PatientFileActions Function(PatientOverview overview)? actions;

  /// The Studies tile (P5-F3) under Care team; null hides it.
  final Widget? Function(PatientOverview overview)? studies;

  /// The Labs & trends tab. When it is in [tabs], Trends "All labs"
  /// switches to it instead of calling [onAllLabs].
  final String? labsTabKey;

  /// Opens a `/summary` to-do row (its section in the Data tab).
  final ValueChanged<SummaryToDo>? onOpenToDo;

  /// Kidney function "Calculators" link (4.12); null hides it.
  final VoidCallback? onCalculators;

  /// Trends "All labs" (Labs & trends tab); null hides it.
  final VoidCallback? onAllLabs;

  /// Registry suggestions with Accept / Dismiss (P3); replaces the plain
  /// suggestion lines when set.
  final Widget? suggestions;

  /// Opens the clinical discussion. When set, its card also shows with no
  /// comment yet, so the first one can be written.
  final VoidCallback? onOpenDiscussion;

  /// Opens the Add data (AI) sheet. Null, or the server's
  /// `features.ai_entry` false, hides the banner.
  final VoidCallback? onAddData;

  /// Add data (spec 4.1) from the footer (null: the sheet's menu) and the
  /// completeness quick buttons. Shown with `features.ai_entry` to editors.
  final ValueChanged<AddDataOption?>? onAddDataWith;

  /// The file was just created: offer Add data once (G28).
  final bool offerAddData;

  /// The tab that shows episodes' answers (`data`). When set, opening an
  /// episode, "Fill missing" and follow-up switch to it before calling
  /// their callbacks.
  final String? episodeTabKey;

  final ValueChanged<PatientEpisode> onReview;
  final ValueChanged<PatientEpisode> onFillMissing;
  final ValueChanged<String> onOpenEpisode;
  final VoidCallback? onFollowUp;
  final VoidCallback? onManageRegistries;

  /// Opens the study / thesis tag sheet (P2-F8). Null hides the action.
  final ValueChanged<PatientOverview>? onAddStudy;

  /// Uploads the signed consent photo. Null hides the action.
  final ValueChanged<PatientOverview>? onAddConsentPhoto;

  /// Shown under the header on every tab, e.g. the data assistant banner.
  final Widget? notice;
  final List<PatientFileTab> tabs;

  /// The tab to start on, by its key; null is the overview.
  final String? initialTab;

  /// The doctor chose a tab; null is the overview.
  final ValueChanged<String?>? onTab;

  static const wideWidth = 900.0;

  @override
  State<PatientFileScreen> createState() => _PatientFileScreenState();
}

class _PatientFileScreenState extends State<PatientFileScreen> {
  int _tab = 0;

  /// Waits for its tab: the labs and report tabs come with the file.
  late String? _wantedTab = widget.initialTab;

  @override
  void initState() {
    super.initState();
    _openWantedTab();
  }

  void _openWantedTab() {
    final key = _wantedTab;
    if (key == null) return;
    final i = widget.tabs.indexWhere((t) => t.key == key);
    if (i < 0) return;
    _tab = i + 1;
    _wantedTab = null;
  }

  @override
  void didUpdateWidget(PatientFileScreen old) {
    super.didUpdateWidget(old);
    _openWantedTab();
    // A tab went away (its feature was turned off): back to Overview.
    if (_tab > widget.tabs.length) _tab = 0;
  }

  bool _tracked = false;

  /// Desktop: the header's name is scrolled away, so the top bar shows it.
  bool _scrolled = false;

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    final scrolled = n.metrics.pixels > 48;
    if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
    return false;
  }

  bool _addDataDismissed = false;

  void _trackOpened(PatientOverview o) {
    if (_tracked) return;
    _tracked = true;
    unawaited(
      AppAnalytics.track('patient_file_opened', {'is_owner': o.isOwner}),
    );
  }

  void _showEpisodeTab() {
    final key = widget.episodeTabKey;
    if (key == null) return;
    final i = widget.tabs.indexWhere((t) => t.key == key);
    if (i >= 0) _selectTab(i + 1);
  }

  void _openEpisode(String id) {
    _showEpisodeTab();
    widget.onOpenEpisode(id);
  }

  void _fillMissing(PatientEpisode e) {
    _showEpisodeTab();
    widget.onFillMissing(e);
  }

  void _openToDo(SummaryToDo t) {
    _showEpisodeTab();
    widget.onOpenToDo?.call(t);
  }

  /// Trends "All labs": the Labs & trends tab when there is one.
  VoidCallback? get _allLabs {
    final key = widget.labsTabKey;
    final i = key == null ? -1 : widget.tabs.indexWhere((t) => t.key == key);
    if (i >= 0) return () => _selectTab(i + 1);
    return widget.onAllLabs;
  }

  void _followUp() {
    _showEpisodeTab();
    widget.onFollowUp?.call();
  }

  void _selectTab(int i) {
    if (i == _tab) return;
    _wantedTab = null;
    setState(() => _tab = i);
    widget.onTab?.call(i == 0 ? null : widget.tabs[i - 1].key);
    unawaited(
      AppAnalytics.track('patient_tab_opened', {
        'tab': i == 0 ? 'overview' : widget.tabs[i - 1].key,
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        bottom: false,
        child: BlocConsumer<PatientFileCubit, PatientFileState>(
          listener: (context, state) {
            if (state is PatientFileReady) _trackOpened(state.overview);
          },
          builder: (context, state) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _TopBar(
                review: state is PatientFileReady && state.overview.canEdit
                    ? state.overview.mainEpisode
                    : null,
                onReview: widget.onReview,
                onAddData: state is PatientFileReady
                    ? _addDataFor(state.overview)
                    : null,
                actions: state is PatientFileReady
                    ? widget.actions?.call(state.overview)
                    : null,
                title: _scrolled && state is PatientFileReady
                    ? PatientFileHeader.nameOf(context, state.overview)
                    : null,
              ),
              Expanded(
                child: switch (state) {
                  PatientFileLoading() => const _Skeleton(
                    key: ValueKey('patient-file-skeleton'),
                  ),
                  PatientFileFailed() => _Problem(
                    onRetry: () => context.read<PatientFileCubit>().load(),
                  ),
                  PatientFileReady(
                    :final overview,
                    :final journey,
                    :final summary,
                  ) =>
                    _body(context, overview, journey, summary),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  ValueChanged<AddDataOption?>? _addDataFor(PatientOverview o) =>
      o.aiEntry && o.canEdit ? widget.onAddDataWith : null;

  Widget _body(
    BuildContext context,
    PatientOverview o,
    List<JourneyItem> journey,
    PatientSummary? summary,
  ) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final labels = [
      context.tr('Overview'),
      for (final t in widget.tabs) t.label,
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= PatientFileScreen.wideWidth;
        final main = o.mainEpisode;
        final actions = widget.actions?.call(o);
        final top = <Widget>[
          PatientFileHeader(overview: o),
          if (actions != null && actions.hasButtons) ...[
            const SizedBox(height: 12),
            PatientFileActionsRow(actions: actions),
          ],
          if (widget.notice != null) ...[
            const SizedBox(height: 12),
            widget.notice!,
          ],
          if (widget.offerAddData &&
              !_addDataDismissed &&
              o.aiEntry &&
              o.canEdit &&
              widget.onAddData != null) ...[
            const SizedBox(height: 12),
            AddDataBanner(
              onAddData: () {
                setState(() => _addDataDismissed = true);
                widget.onAddData!();
              },
              onDismiss: () => setState(() => _addDataDismissed = true),
            ),
          ],
        ];
        final tabs = labels.length > 1
            ? NLTabs(labels: labels, selected: _tab, onSelect: _selectTab)
            : null;
        final content = _tab == 0
            ? _Overview(
                overview: o,
                journey: journey,
                summary: summary,
                openToDo: _openToDo,
                wide: wide,
                screen: widget,
                openEpisode: _openEpisode,
                fillMissingOf: _fillMissing,
                followUp: _followUp,
                allLabs: _allLabs,
              )
            : widget.tabs[_tab - 1].builder(context);

        // Desktop: the file uses the page from the start edge, like the
        // other desktop pages; the phone keeps it centred.
        Widget page(List<Widget> children) => Align(
          alignment: wide
              ? AlignmentDirectional.topStart
              : AlignmentDirectional.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: wide ? ContentWidth.dashboard : 1200,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: children,
            ),
          ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => context.read<PatientFileCubit>().load(),
                child: wide
                    // Desktop: the tabs stay on screen while the file scrolls
                    // (the name is in the top bar).
                    ? NotificationListener<ScrollNotification>(
                        onNotification: _onScroll,
                        child: CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          slivers: [
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(
                                NLDesktopPageHeader.gutter,
                                16,
                                NLDesktopPageHeader.gutter,
                                8,
                              ),
                              sliver: SliverToBoxAdapter(child: page(top)),
                            ),
                            if (tabs != null)
                              PinnedHeaderSliver(
                                child: ColoredBox(
                                  color: context.nl.background,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: NLDesktopPageHeader.gutter,
                                    ),
                                    child: page([tabs]),
                                  ),
                                ),
                              ),
                            SliverPadding(
                              padding: const EdgeInsets.fromLTRB(
                                NLDesktopPageHeader.gutter,
                                16,
                                NLDesktopPageHeader.gutter,
                                24,
                              ),
                              sliver: SliverToBoxAdapter(
                                child: page([content]),
                              ),
                            ),
                          ],
                        ),
                      )
                    : SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                        child: page([
                          ...top,
                          if (tabs != null) ...[
                            const SizedBox(height: 16),
                            tabs,
                          ],
                          const SizedBox(height: 16),
                          content,
                        ]),
                      ),
              ),
            ),
            if (!wide && o.canEdit && main != null && main.isOpen && _tab == 0)
              Container(
                padding: EdgeInsets.fromLTRB(16, 10, 16, 10 + bottom),
                decoration: BoxDecoration(
                  color: context.nl.surface,
                  border: Border(top: BorderSide(color: context.nl.hairline)),
                ),
                child: Row(
                  children: [
                    if (_addDataFor(o) case final add?) ...[
                      Expanded(
                        child: NLSecondaryButton(
                          key: const ValueKey('patient-file-add-data'),
                          label: context.tr('Add data'),
                          onPressed: () => add(null),
                        ),
                      ),
                      const SizedBox(width: 12),
                    ],
                    Expanded(
                      flex: 2,
                      child: NLPrimaryButton(
                        key: const ValueKey('patient-file-review'),
                        label: context
                            .tr('Review {episode}')
                            .replaceAll('{episode}', main.name),
                        onPressed: () => widget.onReview(main),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({
    required this.overview,
    required this.journey,
    required this.summary,
    required this.openToDo,
    required this.wide,
    required this.screen,
    required this.openEpisode,
    required this.fillMissingOf,
    required this.followUp,
    this.allLabs,
  });

  final VoidCallback? allLabs;
  final PatientOverview overview;
  final List<JourneyItem> journey;
  final PatientSummary? summary;
  final ValueChanged<SummaryToDo> openToDo;
  final bool wide;
  final PatientFileScreen screen;
  final ValueChanged<String> openEpisode;
  final ValueChanged<PatientEpisode> fillMissingOf;
  final VoidCallback followUp;

  @override
  Widget build(BuildContext context) {
    final cubit = screen.attention;
    if (cubit == null) return _cards(context, const AttentionState());
    return BlocBuilder<AttentionCubit, AttentionState>(
      bloc: cubit,
      builder: _cards,
    );
  }

  Widget _cards(BuildContext context, AttentionState attention) {
    final o = overview;
    final main = o.mainEpisode;
    void fillMissing() {
      if (main != null) fillMissingOf(main);
    }

    final sum = summary;
    final todo = sum?.todo ?? const <SummaryToDo>[];
    final left = <Widget>[
      if (main != null && main.isOpen && main.completeness != null)
        CompletenessCard(
          episode: main,
          onFillMissing: fillMissing,
          onQuickAdd: o.aiEntry && o.canEdit ? screen.onAddDataWith : null,
          missingElsewhere: AttentionCard.showsMissing(o, attention, todo),
        ),
      RegistriesCard(
        episodes: o.episodes,
        onOpenEpisode: (e) => openEpisode(e.id),
        onManage: screen.onManageRegistries,
      ),
      if (journey.isNotEmpty)
        JourneyCard(items: journey, onOpenEpisode: openEpisode),
    ];
    final right = <Widget>[
      if (sum != null && sum.hasKidneyFunction)
        KidneyFunctionCard(summary: sum, onCalculators: screen.onCalculators),
      if (sum != null && sum.hasTrends)
        TrendsCard(trends: sum.trends, onAllLabs: allLabs),
      if ((sum?.hasDiscussion ?? false) || screen.onOpenDiscussion != null)
        DiscussionCard(
          discussion: sum?.discussion ?? const DiscussionPreview(count: 0),
          onOpen: screen.onOpenDiscussion,
        ),
      if (CareTeamCard.hasItems(o) ||
          screen.onAddStudy != null ||
          (screen.onAddConsentPhoto != null && o.canEdit))
        CareTeamCard(
          overview: o,
          onAddStudy: screen.onAddStudy == null || !o.canEdit
              ? null
              : () => screen.onAddStudy!(o),
          onAddConsentPhoto: screen.onAddConsentPhoto == null || !o.canEdit
              ? null
              : () => screen.onAddConsentPhoto!(o),
        ),
      ?screen.studies?.call(o),
    ];

    Widget column(List<Widget> cards) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final card in cards) ...[card, const SizedBox(height: 12)],
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (AttentionCard.hasItems(o, attention, todo)) ...[
          AttentionCard(
            overview: o,
            state: attention,
            wide: wide,
            actions:
                screen.attentionActions?.call(o) ?? const AttentionActions(),
            onFollowUp: screen.onFollowUp == null ? fillMissing : followUp,
            onFillMissing: fillMissing,
            toDo: todo,
            onOpenToDo: screen.onOpenToDo == null ? null : openToDo,
          ),
          const SizedBox(height: 12),
        ],
        if (screen.suggestions != null)
          screen.suggestions!
        else if (o.suggestions.isNotEmpty)
          SuggestionsCard(suggestions: o.suggestions),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: column(left)),
              const SizedBox(width: 16),
              Expanded(flex: 2, child: column(right)),
            ],
          )
        else
          column([...left, ...right]),
      ],
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.review,
    required this.onReview,
    this.onAddData,
    this.actions,
    this.title,
  });

  final PatientFileActions? actions;

  /// The patient's name, kept in view on desktop while the file scrolls.
  final String? title;

  final PatientEpisode? review;
  final ValueChanged<PatientEpisode> onReview;
  final ValueChanged<AddDataOption?>? onAddData;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final wide =
        MediaQuery.sizeOf(context).width >= PatientFileScreen.wideWidth;
    final episode = review;
    // Desktop: the back button and title line up with the page under them.
    return Container(
      height: wide ? 72 : 56,
      padding: EdgeInsetsDirectional.only(
        start: wide ? NLDesktopPageHeader.gutter : 4,
        end: wide ? NLDesktopPageHeader.gutter - 12 : 4,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.hairline)),
      ),
      child: Row(
        children: [
          if (wide)
            NLDesktopBackButton(
              key: const ValueKey('patient-file-back'),
              onPressed: () => Navigator.of(context).maybePop(),
            )
          else
            IconButton(
              key: const ValueKey('patient-file-back'),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: () => Navigator.of(context).maybePop(),
              icon: Icon(Icons.arrow_back_rounded, color: c.text),
            ),
          SizedBox(width: wide ? 16 : 4),
          Expanded(
            child: Text(
              wide && title != null ? title! : context.tr('Patient file'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: wide
                  ? context.nlType.heading2.copyWith(
                      fontSize: 20,
                      color: c.text,
                    )
                  : context.nlType.label.copyWith(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: c.text,
                    ),
            ),
          ),
          if (wide && onAddData != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: IntrinsicWidth(
                child: NLSecondaryButton(
                  key: const ValueKey('patient-file-add-data'),
                  label: context.tr('Add data'),
                  height: NewLookMetrics.denseButtonHeight,
                  fontSize: 14,
                  onPressed: () => onAddData!(null),
                ),
              ),
            ),
          if (wide && episode != null && episode.isOpen)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: IntrinsicWidth(
                child: NLSecondaryButton(
                  key: const ValueKey('patient-file-review'),
                  label: context
                      .tr('Review {episode}')
                      .replaceAll('{episode}', episode.name),
                  height: NewLookMetrics.denseButtonHeight,
                  fontSize: 14,
                  onPressed: () => onReview(episode),
                ),
              ),
            ),
          if (actions?.onToggleMark case final toggle?)
            IconButton(
              key: const ValueKey('patient-action-mark'),
              tooltip: context.tr(
                actions!.marked
                    ? AppStrings.unmarkPatient
                    : AppStrings.markPatient,
              ),
              onPressed: toggle,
              icon: Icon(
                actions!.marked
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                color: actions!.marked ? c.accent : c.text,
              ),
            ),
          if (actions?.onDelete case final delete?)
            PopupMenuButton<String>(
              key: const ValueKey('patient-action-more'),
              tooltip: context.tr(AppStrings.moreActions),
              color: c.surface,
              icon: Icon(Icons.more_vert_rounded, color: c.text),
              onSelected: (_) => delete(),
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  key: const ValueKey('patient-action-delete'),
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_outline_rounded,
                        size: 18,
                        color: c.danger,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        context.tr(AppStrings.delete),
                        style: context.nlType.body.copyWith(color: c.danger),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    Widget block(double h) => Container(
      height: h,
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: c.segmentTrack,
        borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
      ),
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [block(28), block(32), block(110), block(140), block(120)],
      ),
    );
  }
}

class _Problem extends StatelessWidget {
  const _Problem({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NLNotice(
              text: context.tr("Couldn't load. Try again."),
              kind: NLNoticeKind.warning,
              icon: Icons.warning_amber_rounded,
            ),
            const SizedBox(height: 12),
            NLSecondaryButton(
              key: const ValueKey('patient-file-retry'),
              label: context.tr('Retry'),
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
