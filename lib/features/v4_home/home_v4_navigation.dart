import 'package:egy_akin/app/routes/web_address.dart';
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
import 'package:egy_akin/features/v4_research/presentation/certificate_card.dart';
import 'package:egy_akin/features/v4_research/presentation/my_research_page.dart';
import 'package:egy_akin/features/v4_registries/domain/registry_models.dart';
import 'package:egy_akin/features/v4_registries/presentation/my_registries_page.dart';
import 'package:egy_akin/features/web_tools/app_link.dart';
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
    onAppLink: (link) {
      if (link is PatientAppLink) openFile(link.patientId);
    },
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
          onOpenLink: (r, path, _) => openWebTool(
            context,
            path: path,
            title: r.nameFor(context.currentLocale?.languageCode ?? 'en'),
            onAppLink: (link) {
              if (link is PatientAppLink) openFile(link.patientId);
            },
          ),
        ),
      ),
    );
  }

  void _openRegistryList(
    BuildContext context,
    MyRegistry r, [
    PatientFilters initial = PatientFilters.none,
  ]) {
    final base = {'classification': r.key};
    final filtersKey = GlobalKey<PatientFiltersBarState>();
    // A refresh goes back to the registries, where this list opens from.
    _push(
      WebAddress.myRegistries,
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

  /// The patient file at one answer (My research Fix / Open case).
  void openPlace(AnswerPlace place) => _nav?.pushNamed(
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

  /// My research (spec 5.6).
  void openMyResearch() => _push(
    WebAddress.myResearch,
    (_) => NewLookTheme(
      child: MyResearchPage(
        api: sl<MyResearchApi>(),
        onOpenPlace: openPlace,
        openUrl: (url) => unawaited(
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
        ),
        certificate: sl.isRegistered<ResearchMeApi>()
            ? CertificateCard(api: sl<ResearchMeApi>(), showOptIn: false)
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
    followUpDueCount: homeData.data?.followUpDueCount,
  );
}
