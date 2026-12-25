import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../exports.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/center_invite_link.dart';
import '../data/centers_api.dart';

/// A signed-in doctor opened a center's invite link: says which center it is
/// and who invited them, and joins only when they say so. Anyone can send
/// such a link, and a center's lead sees its members.
Future<void> askToJoinCenter(BuildContext context, CentersApi api) async {
  final token = await CenterInviteLink.pending();
  if (token == null || !context.mounted) return;
  final lang = context.currentLocale?.languageCode ?? 'en';

  void tell(String message) {
    if (context.mounted) customSnackBar(context: context, message: message);
  }

  final String? center;
  final String? invitedBy;
  try {
    final invite = await api.centerInvite(token);
    if (!context.mounted) return;
    if (invite.expired ||
        (invite.expiresAt?.isBefore(DateTime.now()) ?? false)) {
      await CenterInviteLink.clear();
      if (context.mounted) tell(context.tr(_expired));
      return;
    }
    center = invite.center?.nameFor(lang);
    invitedBy = invite.invitedBy;
  } on PatientApiException catch (e) {
    // Anything but a dead invite is asked again at the next start.
    if (e.failure != PatientApiFailure.notFound) return;
    await CenterInviteLink.clear();
    if (context.mounted) tell(context.tr(_expired));
    return;
  } catch (_) {
    return;
  }

  final join = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black54,
    transitionBuilder: nlDialogTransition,
    pageBuilder: (dialogContext, _, _) => NewLookTheme(
      child: Builder(
        builder: (dialogContext) => NLDialog(
          key: const ValueKey('center-invite-question'),
          title: dialogContext.tr('Join this center?'),
          message: [
            center ?? dialogContext.tr('You were invited to a center.'),
            if (invitedBy != null)
              dialogContext
                  .tr('Invited by {name}')
                  .replaceAll('{name}', invitedBy),
          ].join('\n'),
          icon: Icons.apartment_rounded,
          primaryKey: const ValueKey('center-invite-join'),
          primaryLabel: dialogContext.tr('Join'),
          primaryLeading: Icons.group_add_outlined,
          onPrimary: () => Navigator.of(dialogContext).pop(true),
          secondaryKey: const ValueKey('center-invite-not-now'),
          secondaryLabel: dialogContext.tr('Not now'),
          secondaryLeading: Icons.schedule_rounded,
          onSecondary: () => Navigator.of(dialogContext).pop(false),
        ),
      ),
    ),
  );
  // Closed without an answer: asked again at the next start.
  if (join == null) return;
  if (!join) return CenterInviteLink.clear();
  try {
    await api.acceptCenterInvite(token);
    await CenterInviteLink.clear();
    if (context.mounted) tell(context.tr('You joined the center.'));
  } on PatientApiException catch (e) {
    // Offline: asked again at the next start. Anything else is final.
    if (e.failure != PatientApiFailure.offline) await CenterInviteLink.clear();
    if (context.mounted) tell(context.tr('Could not join the center.'));
  } catch (_) {
    await CenterInviteLink.clear();
    if (context.mounted) tell(context.tr('Could not join the center.'));
  }
}

const _expired = 'This invite has expired. Ask the center lead for a new link.';
