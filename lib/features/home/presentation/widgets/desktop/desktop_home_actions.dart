import 'package:egy_akin/exports.dart';

/// Opens a patient page from a home row. [isAllDataOpen] is true for rows
/// from All patients, as on the phone home.
typedef DesktopPatientAction =
    void Function(PatientHomeDataModel patient, {required bool isAllDataOpen});

/// What each desktop home button does. The home tab builds it from the
/// same handlers the phone home uses, so both open the same pages.
class DesktopHomeActions {
  const DesktopHomeActions({
    required this.onSearch,
    required this.onNotifications,
    required this.onResumeDraft,
    required this.onAddOutcome,
    required this.onOpenCase,
    required this.onOpenConsultation,
    required this.onViewAllDrafts,
    required this.onViewAllOutcomes,
    required this.onViewAllConsultations,
    required this.onViewAllFollowUps,
    required this.onScore,
    required this.onSeeAllPatients,
    required this.onPatientTap,
    required this.onOutcomeTap,
    required this.onCommentTap,
  });

  final VoidCallback onSearch;
  final VoidCallback onNotifications;
  final ValueChanged<PatientHomeDataModel> onResumeDraft;

  /// Opens the file of a case with a critical alert or a follow-up, by id.
  final ValueChanged<String> onOpenCase;

  /// Add outcome for a patient in Pending outcomes.
  final ValueChanged<PatientHomeDataModel> onAddOutcome;

  /// Opens a received consultation, where the doctor replies.
  final ValueChanged<GetCurrentDoctorConsultationModelResponse>
  onOpenConsultation;
  final VoidCallback onViewAllDrafts;
  final VoidCallback onViewAllOutcomes;
  final VoidCallback onViewAllConsultations;
  final VoidCallback onViewAllFollowUps;

  /// What earned the points, and how to earn more.
  final VoidCallback onScore;
  final VoidCallback onSeeAllPatients;
  final DesktopPatientAction onPatientTap;
  final DesktopPatientAction onOutcomeTap;
  final DesktopPatientAction onCommentTap;
}

/// Time since [raw] ("2h ago"), or empty when there is no valid date.
String desktopTimeAgo(BuildContext context, String? raw) {
  final date = DateTime.tryParse(raw?.trim() ?? '');
  if (date == null) return '';
  return TimeAgoService.instance.formatTimeAgo(date, context);
}

String desktopPatientName(PatientHomeDataModel patient) {
  final name = patient.name?.trim() ?? '';
  return name.isNotEmpty ? name : '#${patient.id ?? ''}';
}
