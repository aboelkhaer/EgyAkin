import 'package:shared_preferences/shared_preferences.dart';
import 'package:egy_akin/app/services/kept_drafts.dart';
import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/features/consultation/data/datasources/patient_consultations_api.dart';
import 'package:egy_akin/features/consultation/presentation/widgets/patient_consultations_card.dart';
import 'package:egy_akin/features/v4_case_team/data/case_team_api.dart';
import 'package:egy_akin/features/v4_case_team/presentation/care_team_members.dart';
import 'package:egy_akin/features/v4_case_team/presentation/case_team_texts.dart';
import 'package:egy_akin/features/v4_completeness/domain/completeness.dart';
import 'package:egy_akin/features/v4_completeness/presentation/pages/review_screen.dart';
import 'package:egy_akin/features/v4_completeness/presentation/widgets/submitted_sections_card.dart';
import 'package:egy_akin/features/v4_events/domain/event_record.dart';
import 'package:egy_akin/features/v4_form/domain/form_models.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab.dart';
import 'package:egy_akin/features/v4_form/presentation/data_tab_cubit.dart';
import 'package:egy_akin/features/v4_form/presentation/section_form.dart';
import 'package:egy_akin/features/v4_form/presentation/unsaved_changes_guard.dart';
import 'package:egy_akin/features/v4_centers/data/centers_api.dart';
import 'package:egy_akin/features/v4_centers/presentation/assistant_banner.dart';
import 'package:egy_akin/features/v4_centers/presentation/center_picker.dart';
import 'package:egy_akin/features/v4_centers/presentation/study_tag_sheet.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_exception.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart' as v4
    show Center;
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart'
    show Observation;
import 'package:egy_akin/features/v4_patient_api/patient_api_v4.dart';
import 'package:egy_akin/features/v4_labs/data/lab_trends_api.dart';
import 'package:egy_akin/features/v4_report/data/report_api.dart';
import 'package:egy_akin/features/v4_report/data/report_links_api.dart';
import 'package:egy_akin/features/v4_report/domain/report_document.dart';
import 'package:egy_akin/features/v4_report/presentation/report_cubit.dart';
import 'package:egy_akin/features/v4_report/presentation/report_tab.dart';
import 'package:egy_akin/features/v4_labs/presentation/add_reading_sheet.dart';
import 'package:egy_akin/features/v4_labs/presentation/lab_day_sheet.dart';
import 'package:egy_akin/features/v4_labs/presentation/lab_trends_cubit.dart';
import 'package:egy_akin/features/v4_labs/presentation/lab_trends_view.dart';
import 'package:egy_akin/features/v4_labs/presentation/labs_table_cubit.dart';
import 'package:egy_akin/features/v4_labs/presentation/labs_table_view.dart';
import 'package:egy_akin/features/v4_labs/domain/readings_api.dart';
import 'package:egy_akin/features/v4_centers/presentation/widgets/choice_row.dart'
    show showCentersSheet;
import 'package:egy_akin/features/v4_medications/data/medications_api.dart';
import 'package:egy_akin/features/v4_medications/data/templates_api.dart';
import 'package:egy_akin/features/v4_ai_entry/data/ai_draft_api.dart';
import 'package:egy_akin/features/v4_ai_entry/data/ai_inputs.dart'
    show AiFilePicker, PluginAiFilePicker;
import 'package:egy_akin/features/v4_files/data/report_files_api.dart';
import 'package:egy_akin/features/v4_files/presentation/report_files_controller.dart';
import 'package:egy_akin/features/v4_insights/data/insights_api.dart';
import 'package:egy_akin/features/v4_insights/presentation/insights_cubit.dart';
import 'package:egy_akin/features/v4_insights/presentation/insights_widgets.dart';
import 'package:egy_akin/features/v4_ai_entry/presentation/add_data_sheet.dart';
import 'package:egy_akin/features/v4_ai_entry/presentation/ai_entry_flow.dart';
import 'package:egy_akin/features/v4_ai_entry/presentation/section_ai_button.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/widgets/overview_cards.dart'
    show SuggestionsCard;
import 'package:egy_akin/features/v4_registries/data/registries_api.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/utils/gfr_start.dart';
import 'package:egy_akin/features/v4_home/home_v4_navigation.dart';
import 'package:egy_akin/features/v4_registries/presentation/suggestions_banner.dart';
import 'package:egy_akin/features/v4_medications/presentation/medications_cubit.dart';
import 'package:egy_akin/features/v4_medications/presentation/medications_tab.dart';

import '../../v4_form/presentation/draft_keeper.dart';
import '../../v4_form/presentation/widgets/unsaved_bar.dart';
import '../../v4_form/presentation/widgets/put_back_notice.dart';
import '../../../exports.dart';
import '../data/patient_file_repository.dart';
import '../domain/patient_overview.dart';
import '../domain/patient_summary.dart';
import 'widgets/attention_card.dart';
import 'widgets/header_layout.dart';
import 'widgets/summary_cards.dart';
import 'attention_cubit.dart';
import 'patient_file_actions.dart';
import 'patient_file_cubit.dart';
import 'patient_file_screen.dart';
import 'registry_names.dart';
import 'reopen_request.dart';
import 'consent_photo_sheet.dart';
import 'registries_sheet.dart';
import '../../v4_research/data/my_research_api.dart';
import '../../v4_research/data/studies_api.dart';
import '../../v4_research/presentation/studies_tile.dart';
import '../../v4_research/presentation/study_form_page.dart';

/// The v4 patient file as opened from the app (`patient_api_version` 4).
/// The Data tab (P2-F3) shows the v4 form and saves it (P2-F4): "Fill
/// missing", episode rows and follow-up open it. [openSections] (today's
/// section screens) is kept for callers but no longer used here.
class V4PatientFilePage extends StatefulWidget {
  const V4PatientFilePage({
    super.key,
    required this.patientId,
    required this.openSections,
    this.repository,
    this.api,
    this.centersApi,
    this.studiesApi,
    this.consultationsApi,
    this.caseTeamApi,
    this.openAt,
    this.initialTab,
    this.openLabsTable = false,
    this.pickConsent,
    this.openFileUrl,
    this.medicationsApi,
    this.registriesApi,
    this.labTrendsApi,
    this.openCalculators,
    this.reportApi,
    this.templatesApi,
    this.aiEntry,
    this.insightsApi,
    this.viewer,
    this.marker,
    this.reportFilePicker = const PluginAiFilePicker(),
  });

  /// Chooses the photos and PDFs of Medical Reports; tests pass a fake.
  final AiFilePicker reportFilePicker;

  /// The signed-in doctor: enables ask a doctor, ask AI, case chat, mark,
  /// delete and the discussion. Null hides them.
  final PatientFileViewer? viewer;

  /// Marks and unmarks the patient; tests pass a fake.
  final PatientMarker? marker;

  /// Insights (4.11); used only with `features.insights`.
  final InsightsApi? insightsApi;

  /// Add data (4.1–4.3) for this patient; defaults to the app's AI draft
  /// API. Used only with `features.ai_entry`.
  final AiEntry Function(PatientOverview overview)? aiEntry;

  /// Discharge templates (4.8), shown only with `features.treatment_templates`.
  final TemplatesApi? templatesApi;

  /// The Report tab (P4-F2); defaults to the registered one.
  final ReportApi? reportApi;

  /// Opens the calculators (4.12); defaults to the app's list of them.
  final ValueChanged<BuildContext>? openCalculators;

  /// Labs & trends (P4-F2); defaults to the registered one.
  final LabTrendsApi? labTrendsApi;

  /// Medicines (P4-F1); defaults to the registered one.
  final MedicationsApi? medicationsApi;

  /// Registry suggestions (P3); the overview's plain lines without it.
  final RegistriesApi? registriesApi;

  /// Takes the consent photo; defaults to the camera.
  final Future<String?> Function()? pickConsent;

  /// Opens a Reports & files row; defaults to the system viewer.
  final ValueChanged<PatientFileItem>? openFileUrl;

  final String patientId;
  final VoidCallback openSections;
  final PatientFileRepository? repository;
  final PatientApiV4? api;
  final CentersApi? centersApi;

  /// Invitations and handovers; defaults to the registered one.
  final CaseTeamApi? caseTeamApi;

  /// Studies tile (P5-F3); defaults to the registered one.
  final StudiesApi? studiesApi;

  /// The case's consultations; defaults to the registered one.
  final PatientConsultationsApi? consultationsApi;

  /// Opens this section at this question once the file loads (a "Fix"
  /// from My research, spec 5.6).
  final AnswerPlace? openAt;

  /// The tab, or the labs table, a refreshed browser page showed.
  final String? initialTab;
  final bool openLabsTable;

  @override
  State<V4PatientFilePage> createState() => _V4PatientFilePageState();
}

class _V4PatientFilePageState extends State<V4PatientFilePage> {
  DataTabCubit? _data;
  ReportFilesController? _files;
  DraftKeeper? _keeper;

  /// [_data] for the leave warning (set after the frame that made it).
  final ValueNotifier<DataTabCubit?> _unsaved = ValueNotifier(null);
  MedicationsCubit? _meds;
  LabTrendsCubit? _trends;

  /// Answers were saved since the trends were read.
  bool _trendsStale = false;
  ReportCubit? _report;

  /// The patient's data changed since the report was read: it is read again
  /// when its tab is on screen.
  bool _reportStale = false;
  SuggestionsCubit? _suggestions;

  RegistriesApi? get _registriesApi =>
      widget.registriesApi ??
      (sl.isRegistered<RegistriesApi>() ? sl<RegistriesApi>() : null);

  Widget? _suggestionsBanner(BuildContext context, PatientFileState state) {
    final api = _registriesApi;
    if (api == null || state is! PatientFileReady) return null;
    final file = context.read<PatientFileCubit>();
    final cubit = _suggestions ??= SuggestionsCubit(
      api,
      patientId,
      onChanged: () => unawaited(file.refresh()),
      track: (event, props) => unawaited(AppAnalytics.track(event, props)),
    )..load();
    final o = state.overview;
    return BlocProvider.value(
      value: cubit,
      child: SuggestionsBanner(
        canEdit: o.canEdit,
        fallback: o.suggestions.isEmpty
            ? null
            : SuggestionsCard(suggestions: o.suggestions),
      ),
    );
  }

  MedicationsApi? get _medsApi =>
      widget.medicationsApi ??
      (sl.isRegistered<MedicationsApi>() ? sl<MedicationsApi>() : null);

  MedicationsCubit _medsCubit(MedicationsApi api) {
    final current = _meds;
    if (current != null) return current;
    final cubit = _meds = MedicationsCubit(
      api,
      patientId,
      track: (event, props) => unawaited(AppAnalytics.track(event, props)),
    );
    // Ends with the cubit.
    var read = false;
    cubit.stream.distinct((a, b) => identical(a.items, b.items)).listen((s) {
      _reportStale = true;
      if (s.loading) return;
      // The first list is only the read; a later one is a change, and the
      // medicine rules may say something else now.
      if (read) unawaited(_attention.reload());
      read = true;
    });
    unawaited(cubit.load());
    return cubit;
  }

  LabTrendsApi? get _trendsApi =>
      widget.labTrendsApi ??
      (sl.isRegistered<LabTrendsApi>() ? sl<LabTrendsApi>() : null);

  LabTrendsCubit _trendsCubit(LabTrendsApi api) {
    final current = _trends;
    final stale = _trendsStale;
    _trendsStale = false;
    if (current == null) {
      return _trends = LabTrendsCubit(
        api,
        patientId,
        track: (event, props) => unawaited(AppAnalytics.track(event, props)),
      )..load();
    }
    if (stale) {
      // Called while the tab builds: load after it.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(current.load());
      });
    }
    return current;
  }

  TemplatesApi? get _templatesApi =>
      widget.templatesApi ??
      (sl.isRegistered<TemplatesApi>() ? sl<TemplatesApi>() : null);

  ReportApi? get _reportApi =>
      widget.reportApi ??
      (sl.isRegistered<ReportApi>() ? sl<ReportApi>() : null);

  static const _reportLangKey = 'report_lang';

  SharedPreferences? get _preferences =>
      sl.isRegistered<SharedPreferences>() ? sl<SharedPreferences>() : null;

  /// The language of the last report, else the app's own.
  ReportLang _reportLang() =>
      ReportLang.of(_preferences?.getString(_reportLangKey)) ??
      ReportLang.of(context.currentLocale?.languageCode) ??
      ReportLang.en;

  ReportCubit _reportCubit(ReportApi api, String? episodeId) {
    final current = _report;
    if (current == null) {
      _reportStale = false;
      return _report = ReportCubit(
        api,
        patientId,
        episodeId: episodeId,
        lang: _reportLang(),
        onLang: (lang) => unawaited(
          _preferences?.setString(_reportLangKey, lang.wire) ?? Future.value(),
        ),
        track: (event, props) => unawaited(AppAnalytics.track(event, props)),
      )..load();
    }
    if (_reportStale) {
      _reportStale = false;
      // Called while the tab builds: load after it.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(current.load());
      });
    }
    return current;
  }

  /// The mark as last tapped, until the file is read again.
  bool? _marked;
  bool _marking = false;

  /// Whose case it is, for the pages that ask about it.
  String _patientLine(BuildContext context, PatientOverview o) =>
      patientLineOf(context, o);

  PatientFileActions _actions(BuildContext context, PatientOverview o) {
    final viewer = widget.viewer;
    if (viewer == null) return const PatientFileActions();
    final consult = viewer.canConsult(o);
    final marked = _marked ?? o.isMarked;
    final line = _patientLine(context, o);
    return PatientFileActions(
      onAskDoctor: consult
          ? () => viewer.askDoctor(patientId, patientLine: line)
          : null,
      onAskAi: consult
          ? () => viewer.askAi(patientId, patientLine: line)
          : null,
      onCaseChat: o.caseChat
          ? () => unawaited(_openCaseChat(context, o, viewer))
          : null,
      onDiscussCase: viewer.discussCase(o),
      marked: marked,
      onToggleMark: () => unawaited(_toggleMark(context, o, marked: !marked)),
      onDelete: viewer.canDelete(o)
          ? () =>
                unawaited(deletePatientFile(context, api: _client, overview: o))
          : null,
    );
  }

  CaseTeamApi? get _caseTeamApi =>
      widget.caseTeamApi ??
      (sl.isRegistered<CaseTeamApi>() ? sl<CaseTeamApi>() : null);

  /// With nobody else on the case there is no one to read the chat: a
  /// colleague is offered first.
  Future<void> _openCaseChat(
    BuildContext context,
    PatientOverview o,
    PatientFileViewer viewer,
  ) async {
    final api = _caseTeamApi;
    final myId = '${viewer.doctor.id}';
    final alone = o.careTeam.every((m) => m.id == myId);
    if (!alone || !o.canManageTeam || api == null) {
      viewer.caseChat(context, o);
      return;
    }
    final invite = await askNLChoice(
      context,
      title: context.tr('Nobody else is on this case yet'),
      message: context.tr(
        'Invite a colleague, and you can talk about the case here once they accept.',
      ),
      icon: Icons.group_add_outlined,
      yes: context.tr('Invite a colleague'),
      yesIcon: Icons.person_add_alt_rounded,
      no: context.tr('Open the chat'),
      noIcon: Icons.chat_bubble_outline_rounded,
    );
    if (!context.mounted || invite == null) return;
    if (!invite) {
      viewer.caseChat(context, o);
      return;
    }
    final colleague = await pickCaseColleague(context, o, myId: myId);
    if (colleague == null || !context.mounted) return;
    String said;
    try {
      said =
          await api.offer(
            o.id,
            kind: TeamRequestKind.invite,
            colleagueId: colleague.id,
          ) ??
          '';
    } catch (e) {
      if (!context.mounted) return;
      said = caseTeamError(context, e);
    }
    if (!context.mounted) return;
    if (said.isNotEmpty) customSnackBar(context: context, message: said);
    unawaited(context.read<PatientFileCubit>().refresh());
  }

  /// The doctors of the case; null leaves the plain list.
  Widget? _team(BuildContext context, PatientOverview o) {
    final myId = widget.viewer?.doctor.id;
    final api = _caseTeamApi;
    if (api == null || myId == null) return null;
    final file = context.read<PatientFileCubit>();
    return CareTeamMembers(
      key: ValueKey('care-team-$patientId'),
      api: api,
      overview: o,
      myId: '$myId',
      onChanged: () => unawaited(file.refresh()),
      onLeft: () => _leftTeam(context),
    );
  }

  /// The file is closed to the doctor now: back to the lists, without it.
  void _leftTeam(BuildContext context) {
    if (sl.isRegistered<HomeCubit>()) sl<HomeCubit>().patientsChanged();
    customSnackBar(
      context: context,
      message: context.tr('You left the team of this case.'),
    );
    Navigator.of(context).popUntil(
      (route) => route.settings.name == AppRoutes.home || route.isFirst,
    );
  }

  Future<void> _toggleMark(
    BuildContext context,
    PatientOverview o, {
    required bool marked,
  }) async {
    if (_marking) return;
    _marking = true;
    setState(() => _marked = marked);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final failure = await (widget.marker ?? PatientMarker()).setMarked(
        context,
        o,
        marked: marked,
      );
      if (failure == null) return;
      if (mounted) setState(() => _marked = !marked);
      if (failure.isNotEmpty) {
        messenger.showSnackBar(SnackBar(content: Text(failure)));
      }
    } finally {
      _marking = false;
    }
  }

  Future<void> _openDiscussion(BuildContext context) async {
    final file = context.read<PatientFileCubit>();
    final state = file.state;
    if (state is! PatientFileReady) return;
    await widget.viewer?.openDiscussion(state.overview);
    if (!file.isClosed) await file.refresh();
  }

  AiEntry? _ai;
  InsightsCubit? _insights;

  InsightsCubit? _insightsFor(PatientOverview o) {
    if (!o.insights) return null;
    final api =
        widget.insightsApi ??
        (sl.isRegistered<InsightsApi>() ? sl<InsightsApi>() : null);
    if (api == null) return null;
    return _insights ??= InsightsCubit(
      api,
      patientId,
      onDismissed: (rule) {
        _attention.dismissed(rule);
        // Read again, to list it under "Dismissed".
        unawaited(_attention.reload());
      },
      onRestored: () => unawaited(_attention.reload()),
      track: (event, props) => unawaited(AppAnalytics.track(event, props)),
    );
  }

  late final AttentionCubit _attention = AttentionCubit(
    (episodeId) => _client.review(patientId, episodeId: episodeId),
    openQuestions: (episodeId) async => (await _client.form(
      patientId,
      episodeId: episodeId,
    )).openQuestionIds,
  );

  AttentionActions _attentionActions(BuildContext context, PatientOverview o) {
    final insights = _insightsFor(o);
    return AttentionActions(
      openQuestion: (episodeId, sectionId, questionId) => unawaited(
        _goToField(
          context,
          Navigator.of(context),
          episodeId,
          sectionId,
          questionId,
        ),
      ),
      dismiss: insights == null || !o.canEdit
          ? null
          : (finding, reason, note) async {
              // Dismissals are kept per episode.
              for (final id in finding.episodeIds) {
                final ok = await insights.dismiss(
                  id,
                  finding.finding,
                  reason,
                  note: note,
                );
                if (!ok) {
                  // An episode before this one may have taken it.
                  unawaited(_attention.reload());
                  return false;
                }
              }
              return true;
            },
      restore: insights == null || !o.canEdit
          ? null
          : (finding) async {
              for (final id in finding.episodeIds) {
                if (!await insights.restore(id, finding.finding)) return false;
              }
              return true;
            },
      onShown: insights == null
          ? null
          : (f) => insights.shown(f.episodeIds.first ?? '', f.finding),
      onRetry: () => unawaited(_attention.reload()),
    );
  }

  /// The server names the section a question had first; the form can show
  /// it in another (general sections), and that is where the insight goes.
  bool _insightIsHere(ReviewWarning i, String episodeId, String sectionId) {
    final data = _data;
    final inForm = [
      for (final id in i.questionIds)
        if (data?.sectionWithQuestion(episodeId, id) != null) id,
    ];
    if (inForm.isEmpty) return i.sectionId == sectionId;
    final here = data?.sectionOf(episodeId, sectionId);
    return here?.allQuestions.any((q) => inForm.contains(q.id)) ?? false;
  }

  /// The insights strip of one section, or null without `features.insights`.
  Widget Function(ValueChanged<String> focus)? _insightsHeader(
    BuildContext context,
    String episodeId,
    String sectionId, {
    bool canEdit = true,
  }) {
    final state = context.read<PatientFileCubit>().state;
    final cubit = state is PatientFileReady
        ? _insightsFor(state.overview)
        : null;
    if (cubit == null) return null;
    final dismiss =
        canEdit && state is PatientFileReady && state.overview.canEdit;
    return (focus) => BlocProvider.value(
      value: cubit,
      child: InsightsStrip(
        episodeId: episodeId,
        sectionId: sectionId,
        isHere: (i) => _insightIsHere(i, episodeId, sectionId),
        onGoToField: focus,
        canDismiss: dismiss,
      ),
    );
  }

  /// What stands above a section's questions: "Add with AI" for this section
  /// alone, and its insights; null when there is neither.
  Widget Function(ValueChanged<String> focus)? _sectionHeader(
    BuildContext context,
    String episodeId,
    String sectionId, {
    bool canEdit = true,
  }) {
    final insights = _insightsHeader(
      context,
      episodeId,
      sectionId,
      canEdit: canEdit,
    );
    final file = context.read<PatientFileCubit>();
    final state = file.state;
    final section = _data?.sectionOf(episodeId, sectionId);
    final ids = canEdit && section != null
        ? SectionAiButton.idsOf(section)
        : const <String>[];
    final ai = ids.isNotEmpty && state is PatientFileReady
        ? _aiEntryFor(state.overview)
        : null;
    if (ai == null) return insights;
    return (focus) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionAiButton(
          key: ValueKey('section-ai-$sectionId'),
          onPressed: (context) async {
            if (await ai.addData(
              context,
              sectionIds: ids,
              episodeId: episodeId,
            )) {
              _afterAi(file);
            }
            if (mounted) setState(() => _aiTick++);
          },
        ),
        ?insights?.call(focus),
      ],
    );
  }

  /// Bumped after each AI flow so the pending-draft banner reads again.
  int _aiTick = 0;

  AiEntry? _aiEntryFor(PatientOverview o) {
    if (!o.takesAiEntry) return null;
    final make = widget.aiEntry;
    if (make != null) return _ai ??= make(o);
    if (!sl.isRegistered<AiDraftApi>()) return null;
    return _ai ??= AiEntry(
      api: sl<AiDraftApi>(),
      patientId: patientId,
      episodes: [
        for (final e in o.episodes)
          if (e.isOpen && !e.isPopulation) (id: e.id, name: e.name),
      ],
      episodeId: o.mainEpisode?.id,
      track: (event, props) => unawaited(AppAnalytics.track(event, props)),
      goToField: _enterByHand,
    );
  }

  /// The place for something Apply could not save, once the forms it may
  /// have changed are read again.
  Future<void> _enterByHand(
    String? episodeId,
    String? sectionId,
    String questionId,
  ) async {
    final file = _fileContext;
    if (file == null || !file.mounted) return;
    await _goToField(
      file,
      Navigator.of(file),
      episodeId,
      sectionId,
      questionId,
    );
  }

  /// A context under the file's cubits, for what comes back after a page
  /// above this one closed.
  BuildContext? _fileContext;

  /// After Apply: everything the draft may have filled reloads.
  void _afterAi(PatientFileCubit file) {
    unawaited(file.refresh());
    unawaited(_data?.load());
    unawaited(_meds?.load());
    unawaited(_trends?.load());
    _reportStale = true;
  }

  Future<void> _addData(BuildContext context, AddDataOption? option) async {
    final file = context.read<PatientFileCubit>();
    final state = file.state;
    if (state is! PatientFileReady) return;
    final ai = _aiEntryFor(state.overview);
    if (ai == null) return;
    if (await ai.addData(context, option: option)) _afterAi(file);
    if (mounted) setState(() => _aiTick++);
  }

  Widget _notice(BuildContext context, PatientFileState state) {
    final centers = _centers;
    final ai = state is PatientFileReady ? _aiEntryFor(state.overview) : null;
    final pending = ai == null
        ? null
        : PendingAiDraftBanner(
            key: ValueKey('ai-pending-$_aiTick'),
            store: ai.store,
            api: ai.api,
            activity: ai.activity,
            patientId: patientId,
            onReview: (id) async {
              final file = context.read<PatientFileCubit>();
              if (await ai.review(context, draftId: id)) _afterAi(file);
            },
          );
    final assistant = centers == null ? null : AssistantBanner(api: centers);
    final kept = sl.isRegistered<KeptDrafts>()
        ? ValueListenableBuilder(
            // Known once the forms are open.
            valueListenable: _unsaved,
            builder: (_, _, _) => switch (_keeper) {
              final keeper? => PutBackNotice(
                keeper: keeper,
                onOpen: (episodeId, sectionId, questionId) => unawaited(
                  _enterByHand(episodeId, sectionId, questionId),
                ),
              ),
              null => const SizedBox.shrink(),
            },
          )
        : null;
    final notSaved = ValueListenableBuilder(
      valueListenable: _unsaved,
      builder: (context, data, _) => data == null
          ? const SizedBox.shrink()
          : UnsavedBar(
              cubit: data,
              putBack: _keeper?.putBack,
              onOpen: (episodeId, sectionId, questionId) =>
                  unawaited(_enterByHand(episodeId, sectionId, questionId)),
            ),
    );
    final until = state is PatientFileReady
        ? state.overview.consultationUntil
        : null;
    final ending = until == null
        ? null
        : NLNotice(
            key: const ValueKey('patient-consultation-until'),
            kind: NLNoticeKind.info,
            icon: Icons.lock_clock_outlined,
            text: context
                .tr(
                  'The consultation is closed. You can open this file until {date}.',
                )
                .replaceAll('{date}', context.nlDates().format(until)),
          );
    // Each of them is empty most of the time, and then takes no room.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final banner in [?ending, ?kept, notSaved, ?assistant, ?pending])
          GapAbove(gap: 12, child: banner),
      ],
    );
  }

  String get patientId => widget.patientId;
  VoidCallback get openSections => widget.openSections;
  PatientApiV4 get _client => widget.api ?? sl<PatientApiV4>();
  CentersApi? get _centers =>
      widget.centersApi ??
      (sl.isRegistered<CentersApi>() ? sl<CentersApi>() : null);

  @override
  void dispose() {
    _unsaved.dispose();
    _keeper?.dispose();
    _data?.close();
    _files?.dispose();
    _meds?.close();
    _trends?.close();
    _report?.close();
    _suggestions?.close();
    _insights?.close();
    _attention.close();
    super.dispose();
  }

  List<DataEpisode> _episodesOf(BuildContext context, PatientOverview o) => [
    for (final e in o.episodes)
      if (!e.isPopulation)
        DataEpisode(
          id: e.id,
          name: registryName(context, o.episodes, e),
          isOpen: e.isOpen,
          percent: e.completeness?.percent,
          classificationKey: e.classificationKey,
          canRequestReopen: o.canEdit && e.canRequestReopen,
          reopenRequestedAt: e.reopenRequestedAt,
        ),
  ];

  /// The Consultations card for the Overview, with a signed-in doctor to
  /// open them as.
  Widget? _consultations(BuildContext context, PatientOverview o) {
    final viewer = widget.viewer;
    final api =
        widget.consultationsApi ??
        (sl.isRegistered<PatientConsultationsApi>()
            ? sl<PatientConsultationsApi>()
            : null);
    if (api == null || viewer == null) return null;
    return PatientConsultationsCard(
      key: ValueKey('consultations-$patientId'),
      api: api,
      patientId: patientId,
      onOpen: (c) => viewer.openConsultation(
        c.id,
        patientName: o.name ?? '',
        isMine: c.askedById == '${viewer.doctor.id}',
        isOpen: c.isOpen,
      ),
      onAsk: viewer.canConsult(o)
          ? () => viewer.askDoctor(
              patientId,
              patientLine: _patientLine(context, o),
            )
          : null,
    );
  }

  StudiesApi? get _studiesApi =>
      widget.studiesApi ??
      (sl.isRegistered<StudiesApi>() ? sl<StudiesApi>() : null);

  /// The Studies tile (P5-F3) for the Overview.
  Widget? _studiesTile(BuildContext context, PatientOverview o) {
    final api = _studiesApi;
    if (api == null) return null;
    final cubit = context.read<PatientFileCubit>();
    return StudiesTile(
      key: ValueKey('studies-$patientId'),
      api: api,
      patientId: patientId,
      canEdit: o.canEdit,
      fallback: [
        for (var i = 0; i < o.studies.length && i < o.studyIds.length; i++)
          (o.studyIds[i], o.studies[i]),
      ],
      onOpenForm: (enrolment, visit) => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => NewLookTheme(
            child: StudyFormPage(
              api: api,
              patientId: patientId,
              enrolment: enrolment,
              visit: visit,
              canEdit: o.canEdit,
              canSeeIdentity: o.isOwner,
              activeClassifications: _activeKeys(o),
              episodes: _episodesOf(context, o),
              // P5-L6: study_id and study_visit_id go with the batch.
              saveAnswers: (items) => _client.saveAnswers(
                patientId,
                items,
                extra: {
                  'study_id': enrolment.studyId,
                  'study_visit_id': ?items.firstOrNull?['study_visit_id'],
                },
              ),
              saveReading: (reading) =>
                  _client.addObservation(patientId, reading),
              onSaved: () => unawaited(cubit.refresh()),
            ),
          ),
        ),
      ),
      onGoToAnswer: (place) => _goToStudyAnswer(context, place),
      onAdd: _centers == null || !o.canEdit
          ? null
          : () => unawaited(_addStudy(context, o)),
      onChanged: () => unawaited(cubit.refresh()),
    );
  }

  void _goToStudyAnswer(BuildContext context, AnswerPlace place) {
    if (!place.isExact) return;
    unawaited(
      _goToField(
        context,
        Navigator.of(context),
        place.episodeId,
        place.sectionId,
        place.questionId!,
      ),
    );
  }

  /// A report was added or removed since the file list was read.
  bool _filesChanged = false;

  /// One Data tab cubit for the page: edits survive tab changes, and an open
  /// section page never holds a closed one. New episodes reach it through
  /// [DataTabCubit.updateEpisodes].
  DataTabCubit _dataFor(PatientOverview o, PatientFileCubit file) {
    final current = _data;
    if (current != null) return current;
    final client = _client;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _unsaved.value = _data;
    });
    final files = _files = ReportFilesController(
      api: PatientReportFilesApi(client, patientId),
      picker: widget.reportFilePicker,
      onChanged: (episodeId, questionId) async {
        _filesChanged = true;
        await _data?.reportFilesChanged(episodeId, questionId);
      },
      onOpen: _openFile,
      track: (event, props) => unawaited(AppAnalytics.track(event, props)),
    );
    _showFiles(file.state);
    final data = _data = DataTabCubit(
      loadForm: (episodeId) => client.form(patientId, episodeId: episodeId),
      saveAnswers: (items) => client.saveAnswers(patientId, items),
      saveReading: (reading) => client.addObservation(patientId, reading),
      saveDay: (day) => client.addDayObservations(patientId, day),
      readingsApi: _ReadingsApi(client, patientId),
      onSaved: (_) {
        // Saving answers leaves the patient's files as they are.
        unawaited(file.refresh(files: _filesChanged));
        _filesChanged = false;
        // The calculated values read the new answers, once they are shown.
        _trendsStale = true;
      },
      track: (event, props) => unawaited(AppAnalytics.track(event, props)),
      canSeeIdentity: o.isOwner,
      recordsApi: _RecordsApi(client, patientId),
      reportFiles: files,
      askReopen: (at, episodeId) =>
          unawaited(_askReopen(at, file, episodeId)),
      openFile: (id) => _navigation.openFile(id),
      answerHistory: sl.isRegistered<MyResearchApi>()
          ? (questionId) =>
                sl<MyResearchApi>().answerHistory(patientId, questionId)
          : null,
      episodes: _episodesOf(context, o),
      activeClassifications: _activeKeys(o),
      online: sl.isRegistered<NetworkInfo>()
          ? connectionProbe().onConnectivityChanged
          : null,
    )..patient = _patientOf(o);
    if (o.canEdit && sl.isRegistered<KeptDrafts>()) {
      _keeper = DraftKeeper(cubit: data, slot: _keptSlot());
    }
    return data..load();
  }

  void _showFiles(PatientFileState state) {
    if (state is! PatientFileReady) return;
    _files?.update(state.files, canRemove: state.overview.canDelete);
  }

  ({String name, int? age}) _patientOf(PatientOverview o) =>
      (name: patientNameOf(context, o), age: o.age);

  /// The doctor of a submitted case asks the administrator to open it again.
  Future<void> _askReopen(
    BuildContext context,
    PatientFileCubit file,
    String episodeId,
  ) async {
    final state = file.state;
    if (state is! PatientFileReady) return;
    final o = state.overview;
    final episode = o.episodes.where((e) => e.id == episodeId).firstOrNull;
    if (episode == null) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final sent = context.tr('Your request was sent to the administrator.');
    final asked = await showReopenRequestSheet(
      context,
      registry: registryName(context, o.episodes, episode),
      send: (reason) => _client.requestReopen(patientId, episodeId, reason),
    );
    if (!asked) return;
    messenger?.showSnackBar(SnackBar(content: Text(sent)));
    if (!file.isClosed) await file.refresh();
  }

  Future<KeptDraftSlot?> _keptSlot() =>
      sl<KeptDrafts>().slot('file:$patientId');

  bool _askedKept = false;

  /// Opens the forms at once when unsaved answers of an earlier visit wait
  /// for them, whatever tab the doctor is on.
  Future<void> _openKept(PatientOverview o, PatientFileCubit file) async {
    if (_askedKept) return;
    _askedKept = true;
    if (!o.canEdit || !sl.isRegistered<KeptDrafts>()) return;
    final kept = await (await _keptSlot())?.read();
    if (kept == null || !mounted || file.isClosed) return;
    _dataFor(o, file);
  }

  String? _episodesSeen;

  /// AI entry and the report keep the episodes they were made with: a new
  /// admission starts them again.
  void _followEpisodes(PatientOverview o) {
    final seen = [
      o.mainEpisode?.id,
      for (final e in o.episodes)
        if (e.isOpen) e.id,
    ].join(',');
    final before = _episodesSeen;
    _episodesSeen = seen;
    if (before == null || before == seen) return;
    _ai = null;
    final report = _report;
    _report = null;
    if (report != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => unawaited(report.close()),
      );
    }
  }

  static Set<String> _activeKeys(PatientOverview o) => {
    for (final e in o.episodes)
      if (e.isOpen) ...[?e.classificationKey, ?e.stageKey],
  };

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PatientFileCubit(
        widget.repository ?? sl<PatientFileRepository>(),
        patientId,
      )..load(),
      child: BlocListener<PatientFileCubit, PatientFileState>(
        listenWhen: (_, s) => s is PatientFileReady,
        listener: (context, state) {
          if (state is PatientFileReady) {
            // Every save reads the file again.
            _reportStale = true;
            unawaited(
              _openKept(state.overview, context.read<PatientFileCubit>()),
            );
            _followEpisodes(state.overview);
            unawaited(_attention.load(state.overview));
            _data?.patient = _patientOf(state.overview);
            _showFiles(state);
            unawaited(
              _data?.updateEpisodes(
                _episodesOf(context, state.overview),
                activeClassifications: _activeKeys(state.overview),
              ),
            );
          }
          if (_openedAt) return;
          final at = widget.openAt;
          _openedAt = true;
          if (widget.openLabsTable) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _openLabs(context);
            });
            return;
          }
          if (at == null || (at.questionId == null && at.sectionId == null)) {
            return;
          }
          final navigator = Navigator.of(context);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            final episode = at.episodeId;
            unawaited(
              episode == null
                  ? _goToSection(context, navigator, at)
                  : _goToField(
                      context,
                      navigator,
                      episode,
                      at.sectionId,
                      at.questionId,
                    ),
            );
          });
        },
        child: ValueListenableBuilder<DataTabCubit?>(
          valueListenable: _unsaved,
          builder: (_, data, child) =>
              UnsavedChangesGuard(
                cubit: data,
                onLeave: () => _keeper?.forget(),
                child: child!,
              ),
          child: _buildFile(context),
        ),
      ),
    );
  }

  bool _openedAt = false;

  Widget _buildFile(BuildContext context) {
    return Builder(
      builder: (context) {
        _fileContext = context;
        return BlocBuilder<PatientFileCubit, PatientFileState>(
        buildWhen: (a, b) =>
            _medsOn(a) != _medsOn(b) ||
            _trendsOn(a) != _trendsOn(b) ||
            _aiOn(a) != _aiOn(b) ||
            _canEdit(a) != _canEdit(b) ||
            _insightsOn(a) != _insightsOn(b) ||
            _reportOn(a) != _reportOn(b),
        builder: (context, fileState) => PatientFileScreen(
          // Back from the table goes to the tab it belongs to.
          initialTab:
              widget.initialTab ?? (widget.openLabsTable ? 'labs' : null),
          onTab: (key) => WebAddress.update(
            context,
            WebAddress.patient(patientId, tab: key),
          ),
          episodeTabKey: 'data',
          labsTabKey: 'labs',
          onOpenEpisode: (id) => _showEpisode(context, id),
          onFillMissing: (e) =>
              _showEpisode(context, e.id, filter: DataFilter.missing),
          onFollowUp: () => unawaited(_openFollowUp(context)),
          onAskReopen: (e) => unawaited(
            _askReopen(context, context.read<PatientFileCubit>(), e.id),
          ),
          onReview: (episode) => _review(context, episode),
          onOpenToDo: (t) => _openToDo(context, t),
          onAllLabs: () => _openLabs(context),
          onCalculators: () => _calculators(context),
          suggestions: _suggestionsBanner(context, fileState),
          onAddDataWith:
              fileState is PatientFileReady &&
                  _aiEntryFor(fileState.overview) != null
              ? (option) => _addData(context, option)
              : null,
          onManageRegistries:
              _canEdit(fileState)
              ? () => unawaited(_manageRegistries(context))
              : null,
          // One way in: the Studies tile has it where there is one.
          onAddStudy: _centers == null || _studiesApi != null
              ? null
              : (o) => _addStudy(context, o),
          onAddConsentPhoto: (o) => _addConsentPhoto(context, o),
          onOpenConsentPhoto: _openUrl,
          team: (o) => _team(context, o),
          studies: _studiesApi == null
              ? null
              : (o) => _studiesTile(context, o),
          consultations: (o) => _consultations(context, o),
          actions: (o) => _actions(context, o),
          attention: _attention,
          attentionActions: (o) => _attentionActions(context, o),
          onOpenDiscussion: widget.viewer == null
              ? null
              : () => unawaited(_openDiscussion(context)),
          notice: _notice(context, fileState),
          tabs: [
            PatientFileTab(
              key: 'data',
              icon: Icons.assignment_outlined,
              label: context.tr('Data'),
              builder: (context) {
                final state = context.read<PatientFileCubit>().state;
                if (state is! PatientFileReady) return const SizedBox.shrink();
                return BlocProvider.value(
                  value: _dataFor(
                    state.overview,
                    context.read<PatientFileCubit>(),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DataTab(
                          canEdit: state.overview.canEdit,
                          wide: constraints.maxWidth >= 900,
                          sectionHeader: (episodeId, sectionId, focus) =>
                              _sectionHeader(
                                context,
                                episodeId,
                                sectionId,
                                canEdit:
                                    state.overview.canEdit &&
                                    context
                                        .read<DataTabCubit>()
                                        .canEditSection(episodeId, sectionId),
                              )?.call(focus) ??
                              const SizedBox.shrink(),
                        ),
                        if (state.files.isNotEmpty)
                          FilesCard(files: state.files, onOpen: _openFile),
                      ],
                    ),
                  ),
                );
              },
            ),
            if (_trendsOn(fileState) && _trendsApi != null)
              PatientFileTab(
                key: 'labs',
                icon: Icons.science_outlined,
                label: context.tr('Labs & trends'),
                shortLabel: context.tr('Labs'),
                builder: (context) {
                  final state = context.read<PatientFileCubit>().state;
                  if (state is! PatientFileReady) {
                    return const SizedBox.shrink();
                  }
                  final canEdit = state.overview.canEdit;
                  final episodeId = state.overview.mainEpisode?.id;
                  return BlocProvider.value(
                    value: _trendsCubit(_trendsApi!),
                    child: LayoutBuilder(
                      builder: (context, constraints) => LabTrendsView(
                        wide: constraints.maxWidth >= 900,
                        onAddReading: canEdit
                            ? () => _addReading(context)
                            : null,
                        onAddDay: canEdit
                            ? () => _addReading(context, day: true)
                            : null,
                        onTableView: () => _openLabs(context),
                        onCalculators: () => _calculators(context),
                        // The server names the question only, not its
                        // section.
                        onGoToField: (m) {
                          final questionId = m.questionId;
                          if (questionId == null) return;
                          unawaited(
                            _goToField(
                              context,
                              Navigator.of(context),
                              episodeId,
                              m.sectionId,
                              questionId,
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            if (_medsOn(fileState) && _medsApi != null)
              PatientFileTab(
                key: 'medications',
                icon: Icons.medication_outlined,
                label: context.tr('Medications'),
                builder: (context) {
                  final state = context.read<PatientFileCubit>().state;
                  if (state is! PatientFileReady) {
                    return const SizedBox.shrink();
                  }
                  final api = _medsApi!;
                  return BlocProvider.value(
                    value: _medsCubit(api),
                    child: LayoutBuilder(
                      builder: (context, constraints) => MedicationsTab(
                        api: api,
                        patientId: patientId,
                        canEdit: state.overview.canEdit,
                        wide: constraints.maxWidth >= 900,
                        egfr: state.overview.lastEgfr,
                        registries: {
                          for (final e in state.overview.episodes)
                            if (e.isOpen) ?e.classificationKey,
                        },
                        episodes: state.overview.readingEpisodes,
                        templatesApi: state.overview.treatmentTemplates
                            ? _templatesApi
                            : null,
                      ),
                    ),
                  );
                },
              ),
            if (_reportOn(fileState) && _reportApi != null)
              PatientFileTab(
                key: 'report',
                icon: Icons.description_outlined,
                label: context.tr('Report'),
                builder: (context) {
                  final state = context.read<PatientFileCubit>().state;
                  if (state is! PatientFileReady) {
                    return const SizedBox.shrink();
                  }
                  return BlocProvider.value(
                    value: _reportCubit(
                      _reportApi!,
                      state.overview.mainEpisode?.id,
                    ),
                    child: LayoutBuilder(
                      builder: (context, constraints) => ReportTab(
                        canEdit: state.overview.canEdit,
                        wide: constraints.maxWidth >= 900,
                        linksApi: sl.isRegistered<ReportLinksApi>()
                            ? sl<ReportLinksApi>()
                            : null,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      );
      },
    );
  }

  Future<void> _openLabs(BuildContext context) async {
    final file = context.read<PatientFileCubit>();
    final state = file.state;
    var changed = false;
    await Navigator.of(context).push<void>(
      WebAddress.tag(
        MaterialPageRoute<void>(
          builder: (_) => LabsTablePage(
            patientId: patientId,
            api: _client,
            canEdit: state is PatientFileReady && state.overview.canEdit,
            episodes: state is PatientFileReady
                ? state.overview.readingEpisodes
                : const [],
            patientName: state is PatientFileReady
                ? patientNameOf(context, state.overview)
                : null,
            trendsApi: _trendsApi,
            onChanged: () => changed = true,
          ),
        ),
        WebAddress.patientLabs(patientId),
      ),
    );
    if (!mounted) return;
    // The file read again brings its alerts with it.
    if (changed) return _readingsChanged(file);
    await _attention.reload();
  }

  /// A reading was added, corrected or deleted outside the Data tab.
  void _readingsChanged(PatientFileCubit file) {
    unawaited(_trends?.load());
    unawaited(_data?.refreshForms());
    unawaited(file.refresh());
  }

  HomeV4Navigation get _navigation {
    final home = resolveHomeCubit();
    return HomeV4Navigation(
      homeCubit: home,
      doctor: widget.viewer?.doctor ?? home.currentDoctorModel,
      homeData: widget.viewer?.home ?? home.homeDataModel,
    );
  }

  /// The calculators, over the file, so back returns to it. The GFR one
  /// starts with this patient's age, sex and last creatinine.
  void _calculators(BuildContext context) {
    final open = widget.openCalculators;
    if (open != null) return open(context);
    final state = context.read<PatientFileCubit>().state;
    final overview = state is PatientFileReady ? state.overview : null;
    _navigation.openCalculators(
      start: GfrStart(
        age: overview?.age,
        gender: overview?.gender,
        creatinine: overview?.lastCreatinine,
        creatinineDate: overview?.lastCreatinineDate,
      ),
    );
  }

  /// Add reading from Labs & trends: the lab × date table's sheet, or with
  /// [day] a whole day's labs, then the trends and the file reload.
  Future<void> _addReading(BuildContext context, {bool day = false}) async {
    final file = context.read<PatientFileCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final fileState = file.state;
    final overview = fileState is PatientFileReady ? fileState.overview : null;
    final episodes =
        overview?.readingEpisodes ?? const <({String id, String name})>[];
    final name = overview == null ? null : patientNameOf(context, overview);
    var changed = false;
    final table = LabsTableCubit(
      _client,
      patientId,
      episodeIds: [for (final e in episodes) e.id],
      onChanged: () => changed = true,
      track: (e, p) => unawaited(AppAnalytics.track(e, p)),
    );
    try {
      await table.load();
      if (!context.mounted) return;
      if (table.state.failed) {
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              context.tr(
                table.state.offline
                    ? 'No connection. Try again.'
                    : "Couldn't load. Try again.",
              ),
            ),
          ),
        );
        return;
      }
      if (day) {
        await showLabDaySheet(
          context,
          cubit: table,
          episodes: episodes,
          patientName: name,
        );
      } else {
        await AddReadingSheet.show(
          context,
          cubit: table,
          episodes: episodes,
          patientName: name,
        );
      }
      if (changed) _readingsChanged(file);
    } finally {
      await table.close();
    }
  }

  static bool _insightsOn(PatientFileState s) =>
      s is PatientFileReady && s.overview.insights;

  static bool _canEdit(PatientFileState s) =>
      s is PatientFileReady && s.overview.canEdit;

  static bool _aiOn(PatientFileState s) =>
      s is PatientFileReady && s.overview.takesAiEntry;

  static bool _reportOn(PatientFileState s) =>
      s is PatientFileReady && s.overview.report;

  /// Always there: a file without a chart yet offers "Add reading".
  static bool _trendsOn(PatientFileState s) => s is PatientFileReady;

  static bool _medsOn(PatientFileState s) =>
      s is PatientFileReady && s.overview.medications;

  void _openFile(PatientFileItem f) {
    final open = widget.openFileUrl;
    if (open != null) return open(f);
    _openUrl(f.url);
  }

  void _openUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    unawaited(launchUrl(uri, mode: LaunchMode.externalApplication));
  }

  /// A `/summary` to-do row: its section in the Data tab, else the
  /// missing filter.
  Future<void> _openToDo(BuildContext context, SummaryToDo t) async {
    final data = _dataOf(context);
    if (data == null) return;
    final sectionId = t.sectionId;
    final episodeId = t.episodeId;
    if (sectionId == null || episodeId == null) {
      data.setFilter(DataFilter.missing);
      return;
    }
    if (!await _formsReady(context, data)) return;
    if (!mounted || !context.mounted) return;
    final section =
        data.sectionOf(episodeId, sectionId) ??
        (data.state.patientLevelEpisodeId == null
            ? null
            : data.sectionOf(data.state.patientLevelEpisodeId!, sectionId));
    if (section == null) {
      data.setFilter(DataFilter.missing);
      return;
    }
    final owner = section.isPatientLevel
        ? data.state.patientLevelEpisodeId ?? episodeId
        : episodeId;
    final file = context.read<PatientFileCubit>().state;
    final canEdit =
        file is PatientFileReady &&
        file.overview.canEdit &&
        data.canEditSection(owner, sectionId);
    final lang = context.currentLocale?.languageCode ?? 'en';
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SectionFormPage(
          cubit: data,
          episodeId: owner,
          sectionId: sectionId,
          title: section.nameFor(lang),
          canEdit: canEdit,
          header: _sectionHeader(context, owner, sectionId, canEdit: canEdit),
        ),
      ),
    );
  }

  /// One registry's card in the Data tab; a stage or a population is shown
  /// with the registry it sits in.
  void _showEpisode(
    BuildContext context,
    String episodeId, {
    DataFilter filter = DataFilter.all,
  }) {
    final data = _dataOf(context);
    final file = context.read<PatientFileCubit>().state;
    if (data == null || file is! PatientFileReady) return;
    data.showEpisode(
      file.overview.registryOf(episodeId)?.id ?? episodeId,
      filter: filter,
    );
  }

  /// "Follow up Data" of the old form, renamed "AKI follow-up" in the new one.
  static final _followUpName = RegExp(
    r'^(aki )?follow[ -]?up( data)?$',
    caseSensitive: false,
  );

  /// The 3-month follow-up of an AKI: its own section of the form, else what
  /// is missing.
  Future<void> _openFollowUp(BuildContext context) async {
    final data = _dataOf(context);
    if (data == null) return;
    if (!await _formsReady(context, data)) return;
    if (!mounted || !context.mounted) return;
    final episodes = [
      ...data.state.episodes.where((e) => e.classificationKey == 'aki'),
      ...data.state.episodes.where((e) => e.classificationKey != 'aki'),
    ];
    for (final e in episodes) {
      final reader = data.readerFor(e.id);
      final section = reader?.form.sections
          .where(
            (s) =>
                _followUpName.hasMatch(s.name.trim()) &&
                !s.locked &&
                reader.sectionVisible(s),
          )
          .firstOrNull;
      if (section == null) continue;
      return _openToDo(
        context,
        SummaryToDo(
          label: section.name,
          key: 'follow_up',
          sectionId: section.id,
          episodeId: e.id,
        ),
      );
    }
    data.setFilter(DataFilter.missing);
  }

  DataTabCubit? _dataOf(BuildContext context) {
    final file = context.read<PatientFileCubit>();
    final state = file.state;
    return state is PatientFileReady ? _dataFor(state.overview, file) : null;
  }

  /// A place without its episode (Add outcome, or a draft's next section,
  /// which names no question): the first episode, open
  /// ones first, whose form has the section and still takes an answer there.
  /// The outcome is mostly added after the final submit, so a submitted
  /// episode counts too.
  Future<void> _goToSection(
    BuildContext context,
    NavigatorState navigator,
    AnswerPlace at,
  ) async {
    final data = _dataOf(context);
    if (data == null) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final notHere = context.tr('This question is not in this form.');
    if (!await _formsReady(context, data)) return;
    if (!mounted || !context.mounted) return;
    final places = [
      for (final e in data.state.episodes)
        ?data.placeOf(e.id, at.questionId, sectionId: at.sectionId),
    ];
    if (places.isEmpty) {
      // A section that is gone leaves the overview, which is open already.
      if (at.questionId != null) {
        messenger?.showSnackBar(SnackBar(content: Text(notHere)));
      }
      return;
    }
    final editable = [
      for (final p in places)
        if (data.canEditSection(p.episodeId, p.section.id)) p,
    ];
    bool unanswered(({String episodeId, FormSection section}) p) {
      final question = p.section.allQuestions
          .where((q) => q.id == at.questionId)
          .firstOrNull;
      final answer = question == null
          ? null
          : data.readerFor(p.episodeId)?.answerOf(question);
      return answer == null || !(answer.hasValue || answer.isPickedState);
    }

    final place =
        editable.where(unanswered).firstOrNull ??
        editable.firstOrNull ??
        places.first;
    return _goToField(
      context,
      navigator,
      place.episodeId,
      at.sectionId,
      at.questionId,
    );
  }

  /// Waits for the forms, saying so while they load: from the overview or
  /// the labs they are often not read yet. False when none could be read.
  Future<bool> _formsReady(BuildContext context, DataTabCubit data) async {
    bool loading(DataTabState s) =>
        s.forms.values.any((f) => f is EpisodeFormLoading);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final opening = context.tr('Opening the form…');
    final failed = context.tr("Couldn't load. Try again.");
    final closed = context.tr('You no longer have access to this case.');
    if (data.state.allFailed) unawaited(data.load());
    if (loading(data.state)) {
      messenger?.showSnackBar(
        SnackBar(
          content: Text(opening),
          duration: const Duration(minutes: 1),
        ),
      );
      await data.stream.firstWhere(
        (s) => !loading(s),
        orElse: () => data.state,
      );
      messenger?.removeCurrentSnackBar();
    }
    if (!mounted) return false;
    if (!data.state.allFailed) return true;
    messenger?.showSnackBar(
      SnackBar(
        content: Text(
          data.state.refusal == PatientRefusal.closed ? closed : failed,
        ),
      ),
    );
    return false;
  }

  /// Opens one section of the Data tab at a question (Review, Labs & trends
  /// "Go to field", "Add missing" after submit); read-only where the server
  /// locked it or the doctor may not edit the file. The question is looked
  /// up in [episodeId]'s form first, then in the other episodes'; a question
  /// that another answer still hides opens at that other answer.
  Future<void> _goToField(
    BuildContext context,
    NavigatorState navigator,
    String? episodeId,
    String? sectionId,
    String? questionId,
  ) async {
    final data = _dataOf(context);
    if (data == null) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    final notHere = context.tr('This question is not in this form.');
    if (!await _formsReady(context, data)) return;
    if (!mounted || !context.mounted) return;
    final field = questionId == null
        ? null
        : data.fieldFor(episodeId, questionId);
    final place = field == null
        ? data.placeOf(episodeId ?? '', null, sectionId: sectionId)
        : (episodeId: field.episodeId, section: field.section);
    if (place == null) {
      messenger?.showSnackBar(SnackBar(content: Text(notHere)));
      return;
    }
    if (field?.answerFirst case final first?) {
      messenger?.showSnackBar(answerFirstMessage(context, first));
    }
    final (episodeId: owner, :section) = place;
    final file = context.read<PatientFileCubit>().state;
    final editable =
        (file is! PatientFileReady || file.overview.canEdit) &&
        data.canEditSection(owner, section.id);
    final lang = context.currentLocale?.languageCode ?? 'en';
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => SectionFormPage(
          cubit: data,
          episodeId: owner,
          sectionId: section.id,
          title: section.nameFor(lang),
          focusQuestionId: field?.questionId ?? questionId,
          canEdit: editable,
          header: _sectionHeader(
            context,
            owner,
            section.id,
            canEdit: editable,
          ),
        ),
      ),
    );
  }

  /// A new admission or registry, a new stage, or the end of an episode.
  Future<void> _manageRegistries(BuildContext context) async {
    final file = context.read<PatientFileCubit>();
    final state = file.state;
    if (state is! PatientFileReady) return;
    final messenger = ScaffoldMessenger.of(context);
    final centers = _centers;
    final saved = context.tr('Registries updated');
    final change = await showCentersSheet<RegistriesChange>(
      context,
      builder: (sheetContext) => RegistriesSheet(
        api: _client,
        overview: state.overview,
        hasUnsavedAnswers: _data?.hasUnsaved ?? false,
        pickCenter: centers == null
            ? null
            : (currentId) => showCentersSheet<v4.Center>(
                sheetContext,
                builder: (_) => CenterPicker(
                  api: centers,
                  currentId: currentId,
                  title: 'Case center',
                ),
              ),
      ),
    );
    if (file.isClosed) return;
    if (change != null) {
      messenger.showSnackBar(SnackBar(content: Text(change.warning ?? saved)));
      unawaited(_suggestions?.load());
    }
    // Also after a refusal: another doctor may have changed the file.
    await file.refresh();
  }

  /// The signed consent photo, also when its upload failed at creation.
  Future<void> _addConsentPhoto(BuildContext context, PatientOverview o) async {
    final cubit = context.read<PatientFileCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final done = context.tr('Consent photo saved');
    final age = o.age;
    final saved = await showCentersSheet<bool>(
      context,
      builder: (_) => ConsentPhotoSheet(
        isMinor: age != null && age < 18,
        pick: widget.pickConsent,
        save: (fields, path) =>
            _client.uploadConsent(patientId, fields: fields, filePath: path),
      ),
    );
    if (saved != true) return;
    messenger.showSnackBar(SnackBar(content: Text(done)));
    if (!cubit.isClosed) await cubit.refresh();
  }

  Future<void> _addStudy(BuildContext context, PatientOverview o) async {
    final cubit = context.read<PatientFileCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final study = await showStudyTagSheet(
      context,
      api: _centers!,
      patientId: patientId,
      taggedIds: o.studyIds.toSet(),
      onEnrol: _studiesApi == null
          ? null
          : (s) => unawaited(_enrolInStudy(context, s.id)),
    );
    if (study == null) return;
    if (context.mounted) {
      messenger.showSnackBar(
        SnackBar(content: Text(addedToStudyText(context, study.name))),
      );
    }
    // The page stays where it is.
    if (!cubit.isClosed) await cubit.refresh();
  }

  /// A study with consent or groups, picked in "Add to a study".
  Future<void> _enrolInStudy(BuildContext context, String studyId) async {
    final api = _studiesApi!;
    final cubit = context.read<PatientFileCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.tr("Couldn't load. Try again.");
    final List<MemberStudy> studies;
    try {
      studies = await api.memberStudies();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
      return;
    }
    if (!context.mounted) return;
    final done = await showCentersSheet<EnrolResult>(
      context,
      builder: (_) => NewLookTheme(
        child: EnrolSheet(
          api: api,
          patientId: patientId,
          studies: [
            for (final s in studies)
              if (s.id == studyId) s,
          ],
          onGoToAnswer: (place) => _goToStudyAnswer(context, place),
        ),
      ),
    );
    if (done == null) return;
    if (context.mounted) {
      messenger.showSnackBar(
        SnackBar(content: Text(addedToStudyText(context, done.study))),
      );
    }
    if (!cubit.isClosed) await cubit.refresh();
  }

  /// The submit locks the episode, so answers typed but not saved are saved
  /// first, once the doctor agrees. Returns false to stay on the review.
  Future<bool> _saveBeforeSubmit(BuildContext context, String episodeId) async {
    final data = _data;
    if (data == null || data.unsavedSections(forEpisode: episodeId).isEmpty) {
      return true;
    }
    final save = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black54,
      transitionBuilder: nlDialogTransition,
      pageBuilder: (dialogContext, _, _) => NewLookTheme(
        child: Builder(
          builder: (dialogContext) => NLDialog(
            key: const ValueKey('submit-unsaved-dialog'),
            title: dialogContext.tr('Some answers are not saved'),
            message: dialogContext.tr(
              'After the final submit they can no longer be saved. Save them now, then submit?',
            ),
            icon: Icons.warning_amber_rounded,
            tone: NLDialogTone.warning,
            primaryKey: const ValueKey('submit-save'),
            primaryLabel: dialogContext.tr('Save and submit'),
            primaryLeading: Icons.lock_outline_rounded,
            onPrimary: () => Navigator.of(dialogContext).pop(true),
            secondaryKey: const ValueKey('submit-cancel'),
            secondaryLabel: dialogContext.tr('Cancel'),
            secondaryLeading: Icons.close_rounded,
            onSecondary: () => Navigator.of(dialogContext).pop(false),
          ),
        ),
      ),
    );
    if (save != true || !context.mounted) return false;
    final notSaved = context.tr(
      'Some answers could not be saved, so the case was not submitted. Go back to the Data tab and check them.',
    );
    if (await data.saveAll(forEpisode: episodeId)) return true;
    throw PatientApiException(PatientApiFailure.invalid, message: notSaved);
  }

  /// The questions the final submit left open; none when that can't be read.
  Future<Set<String>> _openQuestions(String episodeId) async {
    try {
      final form = await _client.form(patientId, episodeId: episodeId);
      return form.openQuestionIds;
    } catch (_) {
      return const {};
    }
  }

  Future<void> _review(BuildContext context, PatientEpisode episode) async {
    final client = _client;
    final cubit = context.read<PatientFileCubit>();
    final navigator = Navigator.of(context);
    final language = context.currentLocale?.languageCode ?? 'en';
    final fileState = cubit.state;
    final insights = fileState is PatientFileReady
        ? _insightsFor(fileState.overview)
        : null;
    final overview = fileState is PatientFileReady ? fileState.overview : null;
    final registry = registryName(
      context,
      overview?.episodes ?? [episode],
      episode,
    );
    final name = overview == null ? null : patientNameOf(context, overview);
    final line = name == null
        ? registry
        : patientLine(
            context,
            name: name,
            age: overview!.age,
            registry: registry,
          );
    await navigator.push(
      MaterialPageRoute<void>(
        builder: (reviewContext) => ReviewScreen(
          patientLine: line,
          patientName: name,
          registryName: registry,
          canSubmit:
              fileState is! PatientFileReady || fileState.overview.canSubmit,
          insightsFooter: insights?.state.footer,
          loadUnlinkedMedicines: insights == null
              ? null
              : () => insights.unlinkedMedicines(episode.id),
          onInsightShown: insights == null
              ? null
              : (i) => insights.shown(episode.id, i),
          onInsightGoToField: insights?.wentToField,
          onDismissInsight: insights == null
              ? null
              : (i, reason, note) =>
                    insights.dismiss(episode.id, i, reason, note: note),
          onRestoreInsight: insights == null || !(overview?.canEdit ?? false)
              ? null
              : (i) => insights.restore(episode.id, i),
          calculated: CalculatedForYouCard.from(
            fileState is PatientFileReady ? fileState.summary : null,
          ),
          load: () => client.review(patientId, episodeId: episode.id),
          loadSections: () async => SubmittedSection.of(
            await client.form(patientId, episodeId: episode.id),
            language: language,
            activeClassifications: fileState is PatientFileReady
                ? _activeKeys(fileState.overview)
                : const {},
          ),
          onGoToField: (sectionId, questionId) =>
              _goToField(context, navigator, episode.id, sectionId, questionId),
          onSubmit: ({required withMissing}) async {
            if (!await _saveBeforeSubmit(reviewContext, episode.id)) return;
            await client.submitEpisode(patientId, episode.id);
            unawaited(
              AppAnalytics.track('final_submitted', {
                'with_missing': withMissing,
              }),
            );
            // The locks of the forms already read.
            await _data?.refreshForms();
            final (CompletenessReport all, Set<String> open) = await (
              client
                  .completeness(patientId, episodeId: episode.id)
                  .catchError(
                    (Object _) => const CompletenessReport(percent: 100),
                  ),
              _openQuestions(episode.id),
            ).wait;
            final report = all.onlyOpen(open);
            await navigator.pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => SubmitSummaryScreen(
                  patientLine: line,
                  report: report,
                  lockedMissing: all.missingCount - report.missingCount,
                  onAddMissing: (sectionId, questionId) => _goToField(
                    context,
                    navigator,
                    episode.id,
                    sectionId,
                    questionId,
                  ),
                  onDone: () => navigator.pop(),
                ),
              ),
            );
          },
        ),
      ),
    );
    await cubit.load();
  }
}

/// Saved readings over the v4 API for one patient.
class _ReadingsApi implements ReadingsApi {
  _ReadingsApi(this._api, this._patientId);

  final PatientApiV4 _api;
  final String _patientId;

  @override
  Future<List<Observation>> readings(String questionId) =>
      _api.observations(_patientId, questionId: questionId);

  @override
  Future<String?> update(String id, Map<String, dynamic> changes) async =>
      (await _api.updateObservation(_patientId, id, changes))?.warning;

  @override
  Future<void> delete(String id) => _api.deleteObservation(_patientId, id);
}

/// Event records over the v4 API for one patient.
class _RecordsApi implements EventRecordsApi {
  _RecordsApi(this._api, this._patientId);

  final PatientApiV4 _api;
  final String _patientId;

  @override
  Future<List<EventRecord>> records(String episodeId, String sectionId) =>
      _api.instances(_patientId, episodeId, sectionId);

  @override
  Future<EventRecord?> addRecord(
    String episodeId,
    String sectionId,
    DateTime occurredAt,
  ) => _api.addInstance(_patientId, episodeId, sectionId, occurredAt);

  @override
  Future<void> updateRecord(String recordId, DateTime occurredAt) =>
      _api.updateInstance(_patientId, recordId, occurredAt);

  @override
  Future<void> deleteRecord(String recordId) =>
      _api.deleteInstance(_patientId, recordId);

  @override
  Future<AnswersSaveResult> saveAnswers(List<Map<String, dynamic>> items) =>
      _api.saveAnswers(_patientId, items);
}
