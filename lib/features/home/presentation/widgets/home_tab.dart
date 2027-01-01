import 'package:egy_akin/features/home/presentation/widgets/start/get_started_card.dart';
import 'package:egy_akin/features/home/presentation/widgets/start/syndicate_card_sheet.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_v4.dart';
import 'package:egy_akin/features/v4_centers/presentation/assistant_home_section.dart';
import 'package:egy_akin/features/v4_centers/data/centers_api.dart';
import 'package:egy_akin/features/home/presentation/widgets/account_notices.dart';
import 'package:flutter/scheduler.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/features/home/data/models/home_dashboard_fake_data.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_consultations_section.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_network_insights_section.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_outcomes_section.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_patients_section.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_resume_drafts_section.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_search_field.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_stats_section.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_tab_loading.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_tools_section.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_week_summary_section.dart';
import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_actions.dart';
import 'package:egy_akin/features/home/presentation/widgets/desktop/desktop_home_dashboard.dart';
import 'package:egy_akin/features/home/presentation/widgets/home_actions.dart';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/v4_completeness/presentation/widgets/home_follow_up_due_section.dart';
import 'package:egy_akin/features/v4_challenge/data/challenge_api.dart';
import 'package:egy_akin/features/v4_challenge/presentation/challenge_links.dart';
import 'package:egy_akin/features/v4_challenge/presentation/widgets/challenge_home_card.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_critical_section.dart';
import 'package:egy_akin/features/score_history/presentation/widgets/desktop/desktop_score_history.dart';
import 'package:egy_akin/features/v4_home/home_v4_entries.dart';
import 'package:egy_akin/features/v4_home/home_v4_navigation.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';
import 'package:egy_akin/features/v4_research/data/my_research_api.dart';
import 'package:egy_akin/features/v4_research/data/research_api.dart';
import 'package:egy_akin/features/v4_research/presentation/snapshot_study.dart';
import '../../../../exports.dart';

int _parseHomeInt(String? raw) {
  if (raw == null || raw.trim().isEmpty) return 0;
  return num.tryParse(raw.trim())?.toInt() ?? 0;
}

/// What earned the points, and how to earn more.
void _openScore(BuildContext context, String doctorId) {
  if (context.isDesktopLayout) {
    unawaited(showDesktopScoreHistory(context: context, doctorId: doctorId));
    return;
  }
  showCustomBottomSheet(
    context: context,
    builder: (_) => BlocProvider(
      create: (_) => ScoreHistoryCubit(sl()),
      child: ScoreHistoryScreen(doctorId: doctorId),
    ),
  );
}

/// Drafts to resume: `data.drafts` when sent, else unfinished current
/// patients (same rule as the phone Resume drafts section).
List<PatientHomeDataModel> _draftsFor(HomeModelResponse homeData) {
  final apiDrafts = homeData.data?.drafts;
  if (apiDrafts != null && apiDrafts.isNotEmpty) return apiDrafts;
  return (homeData.data?.currentPatients ?? const <PatientHomeDataModel>[])
      .where((patient) => patient.sections?.submitStatus != true)
      .toList();
}

class HomeTab extends StatefulWidget {
  final HomeCubit cubit;
  const HomeTab({
    super.key,
    required this.cubit,
  });

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  late final HomeCubit homeCubit;
  bool _pinScrollAfterLoad = false;

  void _pinHomeScrollToTop() {
    void jump() {
      if (!mounted) return;
      widget.cubit.resetHomeTabScrollToTop();
    }

    jump();
    WidgetsBinding.instance.addPostFrameCallback((_) => jump());
  }

  @override
  void initState() {
    super.initState();
    homeCubit = context.read<HomeCubit>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _pinHomeScrollToTop();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _openSearch({
    required DoctorModel currentDoctorModel,
    required HomeModelResponse homeData,
  }) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.search,
      arguments: AppRoutesArgs.searchRouteArgs(
        currentDoctorModel: currentDoctorModel,
        verified: homeData.verified ?? false,
        isSyndicateCardRequired: homeData.isSyndicateCardRequired ?? '',
        currentDoctorRole: homeData.role.toString(),
        currentDoctorPoints: _parseHomeInt(homeData.scoreValue),
        homeDataModel: homeData,
      ),
    );
  }

  void _openAddPatient({
    required BuildContext context,
    required DoctorModel currentDoctorModel,
    required HomeModelResponse homeData,
  }) {
    HomeActions.openAddPatient(
      context: context,
      homeCubit: homeCubit,
      currentDoctorModel: currentDoctorModel,
      homeData: homeData,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDarkMode = themeState is ThemeLoaded && themeState.isDarkMode;

        // Home is the first screen on the new look's colours and fonts. The
        // layout is unchanged; widgets read [HomeLook] / [context.tokens].
        return NewLookTheme(
          isDark: isDarkMode,
          child: Builder(
            builder: (context) => _build(context, isDarkMode),
          ),
        );
      },
    );
  }

  Widget _build(BuildContext context, bool isDarkMode) {
    final primary = HomeLook.of(context).primary;
    return Container(
          color: context.isDesktopLayout
              ? context.tokens.page
              : HomeLook.of(context).scaffold,
          child: BlocConsumer<HomeCubit, HomeState>(
            listener: (context, state) {
              state.maybeWhen(
                orElse: () {},
                loading: (_) {
                  _pinScrollAfterLoad = true;
                  _pinHomeScrollToTop();
                },
                loaded: (
                  _,
                  __,
                  ___,
                  ____,
                  _____,
                  ______,
                  _______,
                  ________,
                  _________,
                  __________,
                ) {
                  if (_pinScrollAfterLoad) {
                    _pinScrollAfterLoad = false;
                    _pinHomeScrollToTop();
                  }
                },
                error: (message) {
                  _pinScrollAfterLoad = false;
                  if (message == 'Unauthenticated.') {
                    // The sign-in screen says what happened.
                    SchedulerBinding.instance.addPostFrameCallback((_) {
                      widget.cubit.signOutForUnUnauthenticated(ended: true);
                    });
                    return;
                  }
                  customSnackBar(message: message, context: context);
                },
              );
            },
            builder: (context, state) {
              final showLoadingSkeleton = state.maybeWhen(
                initial: () => true,
                loading: (_) => true,
                orElse: () => false,
              );
              // Keep the previous dashboard mounted (invisible) while the
              // skeleton shows so scroll extent does not jump mid-page.
              final hasCachedDashboard =
                  widget.cubit.homeDataModel.data != null;

              final homeData = state.maybeWhen(
                loaded: (data, _, __, ___, ____, _____, ______, _______,
                        ________, _________) =>
                    data,
                orElse: () => widget.cubit.homeDataModel,
              );
              final currentDoctor = state.maybeWhen(
                loaded: (_, doctor, __, ___, ____, _____, ______, _______,
                        ________, _________) =>
                    doctor,
                orElse: () => widget.cubit.currentDoctorModel,
              );

              final contentWidth = MediaQuery.sizeOf(context).width;
              final wide = contentWidth >= Breakpoints.medium;
              // Wide content areas put tools and summaries in a side column.
              final twoColumn = contentWidth >= 900;

              // The first steps of a new account, in place of its zeros and
              // empty lists while it has nothing else.
              final problem = widget.cubit.homeProblem;
              final start = problem != null || widget.cubit.accountUnknown
                  ? null
                  : GetStarted.of(homeData, currentDoctor);
              final startsEmpty = start?.standsAlone(homeData) ?? false;
              final Widget banners = start == null
                  ? const SizedBox.shrink()
                  : Padding(
                      padding: EdgeInsets.only(bottom: context.isDesktopLayout ? 12.h : 14),
                      child: GetStartedCard(
                        start: start,
                        email: currentDoctor.email,
                        onVerifyEmail: () =>
                            navigatorKey.currentState?.pushNamed(
                          AppRoutes.emailVerification,
                          arguments:
                              AppRoutesArgs.emailVerificationRouteArgs(
                            currentDoctorModel: currentDoctor,
                          ),
                        ),
                        onCard: () => showSyndicateCardSheet(from: context),
                        onAddPatient: () => _openAddPatient(
                          context: context,
                          currentDoctorModel: currentDoctor,
                          homeData: homeData,
                        ),
                      ),
                    );

              final v4 = HomeV4Navigation(
                homeCubit: homeCubit,
                doctor: currentDoctor,
                homeData: homeData,
              );

              void openCase(String patientId) => v4.openFile(patientId);

              void resumeDraft(PatientHomeDataModel patient) {
                // v4: at the section to fill next, not at the overview.
                final next = patient.nextSection?.id;
                if (PatientApiSwitch.useV4 &&
                    next != null &&
                    patient.missingCount != 0) {
                  v4.openPlace(
                    AnswerPlace(
                      patientId: '${patient.id}',
                      sectionId: '$next',
                    ),
                  );
                  return;
                }
                navigatorKey.currentState?.pushNamed(
                  AppRoutes.patientSections,
                  arguments:
                      AppRoutesArgs.patientSectionsRouteArguments(
                    patientId: patient.id.toString(),
                    currentDoctorModel: currentDoctor,
                    currentDoctorPoints:
                        _parseHomeInt(homeData.scoreValue),
                    currentDoctorRole: homeData.role.toString(),
                    homeDataModel: homeData,
                    isAllDataOpen: false,
                  ),
                );
              }

              void addPendingOutcome(PatientHomeDataModel patient) {
                final patientId = patient.id?.toString();
                if (patientId == null || patientId.isEmpty) {
                  return;
                }
                navigatorKey.currentState?.pushNamed(
                  AppRoutes.outcome,
                  arguments: AppRoutesArgs.outcomeRouteArgs(
                    verified: homeData.verified ?? false,
                    outcomeStatus: false,
                    patientName: patient.name?.toString() ?? '',
                    patientId: patientId,
                    currentDoctorModel: currentDoctor,
                    doctorId: patient.doctor?.id?.toString() ??
                        currentDoctor.id.toString(),
                    isSyndicateCardRequired:
                        homeData.isSyndicateCardRequired ?? '',
                    homeDataModel: homeData,
                    currentDoctorPoints:
                        _parseHomeInt(homeData.scoreValue),
                    currentDoctorRole: homeData.role.toString(),
                  ),
                );
              }

              // v4 only (patient_api_version 4): entries added to the
              // Tools section; v3 keeps the section as it is.
              final v4Entries = PatientApiSwitch.useV4
                  ? v4.entries(context)
                  : const <HomeV4Entry>[];

              // v4 only: "Join the study" banner and progress cards.
              final Widget? snapshotStudies =
                  PatientApiSwitch.useV4 && sl.isRegistered<ResearchApi>()
                      ? NewLookTheme(
                          child: SnapshotStudiesSection(
                            api: sl<ResearchApi>(),
                            onOpenStudy: (study) => unawaited(
                              HomeV4Navigation(
                                homeCubit: homeCubit,
                                doctor: currentDoctor,
                                homeData: homeData,
                              ).openStudy(study.id, name: study.name),
                            ),
                          ),
                        )
                      : null;

              // v4.1 only: this week's challenge, when there is one.
              final Widget? weeklyChallenge =
                  PatientApiSwitch.useV4 && ChallengeLinks.isOffered
                      ? NewLookTheme(
                          child: ChallengeHomeCard(
                            featured: !context.isDesktopLayout,
                            api: sl<ChallengeApi>(),
                            home: homeData,
                            onOpen: ChallengeLinks(
                              doctor: currentDoctor,
                              homeData: homeData,
                            ).openChallenge,
                          ),
                        )
                      : null;

              void openPatient(
                PatientHomeDataModel patient, {
                required bool isAllDataOpen,
              }) {
                final patientId = patient.id?.toString();
                if (patientId == null || patientId.isEmpty) {
                  return;
                }
                navigatorKey.currentState?.pushNamed(
                  AppRoutes.patientSections,
                  arguments: AppRoutesArgs.patientSectionsRouteArguments(
                    patientId: patientId,
                    currentDoctorModel: currentDoctor,
                    currentDoctorPoints: _parseHomeInt(homeData.scoreValue),
                    currentDoctorRole: homeData.role.toString(),
                    homeDataModel: homeData,
                    isAllDataOpen: isAllDataOpen,
                  ),
                );
              }

              void openOutcome(
                PatientHomeDataModel patient, {
                required bool isAllDataOpen,
              }) {
                final patientId = patient.id?.toString();
                if (patientId == null || patientId.isEmpty) {
                  return;
                }
                navigatorKey.currentState?.pushNamed(
                  AppRoutes.outcome,
                  arguments: AppRoutesArgs.outcomeRouteArgs(
                    verified: homeData.verified ?? false,
                    outcomeStatus: patient.sections?.outcomeStatus ?? false,
                    patientName: patient.name?.toString() ?? '',
                    patientId: patientId,
                    currentDoctorModel: currentDoctor,
                    doctorId: patient.doctor?.id?.toString() ??
                        currentDoctor.id.toString(),
                    isSyndicateCardRequired:
                        homeData.isSyndicateCardRequired ?? '',
                    homeDataModel: homeData,
                    currentDoctorPoints: _parseHomeInt(homeData.scoreValue),
                    currentDoctorRole: homeData.role.toString(),
                  ),
                );
              }

              void openComments(
                PatientHomeDataModel patient, {
                required bool isAllDataOpen,
              }) {
                final patientId = patient.id?.toString();
                if (patientId == null || patientId.isEmpty) {
                  return;
                }
                navigatorKey.currentState?.pushNamed(
                  AppRoutes.comments,
                  arguments: AppRoutesArgs.patientCommentsRouteArgs(
                    patientId: patientId,
                    currentDoctorModel: currentDoctor,
                    verified: homeData.verified ?? false,
                    patientName: patient.name?.toString() ?? '',
                    currentDoctorPoints: _parseHomeInt(homeData.scoreValue),
                    homeDataModel: homeData,
                    isSyndicateCardRequired:
                        homeData.isSyndicateCardRequired ?? '',
                    currentDoctorRole: homeData.role.toString(),
                  ),
                );
              }

              // The team limited the account: said once, on Home.
              final Widget? limitedNotice = homeData.limited == true
                  ? Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: LimitedAccountNotice(
                        onContact: () => navigatorKey.currentState
                            ?.pushNamed(AppRoutes.contactUs),
                      ),
                    )
                  : null;

              // Never loaded: say so, in place of zeros and empty lists.
              final Widget? failedNotice = problem == null
                  ? null
                  : HomeFailedNotice(
                      message: problem,
                      onRetry: () => unawaited(widget.cubit.getHome()),
                    );

              // v4 only: a data assistant's Home is the cases they enter for
              // their doctor, in place of a doctor's own numbers and lists.
              final Widget? assistantHome = failedNotice == null &&
                      PatientApiSwitch.useV4 &&
                      homeData.dataAssistant == true &&
                      sl.isRegistered<CentersApi>() &&
                      sl.isRegistered<PatientApiV4>()
                  ? AssistantHomeSection(
                      reloadOn: widget.cubit.dashboardReads,
                      api: sl<CentersApi>(),
                      loadCases: () async =>
                          (await sl<PatientApiV4>().patients()).items,
                      onOpen: (item) => openCase(item.id),
                      onNewPatient: () => _openAddPatient(
                        context: context,
                        currentDoctorModel: currentDoctor,
                        homeData: homeData,
                      ),
                      onSeeAll: widget.cubit.jumpToPatientsTab,
                    )
                  : null;

              final topSections = <Widget>[
                HomeSearchField(
                  isDark: isDarkMode,
                  onTap: () {
                    _openSearch(
                      currentDoctorModel: currentDoctor,
                      homeData: homeData,
                    );
                  },
                ),
                const SizedBox(height: 14),
                // v4 only: the patient tools, in reach at the top.
                if (v4Entries.isNotEmpty) ...[
                  HomeToolsSection(
                    isDark: isDarkMode,
                    tools: const [],
                    currentDoctorModel: currentDoctor,
                    homeDataModel: homeData,
                    extraEntries: v4Entries,
                  ),
                  const SizedBox(height: 14),
                ],
                ?limitedNotice,
                banners,
                // v4 only: open snapshot studies (spec 5.1).
                ?snapshotStudies,
                ?weeklyChallenge,
              ];

              final mainSections = <Widget>[
                if (failedNotice != null)
                  failedNotice
                else if (assistantHome != null)
                  assistantHome
                else if (!startsEmpty) ...[
                // What waits, in the order a doctor should see it: critical
                // alert, consultation, follow-up, outcome, then drafts.
                if (homeData.criticalCases?.isNotEmpty == true) ...[
                  HomeCriticalSection(
                    isDark: isDarkMode,
                    cases: homeData.criticalCases!,
                    onOpen: (item) => openCase('${item.patientId}'),
                  ),
                  SizedBox(height: 10.h),
                ],
                HomeStatsSection(
                  isDark: isDarkMode,
                  // Main counts from root home payload.
                  myPatientsCount: _parseHomeInt(homeData.doctorPatientCount),
                  allPatientsCount: _parseHomeInt(homeData.allPatientCount),
                  score: _parseHomeInt(homeData.scoreValue),
                  // Green deltas from data.week_recap.
                  myPatientsDelta: homeData.data?.weekRecap?.patientsAdded ?? 0,
                  allPatientsDelta:
                      homeData.data?.weekRecap?.allPatientsAdded ?? 0,
                  showAllPatients: PermissionHelper.canPermission(
                      AppPermissions.viewAllPatients),
                  scoreDelta: homeData.data?.weekRecap?.pointsEarned ?? 0,
                  onPatients: widget.cubit.jumpToPatientsTab,
                  onScore: () => _openScore(context, '${currentDoctor.id}'),
                ),
                const SizedBox(height: 14),
                Builder(
                  builder: (context) {
                    final currentPatients = homeData.data?.currentPatients ??
                        const <PatientHomeDataModel>[];
                    // Prefer dedicated `data.drafts` when present; else
                    // unfinished patients from `current_patient`.
                    final apiDrafts = homeData.data?.drafts;
                    final drafts = (apiDrafts != null && apiDrafts.isNotEmpty)
                        ? apiDrafts
                        : currentPatients
                            .where(
                              (patient) =>
                                  patient.sections?.submitStatus != true,
                            )
                            .toList();
                    final draftCount = _parseHomeInt(homeData.draftCount);
                    // Only show when we have draft cards to render.
                    final showDrafts = drafts.isNotEmpty;
                    final outcomes = homeData.data?.pendingOutcomes ??
                        const <PatientHomeDataModel>[];
                    final outcomeCount =
                        _parseHomeInt(homeData.pendingOutcomeCount);
                    final showOutcomes =
                        outcomes.isNotEmpty || outcomeCount > 0;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DoctorsActivation(isDark: isDarkMode),
                        HomeConsultationsSection(
                          isDark: isDarkMode,
                          currentDoctorModel: currentDoctor,
                          homeDataModel: homeData,
                          consultations:
                              homeData.data?.pendingConsultations ?? const [],
                        ),
                        // v4 only: absent on v3, so nothing changes there.
                        if (homeData.data?.followUpDue?.isNotEmpty ==
                            true) ...[
                          SizedBox(height: 14.h),
                          HomeFollowUpDueSection(
                            isDark: isDarkMode,
                            patients: homeData.data!.followUpDue!,
                            onOpen: (patient) => openCase('${patient.id}'),
                            totalCount: homeData.followUpDueCount ??
                                homeData.data?.followUpDueCount,
                            onViewAll: PatientApiSwitch.useV4
                                ? v4.openFollowUpDue
                                : null,
                            // The weekly "my-cases-due" tool (P1-W1).
                            onOpenWeeklyList: PatientApiSwitch.useV4
                                ? () => v4.openCasesDue(context)
                                : null,
                          ),
                        ],
                        if (showOutcomes) ...[
                          SizedBox(height: 14.h),
                          HomeOutcomesSection(
                            isDark: isDarkMode,
                            outcomes: outcomes,
                            badgeCount: outcomeCount,
                            onViewAll: () {
                              widget.cubit.openMyPatientsWithoutOutcome();
                            },
                            onAddOutcome: addPendingOutcome,
                          ),
                        ],
                        if (showDrafts) ...[
                          SizedBox(height: 14.h),
                          HomeResumeDraftsSection(
                            isDark: isDarkMode,
                            drafts: drafts,
                            draftCount:
                                draftCount > 0 ? draftCount : drafts.length,
                            onViewAll: () {
                              widget.cubit.openMyPatientsDrafts();
                            },
                            onResume: resumeDraft,
                          ),
                        ],
                      ],
                    );
                  },
                ),
                SizedBox(height: 8.h),
                HomePatientsSection(
                  isDark: isDarkMode,
                  myDoctorId: currentDoctor.id?.toString(),
                  myPatients: homeData.data?.currentPatients ?? const [],
                  allPatients: homeData.data?.allPatients ?? const [],
                  myPatientsCount: _parseHomeInt(homeData.doctorPatientCount),
                  allPatientsCount: _parseHomeInt(homeData.allPatientCount),
                  onSeeAll: () {
                    widget.cubit.jumpToPatientsTab();
                  },
                  onAddPatient: () => _openAddPatient(
                            context: context,
                            currentDoctorModel: currentDoctor,
                            homeData: homeData,
                          ),
                  onPatientTap: openPatient,
                  onOutcomeTap: openOutcome,
                  onAddCommentTap: openComments,
                ),
                ],
              ];

              final sideSections = <Widget>[
                HomeToolsSection(
                  isDark: isDarkMode,
                  tools: HomeDashboardFakeData.tools,
                  currentDoctorModel: currentDoctor,
                  homeDataModel: homeData,
                ),
                if (assistantHome == null &&
                    !startsEmpty &&
                    homeData.data?.weekRecap != null) ...[
                  SizedBox(height: 14.h),
                  HomeWeekSummarySection(
                    isDark: isDarkMode,
                    summary: homeData.data!.weekRecap!,
                  ),
                ],
                if ((homeData.data?.researchInsights ??
                        homeData.researchInsights) !=
                    null) ...[
                  SizedBox(height: 14.h),
                  HomeNetworkInsightsSection(
                    isDark: isDarkMode,
                    insights: homeData.data?.researchInsights ??
                        homeData.researchInsights!,
                  ),
                ],
              ];

              var order = 0;
              List<Widget> reveal(List<Widget> sections) => [
                for (final section in sections)
                  section is SizedBox
                      ? section
                      : HomeReveal(order: order++, child: section),
              ];

              // Desktop (≥ 900px): dashboard layout over the same data and
              // handlers.
              final Widget dashboard = context.isDesktopLayout
                  ? DesktopHomeDashboard(
                      homeData: homeData,
                      doctor: currentDoctor,
                      drafts: _draftsFor(homeData),
                      hasUnreadNotifications: homeCubit.isUnreadNotification ||
                          _parseHomeInt(homeData.unreadCount) > 0,
                      ownHome: failedNotice ??
                          assistantHome ??
                          (startsEmpty ? const SizedBox.shrink() : null),
                      banners: snapshotStudies == null &&
                              weeklyChallenge == null &&
                              limitedNotice == null
                          ? banners
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ?limitedNotice,
                                banners,
                                ?snapshotStudies,
                                ?weeklyChallenge,
                              ],
                            ),
                      adminSection: DoctorsActivation(isDark: isDarkMode),
                      toolsRow: v4Entries.isEmpty
                          ? null
                          : DesktopHomeToolsRow(entries: v4Entries),
                      actions: DesktopHomeActions(
                        onSearch: () => _openSearch(
                          currentDoctorModel: currentDoctor,
                          homeData: homeData,
                        ),
                        onNotifications: () =>
                            HomeActions.openNotifications(homeCubit),
                        onResumeDraft: resumeDraft,
                        onAddOutcome: addPendingOutcome,
                        onOpenCase: openCase,
                        onOpenConsultation: (consult) =>
                            HomeActions.openConsultationDetails(
                          consult: consult,
                          homeDataModel: homeData,
                          currentDoctorModel: currentDoctor,
                        ),
                        onViewAllDrafts: widget.cubit.openMyPatientsDrafts,
                        onViewAllOutcomes:
                            widget.cubit.openMyPatientsWithoutOutcome,
                        onViewAllConsultations: () =>
                            HomeActions.openReceivedConsultations(
                          homeDataModel: homeData,
                          currentDoctorModel: currentDoctor,
                        ),
                        onViewAllFollowUps: v4.openFollowUpDue,
                        onScore: () =>
                            _openScore(context, '${currentDoctor.id}'),
                        onSeeAllPatients: widget.cubit.jumpToPatientsTab,
                        onPatientTap: openPatient,
                        onOutcomeTap: openOutcome,
                        onCommentTap: openComments,
                      ),
                    )
                  : HomeMotion(
                shown: !showLoadingSkeleton,
                child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w) +
                    // Clear floating bottom nav (height 72 + margin ~20).
                    EdgeInsets.only(top: 6.h, bottom: wide ? 24.h : 100.h),
                child: MaxWidthBox(
                  maxWidth: twoColumn ? 1120 : ContentWidth.reading,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ...reveal(topSections),
                      if (twoColumn)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: reveal(mainSections),
                              ),
                            ),
                            SizedBox(width: 20.w),
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: reveal(sideSections),
                              ),
                            ),
                          ],
                        )
                      else ...[
                        ...reveal(mainSections),
                        if (mainSections.isNotEmpty) SizedBox(height: 14.h),
                        ...reveal(sideSections),
                      ],
                    ],
                  ),
                ),
                ),
              );

              return RefreshIndicator(
                color: primary,
                displacement: 40,
                onRefresh: () async {
                  _pinHomeScrollToTop();
                  if (widget.cubit.isUnreadNotification) {
                    context.read<NotificationCubit>().getAllNotifications();
                  }
                  await widget.cubit.getHome(showLoading: true);
                },
                child: SingleChildScrollView(
                  key: ValueKey(
                    'home_tab_scroll_${widget.cubit.homeScrollEpoch}',
                  ),
                  controller: widget.cubit.homeTabScrollController,
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      if (!showLoadingSkeleton || hasCachedDashboard)
                        Opacity(
                          opacity: showLoadingSkeleton ? 0 : 1,
                          child: IgnorePointer(
                            ignoring: showLoadingSkeleton,
                            child: dashboard,
                          ),
                        ),
                      if (showLoadingSkeleton && context.isDesktopLayout)
                        const DesktopHomeLoading()
                      else if (showLoadingSkeleton)
                        MaxWidthBox(
                          maxWidth: ContentWidth.reading,
                          child: HomeTabLoading(isDark: isDarkMode),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
  }
}
