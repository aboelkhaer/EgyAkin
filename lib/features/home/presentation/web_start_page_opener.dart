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
import 'package:egy_akin/features/v4_registries/data/registries_api.dart';
import 'package:egy_akin/features/v4_research/data/my_research_api.dart';
import 'package:egy_akin/features/web_tools/presentation/web_tool_screen.dart';

import '../../../exports.dart';

/// Opens, over home, the page the browser was refreshed or opened on. An
/// address that can't be opened again (a half-written post) leaves the
/// doctor on home.
void openWebStartPage(BuildContext context, HomeCubit cubit, Uri address) {
  _open(context, cubit, address);
  if (DesktopShellController.instance.homeIsTopPage) {
    WebAddress.report(AppRoutes.home);
  }
}

/// Pages of patients, which a community account has none of.
const _doctorsOnly = {
  '/patient',
  AppRoutes.patients,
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

void _open(BuildContext context, HomeCubit cubit, Uri address) {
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
  if (!clinical && _doctorsOnly.contains('/${segments.first}')) {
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
    case AppRoutes.profilePatients when clinical:
      HomeActions.openMarkedPatients(
        currentDoctorModel: doctor,
        homeDataModel: homeData,
      );
    // Tabs of the bottom bar on narrow windows: home shows them itself.
    case AppRoutes.patients when context.isDesktopLayout:
      HomeActions.openDesktopPatients(cubit);
    case AppRoutes.community when context.isDesktopLayout:
      HomeActions.openCommunity(cubit);
    case AppRoutes.inbox || AppRoutes.chatRoom when context.isDesktopLayout:
      HomeActions.openInbox(cubit);
    case AppRoutes.notification when context.isDesktopLayout:
      HomeActions.openDesktopNotifications(cubit);
    case AppRoutes.profile || AppRoutes.more when context.isDesktopLayout:
      HomeActions.openDesktopProfile(cubit);
  }
}
