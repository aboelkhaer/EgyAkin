import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/features/home/presentation/widgets/home_actions.dart';
import 'package:egy_akin/features/v4_case_team/presentation/case_requests_page.dart';
import 'package:egy_akin/features/v4_challenge/presentation/challenge_links.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_profile_api.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/doctor_profile_links.dart';
import 'package:egy_akin/features/v4_home/home_v4_navigation.dart';
import 'package:egy_akin/features/v4_medications/data/medications_api.dart';
import 'package:egy_akin/features/v4_medications/data/templates_api.dart';
import 'package:egy_akin/features/v4_medications/presentation/my_templates_page.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_v4.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/patient_file_actions.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/registry_names.dart';
import 'package:egy_akin/features/v4_registries/data/registries_api.dart';
import 'package:egy_akin/features/v4_research/data/my_research_api.dart';
import 'package:egy_akin/features/v4_research/data/studies_api.dart';
import 'package:egy_akin/features/web_tools/presentation/web_tool_screen.dart';

import '../../../exports.dart';

/// Opens, over home, the page the browser was refreshed or opened on. An
/// address that can't be opened again (a half-written post) leaves the
/// doctor on home.
///
/// Back from it goes where it went before the refresh, or for a link to the
/// page it belongs under ([WebAddress.parentOf]).
void openWebStartPage(BuildContext context, HomeCubit cubit, Uri address) {
  final shell = DesktopShellController.instance;
  final page = '$address';
  final before = shell.takeStepsBefore(page);
  if (before.isNotEmpty && HomeActions.opensUnder(page, before.last)) {
    before.removeLast();
  }
  final parent = WebAddress.parentOf(page);
  final parentCloses = cubit.hideClinicalTabs && _doctorsOnly.contains(parent);
  context.isDesktopLayout && DesktopShellController.isMenuAddress(page)
      ? shell.openFromMenu(() => openWebAddress(context, cubit, address))
      : openWebAddress(context, cubit, address);
  shell.comeFrom(
    before.isNotEmpty ? before : [if (!parentCloses) ?parent],
    HomeActions.reopen,
    address: page,
  );
  if (DesktopShellController.instance.homeIsTopPage) {
    WebAddress.report(cubit.tabAddress);
  }
}

/// Pages of patients, which a community account has none of.
const _doctorsOnly = {
  '/patient',
  AppRoutes.patients,
  AppRoutes.currentPatients,
  AppRoutes.allPatients,
  AppRoutes.markedPatients,
  '/registry',
  '/study',
  AppRoutes.addPatient,
  AppRoutes.consultation,
  AppRoutes.consultationDetails,
  AppRoutes.profilePatients,
  WebAddress.followUpDue,
  WebAddress.myRegistries,
  WebAddress.myResearch,
  WebAddress.findPatient,
  WebAddress.caseRequests,
};

/// Opens the page of [address] over home, or home's own tab.
void openWebAddress(BuildContext context, HomeCubit cubit, Uri address) {
  final segments = address.pathSegments.where((s) => s.isNotEmpty).toList();
  if (segments.isEmpty) return;
  final doctor = cubit.currentDoctorModel;
  final homeData = cubit.homeDataModel;
  final v4 = HomeV4Navigation(
    homeCubit: cubit,
    doctor: doctor,
    homeData: homeData,
  );
  final clinical = !cubit.hideClinicalTabs;
  final useV4 = clinical && PatientApiSwitch.useV4;
  // A colleague without patients of their own can still be asked, so one
  // consultation opens for them; the server decides.
  final oneConsultation =
      segments.length == 2 && segments.first == 'consultation';
  if (!clinical &&
      !oneConsultation &&
      _doctorsOnly.contains('/${segments.first}')) {
    customSnackBar(
      context: context,
      message: context.tr('This page is for doctors with an approved card.'),
    );
    return;
  }

  if (segments.length > 1) {
    final id = segments[1];
    if (segments.first == 'patient' &&
        clinical &&
        RegExp(r'^\d+$').hasMatch(id)) {
      v4.openFile(
        id,
        tab: address.queryParameters['tab'],
        labsTable: segments.length == 3 && segments[2] == 'labs',
      );
      if (segments.length == 3 && segments[2] != 'labs' && useV4) {
        unawaited(_openAboutPatient(cubit, id, segments[2]));
      }
    } else if (oneConsultation && RegExp(r'^\d+$').hasMatch(id)) {
      navigatorKey.currentState?.pushNamed(
        AppRoutes.consultationDetails,
        arguments: AppRoutesArgs.consultationDetailsRouteArgs(
          homeDataModel: homeData,
          currentDoctorModel: doctor,
          consultationId: id,
          patientName: '',
          isReceivedConsultation:
              address.queryParameters['received'] == '1',
          isOpen: true,
        ),
      );
    } else if (segments.first == 'registry' && useV4) {
      unawaited(v4.openRegistry(id));
    } else if (segments.first == 'study' &&
        useV4 &&
        sl.isRegistered<StudiesApi>()) {
      v4.openMyResearch();
      unawaited(v4.openStudy(id));
    } else if (segments.first == 'post' && RegExp(r'^\d+$').hasMatch(id)) {
      DoctorProfileLinks(doctor: doctor, homeData: homeData)
          .openPost(int.parse(id));
    } else if (segments.first == 'doctor' &&
        sl.isRegistered<DoctorProfileApi>() &&
        RegExp(r'^\d+$').hasMatch(id)) {
      unawaited(
        DoctorProfileLinks(doctor: doctor, homeData: homeData)
            .openDoctor(int.parse(id)),
      );
    } else if (segments.first == 'group' && RegExp(r'^\d+$').hasMatch(id)) {
      navigatorKey.currentState?.pushNamed(
        AppRoutes.groupDetailsInCommunity,
        arguments: AppRoutesArgs.groupDetailsInCommunityRouteArgs(
          groupId: id,
          currentDoctorModel: doctor,
          homeDataModel: homeData,
        ),
      );
    } else if (segments.first == 'tool' && PatientApiSwitch.useV4) {
      if (id == 'my-cases-due') {
        if (clinical) unawaited(v4.openCasesDue(context));
      } else if (RegExp(r'^[a-z0-9-]+$').hasMatch(id)) {
        unawaited(
          openWebTool(
            navigatorKey.currentContext ?? context,
            tool: id,
            title: '',
          ),
        );
      }
    }
    return;
  }

  final desktop = context.isDesktopLayout;
  final challenge = PatientApiSwitch.useV4 && ChallengeLinks.isOffered;

  switch ('/${segments.first}') {
    case WebAddress.weeklyChallenge when challenge:
      unawaited(
        ChallengeLinks(doctor: doctor, homeData: homeData).openChallenge(),
      );
    case WebAddress.leaderboard when challenge:
      unawaited(
        ChallengeLinks(doctor: doctor, homeData: homeData).openLeaderboard(),
      );
    case WebAddress.followUpDue when useV4:
      v4.openFollowUpDue();
    case WebAddress.myRegistries when useV4 && sl.isRegistered<RegistriesApi>():
      v4.openMyRegistries();
    case WebAddress.myResearch when useV4 && sl.isRegistered<MyResearchApi>():
      v4.openMyResearch();
    case WebAddress.myTemplates when useV4 && sl.isRegistered<TemplatesApi>():
      unawaited(
        openMyTemplates(
          navigatorKey.currentContext ?? context,
          api: sl<TemplatesApi>(),
          medicationsApi: sl<MedicationsApi>(),
        ),
      );
    case WebAddress.findPatient when useV4:
      v4.openFindPatient(context);
    case WebAddress.caseRequests when useV4:
      unawaited(openCaseRequests(null));
    case AppRoutes.addPatient when clinical:
      HomeActions.openAddPatient(
        context: context,
        homeCubit: cubit,
        currentDoctorModel: doctor,
        homeData: homeData,
      );
    case AppRoutes.search:
      HomeActions.openSearch(
        currentDoctorModel: doctor,
        homeDataModel: homeData,
      );
    case AppRoutes.gfrCalculator:
      HomeActions.openGfrCalculator(homeData);
    case WebAddress.calculators:
      HomeActions.openCalculators(
        homeCubit: cubit,
        currentDoctorModel: doctor,
        homeDataModel: homeData,
      );
    case AppRoutes.consultation || AppRoutes.consultationDetails when clinical:
      HomeActions.openConsultations(
        homeDataModel: homeData,
        currentDoctorModel: doctor,
      );
    case AppRoutes.profilePatients || AppRoutes.markedPatients when clinical:
      HomeActions.openMarkedPatients(
        currentDoctorModel: doctor,
        homeDataModel: homeData,
      );
    case AppRoutes.doctorProfile ||
        AppRoutes.changePassword ||
        AppRoutes.aboutUs ||
        AppRoutes.contactUs ||
        AppRoutes.blockedUsers ||
        AppRoutes.deleteAccount:
      navigatorKey.currentState?.pushNamed('/${segments.first}');
    case AppRoutes.allGroupsInCommunity:
      navigatorKey.currentState?.pushNamed(
        AppRoutes.allGroupsInCommunity,
        arguments: AppRoutesArgs.allGroupsInCommunityRouteArgs(
          currentDoctorModel: doctor,
          homeDataModel: homeData,
          initialTab: 0,
        ),
      );
    case AppRoutes.communitySearch:
      navigatorKey.currentState?.pushNamed(
        AppRoutes.communitySearch,
        arguments: AppRoutesArgs.communitySearchRouteArgs(
          currentDoctorModel: doctor,
          homeDataModel: homeData,
          initialValueInSearch: address.queryParameters['q'],
        ),
      );
    case AppRoutes.savedPosts:
      navigatorKey.currentState?.pushNamed(
        AppRoutes.savedPosts,
        arguments: AppRoutesArgs.savedPostsRouteArgs(
          currentDoctorModel: doctor,
          homeDataModel: homeData,
          doctorId: '${doctor.id}',
          doctorName: doctorName(
            firstName: '${doctor.firstName}',
            lastName: '${doctor.lastName}',
            role: '${homeData.isSyndicateCardRequired}',
          ),
        ),
      );
    // Tabs of the bottom bar or the rail on narrow windows, pages beside the
    // sidebar on wide ones.
    case AppRoutes.patients ||
        AppRoutes.currentPatients ||
        AppRoutes.allPatients:
      desktop
          ? HomeActions.openDesktopPatients(cubit)
          : cubit.jumpToTabSafe(cubit.patientsTabIndex);
    case AppRoutes.community:
      final tab = WebAddress.communityTabs.indexOf(
        address.queryParameters['tab'] ?? '',
      );
      if (desktop) {
        HomeActions.openCommunity(cubit, initialTab: tab < 0 ? 0 : tab);
      } else {
        cubit.jumpToCommunityTab();
        if (tab > 0) cubit.communityTabSignal.value = tab;
      }
    case AppRoutes.inbox || AppRoutes.chatRoom:
      desktop ? HomeActions.openInbox(cubit) : cubit.jumpToInboxTab();
    case AppRoutes.notification:
      if (desktop) {
        HomeActions.openDesktopNotifications(cubit);
      } else if (clinical) {
        HomeActions.openNotifications(cubit);
      } else {
        cubit.jumpToNotificationsTab();
      }
    case AppRoutes.profile || AppRoutes.more:
      desktop
          ? HomeActions.openDesktopProfile(cubit)
          : cubit.jumpToProfileTab();
  }
}

/// A page about one patient, over their file: its comments, Ask AI or Ask a
/// doctor. The file says whose case it is and whether this doctor may.
Future<void> _openAboutPatient(HomeCubit cubit, String id, String page) async {
  final home = cubit.homeDataModel;
  final viewer = PatientFileViewer(
    doctor: cubit.currentDoctorModel,
    home: home,
    role: home.role.toString(),
    points: HomeActions.parseHomeInt(home.scoreValue),
  );
  try {
    final o = await sl<PatientApiV4>().overview(id);
    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    switch (page) {
      case 'comments':
        await viewer.openDiscussion(o);
      case 'ask-ai' when viewer.canConsult(o):
        viewer.askAi(id, patientLine: patientLineOf(context, o));
      case 'ask-doctor' when viewer.canConsult(o):
        viewer.askDoctor(id, patientLine: patientLineOf(context, o));
    }
  } catch (_) {
    // The file is open and says what went wrong.
  }
}
