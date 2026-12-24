import '../../../exports.dart';

/// Whether the signed-in account chose the community only: it follows no
/// patients, so no page may speak to it about them. The one check for pages
/// shared with doctors; [HomeCubit.hideClinicalTabs] holds the rule.
bool signedInIsCommunityOnly() =>
    sl.isRegistered<HomeCubit>() && resolveHomeCubit().hideClinicalTabs;

/// Whether the team limited the signed-in account: it reads its patients
/// and adds or changes nothing.
bool signedInIsLimited() =>
    sl.isRegistered<HomeCubit>() &&
    resolveHomeCubit().homeDataModel.limited == true;
