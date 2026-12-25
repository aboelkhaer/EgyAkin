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

/// The id of the signed-in account. Pages are handed a [DoctorModel] that is
/// sometimes still empty; the account itself always knows its number.
int? signedInDoctorId(DoctorModel handedOver) {
  final id = handedOver.id;
  if (id != null && id != 0) return id;
  return sl.isRegistered<HomeCubit>()
      ? resolveHomeCubit().currentDoctorModel.id
      : null;
}
