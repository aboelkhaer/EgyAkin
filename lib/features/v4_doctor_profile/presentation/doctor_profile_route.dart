import 'package:egy_akin/app/shared/functions/permissions_helper.dart';

import '../../../exports.dart';
import '../../v4_centers/data/centers_api.dart';
import '../../v4_patient_api/patient_api_switch.dart';
import '../../v4_research/data/research_api.dart';
import '../../v4_research/data/research_me_api.dart';
import '../../v4_research/presentation/contributor_opt_in_card.dart';
import '../data/doctor_papers_api.dart';
import '../data/doctor_profile_api.dart';
import '../data/doctor_profile_models.dart';
import 'doctor_profile_links.dart';
import 'pages/doctor_profile_page.dart';

/// The professional profile for the arguments of [AppRoutes.doctorInfoView],
/// or null when the older screen should open: on API v3. Administrators find
/// the contact and account details and the card review on the same page.
Widget? professionalProfileFor(
  Map<String, dynamic> args, {
  required WidgetBuilder olderScreen,
}) {
  final doctorId = args['doctorId'] as String;
  if (!PatientApiSwitch.useV4 ||
      !sl.isRegistered<DoctorProfileApi>() ||
      int.tryParse(doctorId) == null) {
    return null;
  }
  final links = DoctorProfileLinks(
    doctor: args['currentDoctorModel'] as DoctorModel,
    homeData: args['homeDataModel'] as HomeModelResponse,
  );
  final reviews =
      !links.isMe(int.parse(doctorId)) &&
      PermissionHelper.canPermission(AppPermissions.viewAdminSideInProfiles) &&
      sl.isRegistered<DoctorInfoViewCubit>();
  final toCardReview =
      reviews && args['isNavigateToTheButtonOfInformationTab'] == true;
  return DoctorProfilePage(
    api: sl<DoctorProfileApi>(),
    links: links,
    doctorId: links.isMe(int.parse(doctorId)) ? null : doctorId,
    centers: sl.isRegistered<CentersApi>() ? sl<CentersApi>() : null,
    papers: sl.isRegistered<DoctorPapersApi>() ? sl<DoctorPapersApi>() : null,
    saveOrcid: sl.isRegistered<ResearchApi>() ? _saveOrcid : null,
    contributorSwitch: sl.isRegistered<ResearchMeApi>()
        ? ContributorOptInCard(api: sl<ResearchMeApi>())
        : null,
    // The achievements notification opens the older screen's second tab.
    openAt: args['initialIndex'] == 1 ? ProfileSection.achievements : null,
    olderScreen: olderScreen,
    accountDetails: reviews ? () => sl<DoctorInfoViewCubit>() : null,
    toCardReview: toCardReview,
    toDetails: reviews && args['accountDetails'] == true,
  );
}

/// The name on papers is saved together with the ORCID, so it is read first
/// and sent back unchanged.
Future<void> _saveOrcid(String orcid) async {
  final api = sl<ResearchApi>();
  final now = await api.researchProfile();
  await api.saveResearchProfile(
    ResearchProfile(publicationName: now.publicationName, orcid: orcid),
  );
}
