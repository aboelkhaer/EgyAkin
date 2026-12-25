import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/features/gfr_calculator/presentation/utils/gfr_start.dart';
import 'package:egy_akin/features/home/presentation/widgets/home_actions.dart';
import 'package:egy_akin/features/v4_add_patient/presentation/add_patient_v4_page.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_models.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_v4.dart';
import 'package:egy_akin/features/v4_patients_list/presentation/patients_list_cubit.dart';
import 'package:egy_akin/features/v4_patients_list/presentation/patient_filters.dart';
import 'package:egy_akin/features/v4_patients_list/presentation/patients_list_page.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/features/v4_registries/data/registries_api.dart';
import 'package:egy_akin/features/v4_research/data/research_api.dart';
import 'package:egy_akin/features/v4_research/data/my_research_api.dart';
import 'package:egy_akin/features/v4_research/data/research_me_api.dart';
import 'package:egy_akin/features/v4_research/data/studies_api.dart';
import 'package:egy_akin/features/v4_research/presentation/certificate_card.dart';
import 'package:egy_akin/features/v4_research/presentation/my_research_page.dart';
import 'package:egy_akin/features/v4_research/presentation/research_tools_card.dart';
import 'package:egy_akin/features/v4_research/presentation/study_page.dart';
import 'package:egy_akin/features/v4_registries/domain/registry_models.dart';
import 'package:egy_akin/features/v4_registries/presentation/my_registries_page.dart';
import 'package:egy_akin/features/web_tools/app_link.dart';
import 'package:egy_akin/features/web_tools/data/web_tools_repository.dart';
import 'package:egy_akin/features/web_tools/presentation/calculators_page.dart';
import 'package:egy_akin/features/web_tools/presentation/web_tool_screen.dart';

import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../exports.dart';
import 'find_by_id_button.dart';
import 'home_v4_entries.dart';

/// Where the v4 home Tools entries go (P2-F6). Only built when the
/// server's `patient_api_version` is 4.
class HomeV4Navigation {
  const HomeV4Navigation({
    required this.homeCubit,
    required this.doctor,
    required this.homeData,
  });

  final HomeCubit homeCubit;
  final DoctorModel doctor;
  final HomeModelResponse homeData;

  NavigatorState? get _nav => navigatorKey.currentState;

  /// Saved filters on the v4 lists (spec 5.5).
  ResearchApi? get _savedFilters =>
      sl.isRegistered<ResearchApi>() ? sl<ResearchApi>() : null;

  /// [tab] and [labsTable] bring back what a refreshed browser page showed.
  void openFile(String patientId, {String? tab, bool labsTable = false}) =>
      _nav?.pushNamed(
        AppRoutes.patientSections,
        arguments: {
          ...AppRoutesArgs.patientSectionsRouteArguments(
            patientId: patientId,
            currentDoctorModel: doctor,
            currentDoctorPoints: HomeActions.parseHomeInt(homeData.scoreValue),
            currentDoctorRole: homeData.role.toString(),
            homeDataModel: homeData,
            isAllDataOpen: false,
          ),
          'openTab': ?tab,
          if (labsTable) 'openLabsTable': true,
        },
      );

  /// The page keeps its place in the browser's address bar.
  void _push(String address, WidgetBuilder builder) => _nav?.push(
    WebAddress.tag(MaterialPageRoute<void>(builder: builder), address),
  );

  /// The weekly "My cases due" tool page (P1-W1, site_tools key
  /// `my-cases-due`). A patient link on it opens the patient file.
  Future<void> openCasesDue(BuildContext context) => openWebTool(
    context,
    tool: 'my-cases-due',
    title: context.tr('My cases due'),
    onAppLink: openAppLink,
  );

  /// A link on a tool page: the patient's file, at the answer it names, or
  /// My research.
  void openAppLink(AppLink link) {
    if (link is ResearchAppLink && sl.isRegistered<MyResearchApi>()) {
      return openMyResearch();
    }
    if (link is! PatientAppLink) return;
    if (link.questionId == null) return openFile(link.patientId);
    unawaited(
      openPlace(
        AnswerPlace(
          patientId: link.patientId,
          sectionId: link.sectionId,
          questionId: link.questionId,
        ),
      ),
    );
  }

  /// A tool page by its key, or one page inside a tool by [path].
  Future<void> openTool(
    BuildContext context, {
    String? tool,
    String? path,
    required String title,
  }) => openWebTool(
    navigatorKey.currentContext ?? context,
    tool: tool,
    path: path,
    title: title,
    onAppLink: openAppLink,
  );

  /// Opens what a notice or push names in `opens`; false when it names
  /// nothing this app knows.
  bool openNotice(BuildContext context, {String? opens, String? typeId}) {
    switch (opens) {
      case 'research_access':
        unawaited(
          openTool(
            context,
            path: '/tools/research/access',
            title: context.tr('Ask for data'),
          ),
        );
      case 'research_review':
        unawaited(
          openTool(context, tool: 'research', title: context.tr('Research')),
        );
      // A question a registry's lead asks for: the reviewer's page, or the
      // lead's own with the answer.
      case 'question_review':
        unawaited(
          openTool(
            context,
            path: '/tools/clinical-review?tab=questions',
            title: context.tr('Medical review'),
          ),
        );
      case 'registry_question' when typeId != null:
        unawaited(
          openTool(
            context,
            path: '/tools/registries/questions/$typeId/open',
            title: context.tr('Manage registry'),
          ),
        );
      // A doctor answered what the lead asked about a case.
      case 'registry_query' when typeId != null:
        unawaited(
          openTool(
            context,
            path: '/tools/registries/queries/$typeId/open',
            title: context.tr('Manage registry'),
          ),
        );
      case 'study' when typeId != null && sl.isRegistered<StudiesApi>():
        unawaited(openStudy(typeId));
      default:
        return false;
    }
    return true;
  }

  void openAddPatient(BuildContext context) => HomeActions.openAddPatient(
    context: context,
    homeCubit: homeCubit,
    currentDoctorModel: doctor,
    homeData: homeData,
  );

  /// Every calculator, the GFR one first, filled with [start] when a
  /// patient's file opens it.
  void openCalculators({GfrStart? start}) => _push(
    WebAddress.calculators,
    (context) => NewLookTheme(
      child: CalculatorsPage(
        fromPatient: start != null && !start.isEmpty,
        onOpenGfr: () => HomeActions.openGfrCalculator(homeData, start: start),
        onOpen: (path, title) =>
            unawaited(openTool(context, path: path, title: title)),
      ),
    ),
  );

  /// [id] is already typed there, e.g. in a search that found nothing.
  void openFindPatient(BuildContext context, {String? typeKey, String? id}) =>
      _push(
    WebAddress.findPatient,
    (_) => FindPatientV4Page(
      initialTypeKey: typeKey,
      initialId: id,
      openFile: openFile,
      onNewPatient: (type, value) => HomeActions.openAddPatient(
        context: context,
        homeCubit: homeCubit,
        currentDoctorModel: doctor,
        homeData: homeData,
        initialIdType: type,
        initialId: value,
      ),
    ),
  );

  /// Under an empty list that filters or a search made empty.
  Widget _clearFilters(GlobalKey<PatientFiltersBarState> bar) => Builder(
    builder: (context) {
      final filters = context.watch<PatientsListCubit>().state.filters;
      return Column(
        children: [
          FindByIdButton(text: '${filters['q'] ?? ''}'),
          filters.keys.any(
          (key) =>
              !const {'sort', 'direction'}.contains(key) &&
              !(bar.currentState?.widget.base ?? const {}).containsKey(key),
        )
        ? NLLink(
            key: const ValueKey('patients-clear-filters'),
            icon: Icons.filter_alt_off_outlined,
            label: context.tr('Clear filters'),
            onTap: () => bar.currentState?.clear(),
          )
        : const SizedBox.shrink(),
        ],
      );
    },
  );

  void openFollowUpDue() {
    final filtersKey = GlobalKey<PatientFiltersBarState>();
    _push(
      WebAddress.followUpDue,
      (context) => BlocProvider(
        create: (_) {
          final api = sl<PatientApiV4>();
          return PatientsListCubit(
            (page, filters) => api.patients(page: page, filters: filters),
            filters: const {'follow_up_due': 1},
          )..load();
        },
        child: V4PatientsListScreen(
          header: PatientFiltersBar(
            key: filtersKey,
            base: const {'follow_up_due': 1},
            hideFollowUpDue: true,
            savedFilters: _savedFilters,
          ),
          emptyAction: _clearFilters(filtersKey),
          title: context.tr('Follow-up due'),
          emptyTitle: context.tr('No follow-up is due.'),
          emptyHint: context.tr(
            'Patients show here from a week before their follow-up date.',
          ),
          onOpen: openFile,
        ),
      ),
    );
  }

  /// My registries (spec 3.5): a card opens the patients list filtered
  /// by that registry; About / Manage open the tool pages.
  void openMyRegistries() {
    if (!sl.isRegistered<RegistriesApi>()) return;
    unawaited(AppAnalytics.track('my_registries_opened', const {}));
    _push(
      WebAddress.myRegistries,
      (context) => BlocProvider(
        create: (_) => MyRegistriesCubit(sl<RegistriesApi>())..load(),
        child: MyRegistriesScreen(
          onOpenRegistry: (r) => _openRegistryList(context, r),
          onOpenStage: (r, stage) => _openRegistryList(
            context,
            r,
            PatientFilters(
              stages: [
                stage == null
                    ? PatientFilters.noStage
                    : ClassificationNode(
                        id: stage.key,
                        key: stage.key,
                        name: stage.label,
                      ),
              ],
            ),
          ),
          onAddPatient: () => openAddPatient(context),
          onOpenLink: (r, path, _) => openTool(
            context,
            path: path,
            title: r.nameFor(context.currentLocale?.languageCode ?? 'en'),
          ),
        ),
      ),
    );
  }

  /// The patients of one registry over My registries, from its address.
  Future<void> openRegistry(String key) async {
    if (!sl.isRegistered<RegistriesApi>()) return;
    openMyRegistries();
    try {
      final registry = (await sl<RegistriesApi>().mine())
          .where((r) => r.key == key)
          .firstOrNull;
      final context = navigatorKey.currentContext;
      if (registry != null && context != null && context.mounted) {
        _openRegistryList(context, registry);
      }
    } catch (_) {
      // My registries is open and says what went wrong.
    }
  }

  void _openRegistryList(
    BuildContext context,
    MyRegistry r, [
    PatientFilters initial = PatientFilters.none,
  ]) {
    final base = {'classification': r.key};
    final filtersKey = GlobalKey<PatientFiltersBarState>();
    _push(
      WebAddress.registry(r.key),
      (context) => BlocProvider(
        create: (_) {
          final api = sl<PatientApiV4>();
          return PatientsListCubit(
            (page, filters) => api.patients(page: page, filters: filters),
            filters: {...base, ...initial.toQuery()},
          )..load();
        },
        child: V4PatientsListScreen(
          header: PatientFiltersBar(
            key: filtersKey,
            base: base,
            registry: r.key,
            initial: initial,
            savedFilters: _savedFilters,
          ),
          emptyAction: _clearFilters(filtersKey),
          title: r.nameFor(context.currentLocale?.languageCode ?? 'en'),
          onOpen: openFile,
        ),
      ),
    );
  }

  /// The patient file at one answer (My research Fix / Open case); done when
  /// the doctor is back from it.
  Future<void> openPlace(AnswerPlace place) async => _nav?.pushNamed(
    AppRoutes.patientSections,
    arguments: {
      ...AppRoutesArgs.patientSectionsRouteArguments(
        patientId: place.patientId,
        currentDoctorModel: doctor,
        currentDoctorPoints: HomeActions.parseHomeInt(homeData.scoreValue),
        currentDoctorRole: homeData.role.toString(),
        homeDataModel: homeData,
        isAllDataOpen: false,
      ),
      'openAt': place,
    },
  );

  /// One study's own page.
  Future<void> openStudy(String studyId, {String name = ''}) async =>
      _nav?.push(
        WebAddress.tag(
          MaterialPageRoute<void>(
            builder: (context) => NewLookTheme(
              child: StudyPage(
                api: sl<StudiesApi>(),
                studyId: studyId,
                name: name,
                onOpenPatient: (id) =>
                    openPlace(AnswerPlace(patientId: id)),
                onOpenPlace: openPlace,
                pickPatient: _pickPatient,
                onManage: (study) => unawaited(
                  openTool(
                    context,
                    path: '/tools/research/studies/${study.id}',
                    title: study.name,
                  ),
                ),
              ),
            ),
          ),
          WebAddress.study(studyId),
        ),
      );

  /// One of the doctor's own patients, from the v4 list with its filters.
  Future<String?> _pickPatient(BuildContext context) {
    final filtersKey = GlobalKey<PatientFiltersBarState>();
    return Navigator.of(context).push<String>(
      WebAddress.tag(
        MaterialPageRoute<String>(
          builder: (context) => BlocProvider(
            create: (_) {
              final api = sl<PatientApiV4>();
              return PatientsListCubit(
                (page, filters) => api.patients(page: page, filters: filters),
              )..load();
            },
            child: V4PatientsListScreen(
              header: PatientFiltersBar(
                key: filtersKey,
                savedFilters: _savedFilters,
              ),
              emptyAction: _clearFilters(filtersKey),
              title: context.tr('Choose a patient'),
              onOpen: (id) => Navigator.of(context).pop(id),
            ),
          ),
        ),
        WebAddress.myResearch,
      ),
    );
  }

  /// My research (spec 5.6).
  void openMyResearch() => _push(
    WebAddress.myResearch,
    (context) => NewLookTheme(
      child: MyResearchPage(
        api: sl<MyResearchApi>(),
        onOpenPlace: openPlace,
        tools: sl.isRegistered<WebToolsRepository>()
            ? ResearchToolsCard(
                onOpen: (path, title) =>
                    unawaited(openTool(context, path: path, title: title)),
              )
            : null,
        onOpenStudy: sl.isRegistered<StudiesApi>()
            ? (s) => openStudy(s.id, name: s.name)
            : null,
        onAddPatient: () => openAddPatient(context),
        onOpenRegistries: sl.isRegistered<RegistriesApi>()
            ? openMyRegistries
            : null,
        openUrl: (url) => unawaited(
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
        ),
        certificate: sl.isRegistered<ResearchMeApi>()
            ? CertificateCard(api: sl<ResearchMeApi>())
            : null,
      ),
    ),
  );

  List<HomeV4Entry> entries(BuildContext context) => homeV4Entries(
    context,
    onResearch: sl.isRegistered<MyResearchApi>() ? openMyResearch : null,
    onFindPatient: () => openFindPatient(context),
    onMyRegistries: sl.isRegistered<RegistriesApi>() ? openMyRegistries : null,
    onFollowUpDue: openFollowUpDue,
    followUpDueCount:
        homeData.followUpDueCount ?? homeData.data?.followUpDueCount,
  );
}
