import 'dart:math' as math;

import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/app/shared/widgets/no_access_view.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_ai_entry/presentation/add_data_sheet.dart' show AddDataOption;
import '../domain/patient_overview.dart';
import '../domain/patient_summary.dart';
import 'attention_cubit.dart';
import 'patient_file_actions.dart';
import 'patient_file_cubit.dart';
import 'review_picker_sheet.dart';
import 'widgets/attention_card.dart';
import 'widgets/header_layout.dart';
import 'widgets/overview_cards.dart';
import 'widgets/patient_file_dock.dart';
import 'widgets/patient_file_header.dart';
import 'widgets/patient_panel_parts.dart' show patientPanelTop;
import 'widgets/summary_cards.dart';

/// Another tab of the file (Data, Labs & trends, Discussion), added by the
/// packages that build it.
class PatientFileTab {
  const PatientFileTab({
    required this.key,
    required this.label,
    required this.builder,
    required this.icon,
    this.shortLabel,
  });

  final IconData icon;

  /// Analytics value, e.g. `data`.
  final String key;
  final String label;

  /// For a phone, where all the tabs have to fit; null keeps [label].
  final String? shortLabel;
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
    this.onAskReopen,
    this.onAddStudy,
    this.onAddConsentPhoto,
    this.onOpenConsentPhoto,
    this.team,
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
    this.onAddDataWith,
    this.labsTabKey,
    this.studies,
    this.consultations,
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

  /// The questions asked about the case and their answers.
  final Widget? Function(PatientOverview overview)? consultations;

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

  /// Add data (spec 4.1): one button, in the header on the desktop and in
  /// the bar at the foot on a phone or tablet. Shown while the file takes
  /// AI entry ([PatientOverview.takesAiEntry]).
  final ValueChanged<AddDataOption?>? onAddDataWith;

  /// The tab that shows episodes' answers (`data`). When set, opening an
  /// episode, "Fill missing" and follow-up switch to it before calling
  /// their callbacks.
  final String? episodeTabKey;

  final ValueChanged<PatientEpisode> onReview;
  final ValueChanged<PatientEpisode> onFillMissing;
  final ValueChanged<String> onOpenEpisode;
  final VoidCallback? onFollowUp;
  final VoidCallback? onManageRegistries;

  /// Asks the administrator to open a submitted registry again.
  final ValueChanged<PatientEpisode>? onAskReopen;

  /// Opens the study / thesis tag sheet (P2-F8). Null hides the action.
  final ValueChanged<PatientOverview>? onAddStudy;

  /// Uploads the signed consent photo. Null hides the action.
  final ValueChanged<PatientOverview>? onAddConsentPhoto;

  /// Opens the saved consent photo from its address.
  final ValueChanged<String>? onOpenConsentPhoto;

  /// The doctors of the Care team card, with what may be done about them.
  final Widget? Function(PatientOverview o)? team;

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

  /// The header's first row is scrolled away, so the slim bar shows the name
  /// and the buttons.
  bool _scrolled = false;

  void _onScroll(ScrollMetrics metrics, int depth, {required bool wide}) {
    if (depth != 0 || metrics.axis != Axis.vertical) return;
    final scrolled = metrics.pixels > (wide ? 48 : 16);
    if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
  }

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

  /// One open registry is reviewed at once; with more, the doctor picks.
  Future<void> _review(PatientOverview o) async {
    final open = o.openRegistries;
    if (open.isEmpty) return;
    final picked = open.length == 1
        ? open.first
        : await showReviewPicker(context, o);
    if (picked != null && mounted) widget.onReview(picked);
  }

  String? _reviewLabel(BuildContext context, PatientOverview o) => !o.canEdit
      ? null
      : switch (o.openRegistries) {
          [] => null,
          [final only] =>
            context.tr('Review {episode}').replaceAll('{episode}', only.name),
          _ => context.tr('Review'),
        };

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

  /// Read above the Scaffold, which hides the keyboard from its body.
  bool _keyboardUp = false;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final top = MediaQuery.paddingOf(context).top;
    _keyboardUp = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= PatientFileScreen.wideWidth;
            // Phone: the dark header goes up behind the status bar.
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: c.isDark || !wide
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (top > 0)
                    ColoredBox(
                      color: wide ? c.background : patientPanelTop,
                      child: SizedBox(height: top),
                    ),
                  Expanded(child: _file(wide)),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _file(bool wide) => BlocConsumer<PatientFileCubit, PatientFileState>(
    listener: (context, state) {
      if (state is PatientFileReady) _trackOpened(state.overview);
    },
    builder: (context, state) => switch (state) {
      PatientFileReady(:final overview, :final journey, :final summary) =>
        _body(context, overview, journey, summary, wide: wide),
      PatientFileLoading() => _waiting(
        wide,
        const _Skeleton(key: ValueKey('patient-file-skeleton')),
      ),
      PatientFileFailed(:final refusal) => _waiting(
        wide,
        _Problem(
          refusal: refusal,
          onRetry: () => context.read<PatientFileCubit>().load(),
        ),
      ),
    },
  );

  Widget _waiting(bool wide, Widget child) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PatientFilePlainHeader(wide: wide),
      Expanded(child: child),
    ],
  );

  ValueChanged<AddDataOption?>? _addDataFor(PatientOverview o) =>
      o.takesAiEntry ? widget.onAddDataWith : null;

  Widget _body(
    BuildContext context,
    PatientOverview o,
    List<JourneyItem> journey,
    PatientSummary? summary, {
    required bool wide,
  }) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    final reviewLabel = _reviewLabel(context, o);
    final phone = MediaQuery.sizeOf(context).width < 600;
    final labels = [
      context.tr('Overview'),
      for (final t in widget.tabs) phone ? t.shortLabel ?? t.label : t.label,
    ];
    final headerActions = PatientHeaderActions(
      file: widget.actions?.call(o),
      reviewLabel: reviewLabel,
      onReview: () => unawaited(_review(o)),
      onAddData: _addDataFor(o),
    );
    final header = PatientFileHeader(
      overview: o,
      wide: wide,
      actions: headerActions,
      covered: _scrolled,
    );
    final banners = <Widget>[?widget.notice];
    final tabs = labels.length > 1
        ? NLTabs(
            labels: labels,
            icons: [
              Icons.space_dashboard_outlined,
              for (final t in widget.tabs) t.icon,
            ],
            selected: _tab,
            onSelect: _selectTab,
            dense: phone,
            pills: true,
            height: phone ? 54 : 46,
          )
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

    final gutter = wide ? NLDesktopPageHeader.gutter : 16.0;
    // Desktop: the file uses the page from the start edge, like the other
    // desktop pages; the phone keeps it centred.
    Widget page(List<Widget> children, {double top = 0, double bottom = 0}) =>
        Padding(
          padding: EdgeInsets.fromLTRB(gutter, top, gutter, bottom),
          child: Align(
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
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: Stack(
            children: [
              // Phone: pulling the page down shows more of the dark header
              // above it, not a light gap.
              if (!wide && !_scrolled)
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: 160,
                  child: ColoredBox(color: patientPanelTop),
                ),
              RefreshIndicator(
                onRefresh: () => context.read<PatientFileCubit>().load(),
                child: NotificationListener<ScrollMetricsNotification>(
                  // A shorter tab moves the page without a scroll.
                  onNotification: (n) {
                    _onScroll(n.metrics, n.depth, wide: wide);
                    return false;
                  },
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (n) {
                      _onScroll(n.metrics, n.depth, wide: wide);
                      return false;
                    },
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        // The name and the tabs stay on screen while the
                        // file scrolls.
                        SliverOverlayBar(
                          child: _bar(context, o, headerActions, wide: wide),
                        ),
                        SliverToBoxAdapter(
                          child: wide
                              ? page([header, ...banners], top: 16, bottom: 8)
                              : Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    header,
                                    page([
                                      for (final banner in banners)
                                        GapAbove(
                                          gap: 0,
                                          below: 12,
                                          child: banner,
                                        ),
                                    ]),
                                  ],
                                ),
                        ),
                        if (tabs != null)
                          PinnedHeaderSliver(
                            child: ColoredBox(
                              color: context.nl.background,
                              child: page([tabs]),
                            ),
                          ),
                        SliverToBoxAdapter(
                          child: page(
                            [content],
                            top: tabs == null ? 16 : 10,
                            bottom: 24,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        // While typing, the room over the keyboard is for the page.
        if (!wide && reviewLabel != null && _hasReviewBar && !_keyboardUp)
          PatientFileDock(
            reviewLabel: reviewLabel,
            onReview: () => unawaited(_review(o)),
            bottom: bottom,
            onAddData: switch (_addDataFor(o)) {
              final add? => () => add(null),
              null => null,
            },
          ),
      ],
    );
  }

  /// Phones and tablets: where answers are read and written.
  bool get _hasReviewBar =>
      _tab == 0 ||
      (widget.episodeTabKey != null &&
          widget.tabs[_tab - 1].key == widget.episodeTabKey);

  Widget _bar(
    BuildContext context,
    PatientOverview o,
    PatientHeaderActions actions, {
    required bool wide,
  }) => SizedBox(
    height: PatientFileBar.heightOf(wide: wide),
    child: IgnorePointer(
      ignoring: !_scrolled,
      child: AnimatedSwitcher(
        duration: NewLookMetrics.reduceMotion(context)
            ? Duration.zero
            : NewLookMetrics.tap,
        child: _scrolled
            ? PatientFileBar(overview: o, wide: wide, actions: actions)
            : const SizedBox.shrink(),
      ),
    ),
  );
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
    void fillMissing([String? episodeId]) {
      final e = o.episodes.where((e) => e.id == episodeId).firstOrNull ?? main;
      if (e != null) fillMissingOf(e);
    }

    final sum = summary;
    final todo = sum?.todo ?? const <SummaryToDo>[];
    // An asked doctor came for the question: it stands first for them.
    final consultations = screen.consultations?.call(o);
    // Each card with about how tall it is, its long lists still closed.
    double rows(int count, double height) => 76 + count * height;
    final left = <_Card>[
      if (!o.isOwner && consultations != null)
        (child: consultations, height: 0),
      (
        child: RegistriesCard(
          episodes: o.episodes,
          onOpenEpisode: (e) => openEpisode(e.id),
          onManage: screen.onManageRegistries,
          onReview: o.canEdit ? screen.onReview : null,
          onAskReopen: o.canEdit ? screen.onAskReopen : null,
        ),
        height: rows(o.episodes.length, 72),
      ),
      if (journey.isNotEmpty)
        (
          child: JourneyCard(
            items: journey,
            onOpenEpisode: openEpisode,
            onFollowUp: screen.onFollowUp == null ? null : followUp,
          ),
          height: rows(math.min(journey.length, JourneyCard.shown), 64),
        ),
    ];
    final right = <_Card>[
      if (sum != null && sum.hasKidneyFunction)
        (
          child: KidneyFunctionCard(
            summary: sum,
            onCalculators: screen.onCalculators,
          ),
          height: rows(
            sum.kidneyFunction.where((v) => v.hasValue).length + 1,
            58,
          ),
        ),
      if (sum != null && sum.hasTrends)
        (
          child: TrendsCard(trends: sum.trends, onAllLabs: allLabs),
          height: rows(sum.trends.where((t) => t.latest != null).length, 62),
        ),
      if (o.isOwner && consultations != null)
        (child: consultations, height: 0),
      if ((sum?.hasDiscussion ?? false) || screen.onOpenDiscussion != null)
        (
          child: DiscussionCard(
            discussion: sum?.discussion ?? const DiscussionPreview(count: 0),
            onOpen: screen.onOpenDiscussion,
          ),
          height: 120,
        ),
      if (CareTeamCard.hasItems(o) ||
          screen.onAddStudy != null ||
          (screen.onAddConsentPhoto != null && o.canEdit))
        (
          child: CareTeamCard(
            overview: o,
            onAddStudy: screen.onAddStudy == null || !o.canEdit
                ? null
                : () => screen.onAddStudy!(o),
            onAddConsentPhoto: screen.onAddConsentPhoto == null || !o.canEdit
                ? null
                : () => screen.onAddConsentPhoto!(o),
            onOpenConsentPhoto: screen.onOpenConsentPhoto,
            team: screen.team?.call(o),
            showStudies: screen.studies == null,
          ),
          height: rows(o.careTeam.length + 2, 48),
        ),
      if (screen.studies?.call(o) case final studies?)
        (child: studies, height: 110),
    ];
    if (wide) {
      _level(left, right);
      _level(right, left);
    }

    // A card that shows nothing yet (the consultations) leaves no gap, so
    // both columns start on one line.
    Widget column(List<_Card> cards) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final card in cards) GapAbove(gap: 0, below: 14, child: card.child),
      ],
    );

    return OverviewLook(
      child: Column(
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
            const SizedBox(height: 14),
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
      ),
    );
  }
}

/// A card of the overview and about how tall it is.
typedef _Card = ({Widget child, double height});

/// Moves the last cards of [from] under those of [to] while that makes the
/// two columns more even: a file with many registries, or with many lab
/// values, leaves no long empty side.
void _level(List<_Card> from, List<_Card> to) {
  double tall(List<_Card> cards) =>
      cards.fold(0, (sum, c) => sum + c.height + 14);
  final end = to.length;
  while (from.length > 1 &&
      tall(from) - tall(to) > from.last.height + 14) {
    to.insert(end, from.removeLast());
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: NLSkeletonBlocks([28, 32, 110, 140, 120]),
    );
  }
}

class _Problem extends StatelessWidget {
  const _Problem({required this.onRetry, this.refusal});

  /// See [PatientFileFailed.refusal].
  final PatientRefusal? refusal;

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (refusal != null) {
      return SingleChildScrollView(
        child: NoAccessView.patient(
          context,
          gone: refusal == PatientRefusal.gone,
        ),
      );
    }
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
              icon: Icons.refresh_rounded,
              label: context.tr('Retry'),
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}
