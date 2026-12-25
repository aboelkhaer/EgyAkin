
import '../../../exports.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/case_team_api.dart';

/// Why a request about a case's team did not go through.
String caseTeamError(BuildContext context, Object error) {
  if (error is PatientApiException) {
    if (error.failure == PatientApiFailure.offline) {
      return context.tr(AppStrings.noInternetConnection);
    }
    if (error.message case final message? when message.trim().isNotEmpty) {
      return message;
    }
  }
  return context.tr('Something went wrong. Try again.');
}

/// [text] with the doctor's name in it, translated first.
String caseTeamText(BuildContext context, String text, String? name) =>
    context.tr(text).replaceAll('{name}', name ?? context.tr('A colleague'));

/// What the request is, for the one who answers it.
String waitingTitle(BuildContext context, TeamRequest r) => caseTeamText(
  context,
  switch (r.kind) {
    TeamRequestKind.invite => '{name} invites you to work on this case',
    TeamRequestKind.handover => '{name} wants to hand this case to you',
    _ => '{name} asks to join your case',
  },
  r.from?.name,
);

/// What saying yes does.
String waitingMeaning(BuildContext context, TeamRequest r) => caseTeamText(
  context,
  switch (r.kind) {
    TeamRequestKind.invite =>
      'If you accept, you see the patient’s file and can write in it.',
    TeamRequestKind.handover =>
      'If you accept, you become the case’s doctor. {name} stays on its team.',
    _ => 'If you accept, they see the patient’s file and can write in it.',
  },
  r.from?.name,
);

/// What the request is, for the one who sent it.
String sentTitle(BuildContext context, TeamRequest r) => caseTeamText(
  context,
  switch (r.kind) {
    TeamRequestKind.invite => 'You invited {name} to this case',
    TeamRequestKind.handover => 'You want to hand this case to {name}',
    TeamRequestKind.ask => 'You asked {name} to let you into this case',
    TeamRequestKind.takeover =>
      'You asked to follow this case. The EGYAKIN team answers you.',
  },
  r.to?.name,
);
