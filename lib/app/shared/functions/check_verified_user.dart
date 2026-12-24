bool isVerifiedUser(String? isSyndicateCardRequired) {
  switch (isSyndicateCardRequired) {
    case 'Verified':
      return true;
    case 'true':
      return true;
    case 'True':
      return true;

    default:
      return false;
  }
}

/// An administrator as the server counts them. It sends the role in small
/// letters.
bool isAdmin(String? role) =>
    const {'admin', 'super-admin'}.contains(role?.trim().toLowerCase());

/// Whether the patients list offers its download. All patients: to
/// administrators only, since nobody else may export other doctors' patients.
/// A doctor's own list: once it is filtered.
bool showsPatientsDownload({
  required bool canExport,
  required bool myPatients,
  required bool filtered,
  required String? role,
}) =>
    canExport && (myPatients ? filtered : isAdmin(role));
