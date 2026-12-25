import 'package:egy_akin/app/constants/app_strings.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

/// The one question before anything is deleted: [title] names what goes and
/// [message] says for whom and what stays. Both are translated already.
Future<bool> askToDelete(
  BuildContext context, {
  required String title,
  String? message,
  String? yes,
  IconData yesIcon = Icons.delete_outline_rounded,
}) => askNLQuestion(
  context,
  title: title,
  message: message,
  yes: yes ?? context.tr(AppStrings.delete),
  yesIcon: yesIcon,
  no: context.tr(AppStrings.cancel),
  destructive: true,
);

/// Asks before typed, unsaved work is lost. Staying is the main button.
/// [message] says what is lost, translated already.
Future<bool> askToLeave(
  BuildContext context, {
  String? title,
  String? message,
}) => askNLQuestion(
  context,
  title: title ?? context.tr('Leave without saving?'),
  message: message,
  icon: Icons.warning_amber_rounded,
  yes: context.tr('Leave'),
  yesIcon: Icons.logout_rounded,
  no: context.tr('Keep editing'),
  noIcon: Icons.edit_outlined,
  noFirst: true,
);

/// [askToLeave] for a page that can save by itself: "Save and leave" is the
/// main button. True when the page may close; [save] says whether everything
/// was saved, and tells the doctor when not.
Future<bool> askToSaveAndLeave(
  BuildContext context, {
  required String message,
  required Future<bool> Function() save,
  VoidCallback? onLeave,
  String? saveLabel,
  IconData saveIcon = Icons.check_rounded,
}) async {
  final answer = await askNLLeave(
    context,
    title: context.tr('Leave without saving?'),
    message: message,
    save: saveLabel ?? context.tr('Save and leave'),
    saveIcon: saveIcon,
    stay: context.tr('Keep editing'),
    leave: context.tr('Leave without saving'),
  );
  if (answer == NLLeave.save) return save();
  if (answer != NLLeave.leave) return false;
  onLeave?.call();
  return true;
}

/// Asks before the doctor signs out of this device.
Future<bool> askToSignOut(BuildContext context) => askNLQuestion(
  context,
  title: context.tr('Sign out of this device?'),
  message: context.tr(
    'What you wrote here and did not save or send is deleted from this device. What you saved stays in your account.',
  ),
  yes: context.tr(AppStrings.signOut),
  yesIcon: Icons.logout_rounded,
  no: context.tr(AppStrings.cancel),
  destructive: true,
);

/// Asks before one result of the kidney calculator is deleted.
Future<bool> askToDeleteResult(BuildContext context) => askToDelete(
  context,
  title: context.tr('Delete this result?'),
  message: context.tr('It leaves the results kept on this device.'),
);
