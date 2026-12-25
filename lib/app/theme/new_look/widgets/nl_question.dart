import 'package:flutter/material.dart';

import '../new_look_theme.dart';
import 'nl_dialog.dart';

/// Asks before something that others notice or that is hard to take back.
/// True only when the doctor chose [yes].
Future<bool> askNLQuestion(
  BuildContext context, {
  required String title,
  required String yes,
  required IconData yesIcon,
  required String no,
  String? message,
  IconData? icon,
  IconData noIcon = Icons.close_rounded,
  NLDialogTone tone = NLDialogTone.warning,
  bool destructive = false,
}) async {
  final answer = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black54,
    transitionBuilder: nlDialogTransition,
    pageBuilder: (dialogContext, _, _) => NewLookTheme(
      child: NLDialog(
        key: const ValueKey('nl-question'),
        title: title,
        message: message,
        icon: icon ?? yesIcon,
        tone: destructive ? NLDialogTone.danger : tone,
        primaryKey: const ValueKey('nl-question-yes'),
        primaryLabel: yes,
        primaryLeading: yesIcon,
        primaryDestructive: destructive,
        onPrimary: () => Navigator.of(dialogContext).pop(true),
        secondaryKey: const ValueKey('nl-question-no'),
        secondaryLabel: no,
        secondaryLeading: noIcon,
        onSecondary: () => Navigator.of(dialogContext).pop(false),
      ),
    ),
  );
  return answer == true;
}
